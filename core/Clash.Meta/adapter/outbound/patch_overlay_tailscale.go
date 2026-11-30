//go:build with_gvisor && !no_tailscale

package outbound

import (
	"context"
	"sort"
	"strings"

	"github.com/metacubex/tailscale/ipn/ipnstate"
	"github.com/metacubex/tailscale/net/tsaddr"
)

func init() {
	overlayKinds["tailscale"] = true
}

func (t *Tailscale) overlayStateDir() string {
	return t.option.StateDir
}

func (t *Tailscale) overlayStarted() bool {
	select {
	case <-t.backendInitCh:
		return true
	default:
		return false
	}
}

func (t *Tailscale) overlayRebuild() (overlayProxy, error) {
	next, err := NewTailscale(t.option)
	if err != nil {
		return nil, err
	}
	return next, nil
}

func (t *Tailscale) overlayActivate(ctx context.Context) error {
	done := make(chan error, 1)
	go func() {
		done <- t.ensureStarted(ctx)
	}()
	select {
	case err := <-done:
		return err
	case <-ctx.Done():
		return ctx.Err()
	}
}

func (t *Tailscale) overlayStatus(ctx context.Context, activated bool) OverlayStatus {
	if t.ctx.Err() != nil {
		return OverlayStatus{State: OverlayIdle}
	}
	select {
	case <-t.backendInitCh:
	default:
		if activated {
			return OverlayStatus{State: OverlayStarting}
		}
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
	acceptRoutes := false
	if result.State == OverlayConnected {
		result.Routes = appendOverlayRoute(result.Routes, tsaddr.CGNATRange())
		result.Routes = appendOverlayRoute(result.Routes, tsaddr.TailscaleULARange())
		if prefs, err := client.GetPrefs(ctx); err == nil && prefs != nil {
			acceptRoutes = prefs.RouteAll
		}
	}
	base := len(result.Routes)
	for _, peer := range status.Peer {
		if peer == nil || peer.ShareeNode {
			continue
		}
		item := OverlayPeer{
			Name:   tailscalePeerName(peer, false),
			Online: peer.Online,
		}
		switch {
		case peer.CurAddr != "":
			item.Direct = true
		case peer.PeerRelay != "" || peer.Active && peer.Relay != "":
			item.Relay = true
		}
		if len(peer.TailscaleIPs) > 0 {
			item.IP = peer.TailscaleIPs[0].String()
		}
		if acceptRoutes && result.State == OverlayConnected && peer.PrimaryRoutes != nil {
			for _, prefix := range peer.PrimaryRoutes.AsSlice() {
				result.Routes = appendOverlayRoute(result.Routes, prefix)
			}
		}
		result.Peers = append(result.Peers, item)
	}
	sort.Strings(result.Routes[base:])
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
