//go:build with_gvisor && !no_tailscale

package outbound

import (
	"context"
	"strings"

	"github.com/metacubex/tailscale/ipn/ipnstate"
)

func (t *Tailscale) overlayStateDir() string {
	return t.option.StateDir
}

func (t *Tailscale) overlayStatus(ctx context.Context, activate bool) OverlayStatus {
	if activate {
		if err := t.ensureStarted(ctx); err != nil {
			return overlayFailure(err)
		}
	}
	select {
	case <-t.backendInitCh:
	default:
		return OverlayStatus{State: OverlayIdle}
	}
	if t.backendInitErr != nil {
		return overlayFailure(t.backendInitErr)
	}
	client, err := t.server.LocalClient()
	if err != nil {
		return overlayFailure(err)
	}
	status, err := client.Status(ctx)
	if err != nil {
		return overlayFailure(err)
	}
	result := OverlayStatus{
		State:   tailscaleOverlayState(status.BackendState),
		AuthURL: status.AuthURL,
	}
	if result.State == OverlayError {
		result.Error = status.BackendState
	}
	if status.CurrentTailnet != nil {
		result.Network = status.CurrentTailnet.Name
	}
	if status.Self != nil {
		result.Node = tailscalePeerName(status.Self, true)
	}
	for _, ip := range status.TailscaleIPs {
		result.IPs = append(result.IPs, ip.String())
	}
	for _, peer := range status.Peer {
		if peer == nil {
			continue
		}
		item := OverlayPeer{
			Name:   tailscalePeerName(peer, false),
			Online: peer.Online,
			Direct: peer.CurAddr != "",
		}
		if len(peer.TailscaleIPs) > 0 {
			item.IP = peer.TailscaleIPs[0].String()
		}
		result.Peers = append(result.Peers, item)
	}
	sortOverlayPeers(result.Peers)
	return result
}

func tailscalePeerName(peer *ipnstate.PeerStatus, full bool) string {
	name := strings.TrimSuffix(peer.DNSName, ".")
	if !full {
		name, _, _ = strings.Cut(name, ".")
	}
	if name == "" {
		name = peer.HostName
	}
	return name
}

func tailscaleOverlayState(state string) string {
	switch state {
	case "Running":
		return OverlayConnected
	case "NeedsLogin":
		return OverlayNeedsLogin
	case "NeedsMachineAuth":
		return OverlayNeedsApproval
	case "Stopped":
		return OverlayIdle
	case "NoState", "Starting":
		return OverlayStarting
	default:
		return OverlayError
	}
}
