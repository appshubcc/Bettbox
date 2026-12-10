//go:build with_gvisor && !no_tailscale

package outbound

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"

	"github.com/metacubex/tailscale/ipn"
	"github.com/metacubex/tailscale/net/tsaddr"
	"github.com/metacubex/tailscale/types/views"
)

func tailscaleDialPrefer(dialerProxy string, prefer C.DNSPrefer) C.DNSPrefer {
	if dialerProxy != "" && prefer == C.DualStack {
		return C.IPv4Only
	}
	return prefer
}

func tailscaleLookup(ctx context.Context, host string, prefer C.DNSPrefer) ([]netip.Addr, error) {
	r := resolver.ProxyServerHostResolver
	switch prefer {
	case C.IPv4Only:
		return resolver.LookupIPv4WithResolver(ctx, host, r)
	case C.IPv6Only:
		return resolver.LookupIPv6WithResolver(ctx, host, r)
	case C.IPv4Prefer:
		ips, err := resolver.LookupIPv4WithResolver(ctx, host, r)
		if err == nil && len(ips) > 0 {
			return ips, nil
		}
		ips6, err6 := resolver.LookupIPv6WithResolver(ctx, host, r)
		if err6 == nil && len(ips6) > 0 {
			return ips6, nil
		}
		if err != nil && !errors.Is(err, resolver.ErrIPVersion) {
			return nil, err
		}
		return nil, err6
	default:
		return resolver.LookupIPWithResolver(ctx, host, r)
	}
}

func tailscaleCheckIPVersion(network, address string, prefer C.DNSPrefer, packet bool) error {
	var reject4, reject6 bool
	switch prefer {
	case C.IPv4Only:
		reject6 = true
	case C.IPv6Only:
		reject4 = !packet
	default:
		return nil
	}
	is4 := strings.HasSuffix(network, "4")
	is6 := strings.HasSuffix(network, "6")
	if !is4 && !is6 {
		if host, _, err := net.SplitHostPort(address); err == nil {
			if ip, err := netip.ParseAddr(host); err == nil {
				ip = ip.Unmap()
				is4 = ip.Is4()
				is6 = ip.Is6()
			}
		}
	}
	if (reject4 && is4) || (reject6 && is6) {
		return resolver.ErrIPVersion
	}
	return nil
}

func tailscaleExitNodeRetry(n *ipn.Notify) bool {
	if n.SelfChange != nil || n.LoginFinished != nil {
		return true
	}
	for _, p := range n.PeersChanged {
		if p != nil && tsaddr.ContainsExitRoutes(views.SliceOf(p.AllowedIPs)) {
			return true
		}
	}
	return false
}

func tailscaleListenPacket(ctx context.Context, d C.Dialer, name, dialerProxy, network, address string, rAddrPort netip.AddrPort) (net.PacketConn, error) {
	listen := func() (net.PacketConn, error) {
		return d.ListenPacket(ctx, network, address, rAddrPort)
	}
	pc, err := listen()
	if err != nil || dialerProxy == "" {
		return pc, err
	}
	return &tailscaleProxyPacketConn{PacketConn: pc, listen: listen, name: name, done: make(chan struct{})}, nil
}

type tailscaleProxyPacketConn struct {
	net.PacketConn
	listen  func() (net.PacketConn, error)
	name    string
	mu      sync.Mutex
	done    chan struct{}
	backoff time.Duration
}

func (c *tailscaleProxyPacketConn) current() net.PacketConn {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.PacketConn
}

func (c *tailscaleProxyPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	for {
		pc := c.current()
		n, addr, err := pc.ReadFrom(p)
		if err == nil {
			c.backoff = 0
			return n, addr, nil
		}
		var netErr net.Error
		if errors.As(err, &netErr) && netErr.Timeout() {
			return n, addr, err
		}
		if !c.renew(pc, err) {
			return 0, nil, net.ErrClosed
		}
	}
}

func (c *tailscaleProxyPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	return c.current().WriteTo(p, addr)
}

func (c *tailscaleProxyPacketConn) LocalAddr() net.Addr {
	return c.current().LocalAddr()
}

func (c *tailscaleProxyPacketConn) renew(old net.PacketConn, cause error) bool {
	c.mu.Lock()
	stale := c.PacketConn != old
	c.mu.Unlock()
	if stale {
		return true
	}
	_ = old.Close()
	for {
		select {
		case <-c.done:
			return false
		case <-time.After(c.backoff):
		}
		switch {
		case c.backoff == 0:
			c.backoff = time.Second
		case c.backoff < 30*time.Second:
			c.backoff *= 2
		}
		pc, err := c.listen()
		if err != nil {
			cause = err
			continue
		}
		c.mu.Lock()
		select {
		case <-c.done:
			c.mu.Unlock()
			_ = pc.Close()
			return false
		default:
		}
		c.PacketConn = pc
		c.mu.Unlock()
		log.Debugln("[Tailscale](%s) SystemPacketListener: renewed proxy packet conn after: %v", c.name, cause)
		return true
	}
}

func (c *tailscaleProxyPacketConn) Close() error {
	c.mu.Lock()
	defer c.mu.Unlock()
	select {
	case <-c.done:
		return nil
	default:
	}
	close(c.done)
	return c.PacketConn.Close()
}
