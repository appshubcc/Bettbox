//go:build !no_zerotier

package outbound

import (
	"context"
	"errors"
	"net/netip"
	"sort"

	ZT "github.com/metacubex/zerotier-go"
)

func init() {
	overlayKinds["zerotier"] = true
}

func (z *ZeroTier) overlayStateDir() string {
	return z.option.StateDir
}

func (z *ZeroTier) overlayStarted() bool {
	z.stateMu.RLock()
	defer z.stateMu.RUnlock()
	return z.runtime != nil
}

func (z *ZeroTier) overlayRebuild() (overlayProxy, error) {
	next, err := NewZeroTier(z.option)
	if err != nil {
		return nil, err
	}
	return next, nil
}

func (z *ZeroTier) overlayActivate(context.Context) error {
	if err := z.start(); err != nil {
		return err
	}
	z.retryNetwork()
	return nil
}

func (z *ZeroTier) overlayStatus(_ context.Context, _ bool) OverlayStatus {
	z.operationMu.RLock()
	defer z.operationMu.RUnlock()
	z.stateMu.RLock()
	runtime := z.runtime
	config := z.config
	device := z.tunDevice
	authURL := z.authURL
	networkErr := z.networkErr
	z.stateMu.RUnlock()
	if runtime == nil {
		if networkErr != nil && !errors.Is(networkErr, errZeroTierClosed) {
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
			if device != nil {
				result.State = OverlayConnected
			}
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
	if networkErr != nil {
		result.Error = networkErr.Error()
		if result.State == OverlayStarting || result.State == OverlayConnected {
			result.State = OverlayError
		}
	}
	result.Network = config.Name
	var has4, has6 bool
	for _, address := range config.Assigned {
		addr := address.Addr().Unmap()
		if addr.Is4() {
			has4 = true
		} else if addr.Is6() {
			has6 = true
		}
		result.IPs = append(result.IPs, addr.String())
		result.Routes = appendOverlayRoute(result.Routes, address)
	}
	base := len(result.Routes)
	for _, route := range config.Routes {
		if !route.Target.IsValid() {
			continue
		}
		target := route.Target
		if target.Addr().Is4In6() {
			bits := target.Bits() - 96
			if bits < 0 {
				continue
			}
			target = netip.PrefixFrom(target.Addr().Unmap(), bits)
		}
		if (target.Addr().Is4() && !has4) || (target.Addr().Is6() && !has6) {
			continue
		}
		if route.Via.IsValid() {
			via := route.Via.Unmap()
			if !via.IsUnspecified() {
				if via.BitLen() != target.Addr().BitLen() || via.IsMulticast() || via.IsLoopback() {
					continue
				}
				selfVia := false
				for _, local := range config.Assigned {
					if via == local.Addr().Unmap() {
						selfVia = true
						break
					}
				}
				if selfVia {
					continue
				}
			}
		}
		result.Routes = appendOverlayRoute(result.Routes, target)
	}
	sort.Strings(result.Routes[base:])
	for _, peer := range runtime.node.Peers() {
		if peer.Role != ZT.PeerRoleLeaf {
			continue
		}
		item := OverlayPeer{Name: peer.Address.String(), Online: true, Relay: true}
		for _, path := range peer.Paths {
			if !path.Active {
				continue
			}
			item.Direct = true
			item.Relay = false
			if latency := path.Latency.Milliseconds(); latency > 0 && (item.Latency == 0 || latency < item.Latency) {
				item.Latency = latency
			}
		}
		result.Peers = append(result.Peers, item)
	}
	sortOverlayPeers(result.Peers)
	return result
}
