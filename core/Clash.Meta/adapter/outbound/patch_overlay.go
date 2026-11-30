package outbound

import (
	"context"
	"sort"

	C "github.com/metacubex/mihomo/constant"
)

const (
	OverlayIdle          = "idle"
	OverlayStarting      = "starting"
	OverlayConnected     = "connected"
	OverlayNeedsLogin    = "needs-login"
	OverlayNeedsApproval = "needs-approval"
	OverlayError         = "error"
)

type OverlayPeer struct {
	Name    string `json:"name"`
	IP      string `json:"ip,omitempty"`
	Online  bool   `json:"online"`
	Direct  bool   `json:"direct"`
	Latency int64  `json:"latency,omitempty"`
}

type OverlayStatus struct {
	State   string        `json:"state"`
	AuthURL string        `json:"auth-url,omitempty"`
	Network string        `json:"network,omitempty"`
	Node    string        `json:"node,omitempty"`
	IPs     []string      `json:"ips,omitempty"`
	Error   string        `json:"error,omitempty"`
	Peers   []OverlayPeer `json:"peers,omitempty"`
}

type overlayOutbound interface {
	overlayStateDir() string
	overlayStatus(ctx context.Context, activate bool) OverlayStatus
}

func overlayOf(proxy C.ProxyAdapter) (overlayOutbound, bool) {
	if wrapped, ok := proxy.(*autoCloseProxyAdapter); ok {
		proxy = wrapped.ProxyAdapter
	}
	overlay, ok := proxy.(overlayOutbound)
	return overlay, ok
}

func OverlayStateDir(proxy C.ProxyAdapter) string {
	if overlay, ok := overlayOf(proxy); ok {
		return overlay.overlayStateDir()
	}
	return ""
}

func GetOverlayStatus(ctx context.Context, proxy C.ProxyAdapter, activate bool) (OverlayStatus, bool) {
	overlay, ok := overlayOf(proxy)
	if !ok {
		return OverlayStatus{}, false
	}
	return overlay.overlayStatus(ctx, activate), true
}

func overlayFailure(err error) OverlayStatus {
	return OverlayStatus{State: OverlayError, Error: err.Error()}
}

func sortOverlayPeers(peers []OverlayPeer) {
	sort.SliceStable(peers, func(i, j int) bool {
		if peers[i].Online != peers[j].Online {
			return peers[i].Online
		}
		return peers[i].Name < peers[j].Name
	})
}
