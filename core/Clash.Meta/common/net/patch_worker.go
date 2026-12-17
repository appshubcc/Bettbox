package net

import (
	"runtime"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/constant/features"
)

const asyncWorkerIdleTimeout = 5 * time.Second

var (
	asyncTasks     = make(chan func())
	asyncIdleCount atomic.Int32
)

func GoAsync(fn func()) {
	if fn == nil {
		return
	}
	select {
	case asyncTasks <- fn:
		return
	default:
		go runAsyncWorker(fn)
	}
}

func asyncMaxIdleWorkers() int32 {
	if features.WithLowMemory {
		return 4
	}
	n := int32(runtime.GOMAXPROCS(0) * 2)
	if n < 4 {
		return 4
	}
	if n > 16 {
		return 16
	}
	return n
}

func tryEnterAsyncIdle() bool {
	limit := asyncMaxIdleWorkers()
	for {
		cur := asyncIdleCount.Load()
		if cur >= limit {
			return false
		}
		if asyncIdleCount.CompareAndSwap(cur, cur+1) {
			return true
		}
	}
}

func runAsyncWorker(fn func()) {
	var timer *time.Timer
	for {
		fn()
		fn = nil
		if !tryEnterAsyncIdle() {
			if timer != nil {
				timer.Stop()
			}
			return
		}
		if timer == nil {
			timer = time.NewTimer(asyncWorkerIdleTimeout)
		} else {
			timer.Reset(asyncWorkerIdleTimeout)
		}
		select {
		case next := <-asyncTasks:
			asyncIdleCount.Add(-1)
			if !timer.Stop() {
				select {
				case <-timer.C:
				default:
				}
			}
			fn = next
		case <-timer.C:
			asyncIdleCount.Add(-1)
			return
		}
	}
}
