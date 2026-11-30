//go:build !no_easytier

package outbound

import (
	"context"
	"net/netip"
	"sort"
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/easytier"

	corehost "github.com/easytier/easytier/easytier-go"
)

func init() {
	overlayKinds["easytier"] = true
}

func (e *EasyTier) overlayStateDir() string {
	return e.stateDir
}

func (e *EasyTier) overlayStarted() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.host != nil || e.instance != nil || e.loopErr != nil
}

func (e *EasyTier) overlayRebuild() (overlayProxy, error) {
	next, err := NewEasyTier(e.option)
	if err != nil {
		return nil, err
	}
	return next, nil
}

func (e *EasyTier) overlayActivate(ctx context.Context) error {
	done := make(chan error, 1)
	go func() {
		done <- e.ensureStarted(ctx)
	}()
	ticker := time.NewTicker(500 * time.Millisecond)
	defer ticker.Stop()
	for {
		select {
		case err := <-done:
			return err
		case <-ticker.C:
			e.mu.Lock()
			err := e.loopErr
			e.mu.Unlock()
			if err != nil {
				return err
			}
		}
	}
}

func (e *EasyTier) overlayStatus(ctx context.Context, activated bool) OverlayStatus {
	result := OverlayStatus{State: OverlayIdle, Network: e.option.NetworkName}
	if e.ctx.Err() != nil {
		return result
	}
	e.mu.Lock()
	instance := e.instance
	host := e.host
	loopErr := e.loopErr
	instanceID := e.instanceID
	e.mu.Unlock()
	switch {
	case instance == nil && loopErr != nil:
		result.State = OverlayError
		result.Error = loopErr.Error()
		return result
	case instance == nil && (host != nil || activated):
		result.State = OverlayStarting
		return result
	case instance == nil:
		return result
	case instance.State() != corehost.StateRunning:
		result.State = OverlayStarting
		return result
	}
	result.State = OverlayConnected
	var self uint32
	if info, err := instance.ShowNodeInfo(ctx); err == nil && info != nil {
		self = info.GetPeerId()
		result.Node = info.GetHostname()
		if ip, err := easytier.ParseNodeIPv4(info.GetIpv4Addr()); err == nil {
			result.IPs = []string{ip.String()}
		}
		if prefix, err := netip.ParsePrefix(strings.TrimSpace(info.GetIpv4Addr())); err == nil {
			result.Routes = appendOverlayRoute(result.Routes, prefix)
		}
	}
	routes, err := instance.ListRoute(ctx)
	if err != nil {
		result.Error = err.Error()
		return result
	}
	latencyFirst := e.option.LatencyFirst != nil && *e.option.LatencyFirst
	base := len(result.Routes)
	for _, route := range routes {
		if route == nil || self != 0 && route.GetPeerId() == self || instanceID != "" && route.GetInstId() == instanceID {
			continue
		}
		nextHop, latency := route.GetNextHopPeerId(), route.GetPathLatency()
		if latencyFirst && route.GetNextHopPeerIdLatencyFirst() != 0 {
			nextHop, latency = route.GetNextHopPeerIdLatencyFirst(), route.GetPathLatencyLatencyFirst()
		}
		item := OverlayPeer{
			Name:   route.GetHostname(),
			Online: true,
			Direct: nextHop == route.GetPeerId(),
		}
		item.Relay = !item.Direct
		if inet := route.GetIpv4Addr(); inet != nil && inet.GetAddress() != nil {
			item.IP = easytier.IPv4FromUint32(inet.GetAddress().GetAddr()).String()
		}
		for _, cidr := range route.GetProxyCidrs() {
			cidr = strings.TrimSpace(cidr)
			if _, mapped, ok := strings.Cut(cidr, "->"); ok {
				cidr = strings.TrimSpace(mapped)
			}
			if prefix, err := netip.ParsePrefix(cidr); err == nil {
				result.Routes = appendOverlayRoute(result.Routes, prefix)
			}
		}
		if item.Direct && latency > 0 {
			item.Latency = int64(latency)
		}
		result.Peers = append(result.Peers, item)
	}
	sort.Strings(result.Routes[base:])
	sortOverlayPeers(result.Peers)
	return result
}
