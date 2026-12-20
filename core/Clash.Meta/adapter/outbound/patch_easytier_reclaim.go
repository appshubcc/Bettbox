//go:build !no_easytier

package outbound

import (
	"context"
	"runtime"
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/callback"
	C "github.com/metacubex/mihomo/constant"
)

// EasyTier's WASM linear memory only grows: smoltcp allocates 128 KiB recv +
// 128 KiB send buffers per TCP flow inside the guest, and the pages remain
// resident after flows close. Restarting an idle client-only instance closes
// the host and returns those pages to the OS while reusing the in-process
// compiled module cache.
var (
	easyTierReclaimIdle     = 3 * time.Minute
	easyTierReclaimMinPeak  = 32
	easyTierReclaimInterval = 60 * time.Second
)

const easyTierReclaimReason = "idle memory reclaim"

type easyTierUsage struct {
	mu         sync.Mutex
	active     int
	peak       int
	idleFrom   time.Time
	reclaiming bool
	done       chan struct{}
}

func newEasyTierUsage() *easyTierUsage {
	return &easyTierUsage{idleFrom: time.Now()}
}

func (u *easyTierUsage) tryAcquire() (bool, <-chan struct{}) {
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.reclaiming {
		return false, u.done
	}
	u.active++
	if u.active > u.peak {
		u.peak = u.active
	}
	u.idleFrom = time.Time{}
	return true, nil
}

func (u *easyTierUsage) release() {
	u.mu.Lock()
	if u.active > 0 {
		u.active--
		if u.active == 0 {
			u.idleFrom = time.Now()
		}
	}
	u.mu.Unlock()
}

func (u *easyTierUsage) beginReclaim(now time.Time) bool {
	u.mu.Lock()
	defer u.mu.Unlock()
	if u.reclaiming || u.active != 0 || u.peak < easyTierReclaimMinPeak ||
		u.idleFrom.IsZero() || now.Sub(u.idleFrom) < easyTierReclaimIdle {
		return false
	}
	u.reclaiming = true
	u.done = make(chan struct{})
	return true
}

func (u *easyTierUsage) finish() {
	u.mu.Lock()
	if u.done != nil {
		close(u.done)
		u.done = nil
	}
	u.mu.Unlock()
}

// reclaimable reports whether the node only dials out, so an idle restart
// cannot disrupt peers relying on listeners, exit-node, or subnet routes.
func (o EasyTierOption) reclaimable() bool {
	if len(o.Listeners) > 0 || len(o.MappedListeners) > 0 || len(o.ProxyNetworks) > 0 {
		return false
	}
	if o.NoListener != nil && !*o.NoListener {
		return false
	}
	return o.EnableExitNode == nil || !*o.EnableExitNode
}

func (e *EasyTier) replaceUsage(next *easyTierUsage) {
	if prev := e.usage.Swap(next); prev != nil {
		prev.finish()
	}
}

func (e *EasyTier) finishUsage() {
	e.replaceUsage(nil)
}

func (e *EasyTier) acquireUse(ctx context.Context) (func(), error) {
	if !e.option.reclaimable() {
		return nil, e.ensureStarted(ctx)
	}
	for {
		if err := e.ensureStarted(ctx); err != nil {
			return nil, err
		}
		u := e.usage.Load()
		if u == nil {
			select {
			case <-ctx.Done():
				return nil, ctx.Err()
			case <-e.ctx.Done():
				return nil, errEasyTierClosed
			default:
				runtime.Gosched()
			}
			continue
		}
		if ok, waitCh := u.tryAcquire(); ok {
			return u.release, nil
		} else if waitCh != nil {
			select {
			case <-ctx.Done():
				return nil, ctx.Err()
			case <-e.ctx.Done():
				return nil, errEasyTierClosed
			case <-waitCh:
			}
		}
	}
}

func (e *EasyTier) reclaimTick() (<-chan time.Time, func()) {
	if !e.option.reclaimable() {
		return nil, func() {}
	}
	ticker := time.NewTicker(easyTierReclaimInterval)
	return ticker.C, ticker.Stop
}

func wrapEasyTierConn(conn C.Conn, release func()) C.Conn {
	if release == nil {
		return conn
	}
	return callback.NewCloseCallbackConn(conn, release)
}

func wrapEasyTierPacketConn(pc C.PacketConn, release func()) C.PacketConn {
	if release == nil {
		return pc
	}
	return callback.NewCloseCallbackPacketConn(pc, release)
}
