package outbound

import (
	"context"
	"errors"
	"net/netip"
	"sort"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/component/dialer"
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

const overlayStatusTimeout = 5 * time.Second

type OverlayPeer struct {
	Name    string `json:"name"`
	IP      string `json:"ip,omitempty"`
	Online  bool   `json:"online"`
	Direct  bool   `json:"direct"`
	Relay   bool   `json:"relay"`
	Latency int64  `json:"latency,omitempty"`
}

type OverlayStatus struct {
	State   string        `json:"state"`
	AuthURL string        `json:"auth-url,omitempty"`
	Network string        `json:"network,omitempty"`
	Node    string        `json:"node,omitempty"`
	IPs     []string      `json:"ips,omitempty"`
	Routes  []string      `json:"routes,omitempty"`
	Error   string        `json:"error,omitempty"`
	Peers   []OverlayPeer `json:"peers,omitempty"`
}

type overlayProxy interface {
	ProxyAdapter
	overlayStateDir() string
	overlayStarted() bool
	overlayRebuild() (overlayProxy, error)
	overlayActivate(ctx context.Context) error
	overlayStatus(ctx context.Context, activated bool) OverlayStatus
}

var overlayKinds = map[string]bool{}

var errOverlayClosed = errors.New("overlay outbound closed")

func OverlaySupported(kind string) bool {
	return overlayKinds[strings.ToLower(kind)]
}

type overlayMeta struct {
	proxy overlayProxy
}

type overlayAdapter struct {
	meta      atomic.Pointer[overlayMeta]
	mu        sync.Mutex
	inner     overlayProxy
	pending   chan struct{}
	failure   error
	closed    bool
	activated atomic.Bool
}

func NewOverlayAdapter(proxy ProxyAdapter) ProxyAdapter {
	if inner, ok := proxy.(overlayProxy); ok {
		adapter := &overlayAdapter{inner: inner}
		adapter.meta.Store(&overlayMeta{proxy: inner})
		return adapter
	}
	return proxy
}

func (o *overlayAdapter) base() overlayProxy {
	return o.meta.Load().proxy
}

func (o *overlayAdapter) acquire(ctx context.Context) (overlayProxy, error) {
	for {
		o.mu.Lock()
		inner, pending, failure, closed := o.inner, o.pending, o.failure, o.closed
		o.mu.Unlock()
		switch {
		case closed:
			return nil, errOverlayClosed
		case pending == nil && failure != nil:
			return nil, failure
		case pending == nil:
			return inner, nil
		}
		select {
		case <-pending:
		case <-ctx.Done():
			return nil, ctx.Err()
		}
	}
}

func (o *overlayAdapter) Name() string {
	return o.base().Name()
}

func (o *overlayAdapter) Type() C.AdapterType {
	return o.base().Type()
}

func (o *overlayAdapter) Addr() string {
	return o.base().Addr()
}

func (o *overlayAdapter) SupportUDP() bool {
	return o.base().SupportUDP()
}

func (o *overlayAdapter) ProxyInfo() C.ProxyInfo {
	return o.base().ProxyInfo()
}

func (o *overlayAdapter) MarshalJSON() ([]byte, error) {
	return o.base().MarshalJSON()
}

func (o *overlayAdapter) DialContext(ctx context.Context, metadata *C.Metadata) (C.Conn, error) {
	o.activated.Store(true)
	inner, err := o.acquire(ctx)
	if err != nil {
		return nil, err
	}
	return inner.DialContext(ctx, metadata)
}

func (o *overlayAdapter) ListenPacketContext(ctx context.Context, metadata *C.Metadata) (C.PacketConn, error) {
	o.activated.Store(true)
	inner, err := o.acquire(ctx)
	if err != nil {
		return nil, err
	}
	return inner.ListenPacketContext(ctx, metadata)
}

func (o *overlayAdapter) SupportUOT() bool {
	return o.base().SupportUOT()
}

func (o *overlayAdapter) IsL3Protocol(metadata *C.Metadata) bool {
	return o.base().IsL3Protocol(metadata)
}

func (o *overlayAdapter) Unwrap(metadata *C.Metadata, touch bool) C.Proxy {
	return o.base().Unwrap(metadata, touch)
}

func (o *overlayAdapter) DialOptions() []dialer.Option {
	return o.base().DialOptions()
}

func (o *overlayAdapter) ResolveUDP(ctx context.Context, metadata *C.Metadata) error {
	inner, err := o.acquire(ctx)
	if err != nil {
		return err
	}
	return inner.ResolveUDP(ctx, metadata)
}

func (o *overlayAdapter) Close() error {
	o.mu.Lock()
	if o.closed {
		o.mu.Unlock()
		return nil
	}
	o.closed = true
	inner, pending := o.inner, o.pending
	o.inner = nil
	o.mu.Unlock()
	if pending != nil {
		<-pending
		return nil
	}
	if inner == nil {
		return nil
	}
	return inner.Close()
}

func (o *overlayAdapter) reset(onlyStarted bool) {
	o.mu.Lock()
	defer o.mu.Unlock()
	if o.closed || o.pending != nil {
		return
	}
	old := o.inner
	if onlyStarted && (old == nil || !o.activated.Load() && !old.overlayStarted()) {
		return
	}
	pending := make(chan struct{})
	o.pending, o.inner, o.failure = pending, nil, nil
	o.activated.Store(false)
	go o.rebuild(old, pending)
}

func (o *overlayAdapter) rebuild(old overlayProxy, pending chan struct{}) {
	if old != nil {
		_ = old.Close()
	}
	next, err := o.base().overlayRebuild()
	o.mu.Lock()
	discard := o.closed && next != nil
	if !o.closed {
		o.inner, o.failure = next, err
		if next != nil {
			o.meta.Store(&overlayMeta{proxy: next})
		}
	}
	o.pending = nil
	o.mu.Unlock()
	if discard {
		_ = next.Close()
	}
	close(pending)
}

func (o *overlayAdapter) status(ctx context.Context) OverlayStatus {
	o.mu.Lock()
	inner, pending, failure, closed := o.inner, o.pending, o.failure, o.closed
	o.mu.Unlock()
	switch {
	case closed || pending != nil:
		return OverlayStatus{State: OverlayIdle}
	case failure != nil:
		return overlayFailure(failure)
	}
	return inner.overlayStatus(ctx, o.activated.Load())
}

func overlayAdapterOf(proxy C.ProxyAdapter) (*overlayAdapter, bool) {
	if wrapped, ok := proxy.(*autoCloseProxyAdapter); ok {
		proxy = wrapped.ProxyAdapter
	}
	if wrapped, ok := proxy.(*SingMux); ok {
		proxy = wrapped.ProxyAdapter
	}
	adapter, ok := proxy.(*overlayAdapter)
	return adapter, ok
}

func OverlayStateDir(proxy C.ProxyAdapter) string {
	if adapter, ok := overlayAdapterOf(proxy); ok {
		return adapter.base().overlayStateDir()
	}
	return ""
}

func GetOverlayStatus(ctx context.Context, proxy C.ProxyAdapter) (OverlayStatus, bool) {
	adapter, ok := overlayAdapterOf(proxy)
	if !ok {
		return OverlayStatus{}, false
	}
	return adapter.status(ctx), true
}

func ActivateOverlay(ctx context.Context, proxy C.ProxyAdapter) (OverlayStatus, bool) {
	adapter, ok := overlayAdapterOf(proxy)
	if !ok {
		return OverlayStatus{}, false
	}
	if adapter.status(ctx).State == OverlayError {
		adapter.reset(false)
	}
	adapter.activated.Store(true)
	inner, err := adapter.acquire(ctx)
	if err == nil {
		err = inner.overlayActivate(ctx)
	}
	statusCtx, cancel := context.WithTimeout(context.Background(), overlayStatusTimeout)
	defer cancel()
	status := adapter.status(statusCtx)
	if err != nil && !errors.Is(err, context.Canceled) && !errors.Is(err, context.DeadlineExceeded) &&
		(status.State == OverlayIdle || status.State == OverlayStarting) {
		status.State = OverlayError
		status.Error = err.Error()
	}
	return status, true
}

func ResetOverlay(proxy C.ProxyAdapter) bool {
	adapter, ok := overlayAdapterOf(proxy)
	if ok {
		adapter.reset(true)
	}
	return ok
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

func appendOverlayRoute(routes []string, prefix netip.Prefix) []string {
	if prefix.Addr().Is4In6() {
		bits := prefix.Bits() - 96
		if bits < 0 {
			return routes
		}
		prefix = netip.PrefixFrom(prefix.Addr().Unmap(), bits)
	}
	prefix = prefix.Masked()
	if !prefix.IsValid() || prefix.Bits() == 0 {
		return routes
	}
	value := prefix.String()
	for _, route := range routes {
		if route == value {
			return routes
		}
	}
	return append(routes, value)
}
