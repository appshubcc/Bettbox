//go:build with_gvisor && !no_tailscale

package outbound

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"strings"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"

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
