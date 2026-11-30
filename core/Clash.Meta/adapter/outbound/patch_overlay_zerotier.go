//go:build !no_zerotier

package outbound

import (
	"context"

	ZT "github.com/metacubex/zerotier-go"
)

func (z *ZeroTier) overlayStateDir() string {
	return z.option.StateDir
}

func (z *ZeroTier) overlayStatus(_ context.Context, activate bool) OverlayStatus {
	if activate {
		if err := z.start(); err != nil {
			return overlayFailure(err)
		}
	}
	z.operationMu.RLock()
	defer z.operationMu.RUnlock()
	z.stateMu.RLock()
	runtime := z.runtime
	config := z.config
	authURL := z.authURL
	networkErr := z.networkErr
	z.stateMu.RUnlock()
	if runtime == nil {
		if networkErr != nil {
			return overlayFailure(networkErr)
		}
		return OverlayStatus{State: OverlayIdle}
	}
	result := OverlayStatus{
		State:   OverlayStarting,
		AuthURL: authURL,
		Node:    runtime.nodeAddress.String(),
	}
	if network, ok := runtime.node.Network(z.networkID); ok {
		switch network.Status {
		case ZT.NetworkStatusOK:
			result.State = OverlayConnected
		case ZT.NetworkStatusRequestingConfiguration:
		case ZT.NetworkStatusAccessDenied:
			result.State = OverlayNeedsApproval
		case ZT.NetworkStatusAuthenticationRequired:
			result.State = OverlayNeedsLogin
		default:
			result.State = OverlayError
			result.Error = network.Status.String()
		}
		if config.NetworkID == 0 {
			config = network.Config
		}
	}
	if networkErr != nil && result.State != OverlayConnected {
		result.Error = networkErr.Error()
	}
	result.Network = config.Name
	for _, address := range config.Assigned {
		result.IPs = append(result.IPs, address.Addr().String())
	}
	for _, peer := range runtime.node.Peers() {
		if peer.Role != ZT.PeerRoleLeaf {
			continue
		}
		item := OverlayPeer{Name: peer.Address.String(), Online: true}
		for _, path := range peer.Paths {
			if !path.Active && !path.Preferred {
				continue
			}
			item.Direct = true
			if latency := path.Latency.Milliseconds(); latency > 0 && (item.Latency == 0 || latency < item.Latency) {
				item.Latency = latency
			}
		}
		result.Peers = append(result.Peers, item)
	}
	sortOverlayPeers(result.Peers)
	return result
}
