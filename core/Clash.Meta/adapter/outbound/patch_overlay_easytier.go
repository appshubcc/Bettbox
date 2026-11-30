//go:build !no_easytier

package outbound

import (
	"context"

	"github.com/metacubex/mihomo/component/easytier"

	corehost "github.com/easytier/easytier/easytier-go"
)

func (e *EasyTier) overlayStateDir() string {
	return e.stateDir
}

func (e *EasyTier) overlayStatus(ctx context.Context, activate bool) OverlayStatus {
	result := OverlayStatus{State: OverlayIdle, Network: e.option.NetworkName}
	if activate {
		if err := e.ensureStarted(ctx); err != nil {
			failure := overlayFailure(err)
			failure.Network = result.Network
			return failure
		}
	}
	instance, err := e.currentInstance()
	if err != nil {
		return result
	}
	if instance.State() != corehost.StateRunning {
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
	}
	routes, err := instance.ListRoute(ctx)
	if err != nil {
		result.Error = err.Error()
		return result
	}
	for _, route := range routes {
		if route == nil || route.GetPeerId() == self {
			continue
		}
		item := OverlayPeer{
			Name:   route.GetHostname(),
			Online: true,
			Direct: route.GetNextHopPeerId() == route.GetPeerId(),
		}
		if inet := route.GetIpv4Addr(); inet != nil && inet.GetAddress() != nil {
			item.IP = easytier.IPv4FromUint32(inet.GetAddress().GetAddr()).String()
		}
		if item.Direct && route.GetPathLatency() > 0 {
			item.Latency = int64(route.GetPathLatency())
		}
		result.Peers = append(result.Peers, item)
	}
	sortOverlayPeers(result.Peers)
	return result
}
