package main

import (
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter/outboundgroup"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

const (
	smartNetworkSettle = 5 * time.Second
	smartNetworkRetest = time.Minute
)

var smartNetwork struct {
	mu      sync.Mutex
	enabled bool
	key     string
	timer   *time.Timer
	tested  time.Time
	changed atomic.Int64
}

func configureSmartNetwork(enable bool, key string) {
	s := &smartNetwork
	s.mu.Lock()
	s.enabled = enable
	s.mu.Unlock()
	setNetworkKey(key)
}

func setNetworkKey(key string) {
	s := &smartNetwork
	s.mu.Lock()
	changed := key != "" && s.key != "" && key != s.key
	if key != "" {
		s.key = key
	}
	if changed {
		s.changed.Store(time.Now().UnixNano())
		scheduleSmartNetworkTestLocked()
	}
	network := ""
	if s.enabled {
		network = s.key
	}
	reload := setDelayNetwork(network)
	s.mu.Unlock()
	if changed {
		markDelayGrace()
	}
	if reload {
		reloadSmartPick()
	}
}

func scheduleSmartNetworkTestLocked() {
	s := &smartNetwork
	if s.timer != nil {
		s.timer.Stop()
	}
	delay := max(smartNetworkSettle, time.Until(s.tested.Add(smartNetworkRetest)))
	var timer *time.Timer
	timer = time.AfterFunc(delay, func() { runSmartNetworkTest(timer) })
	s.timer = timer
}

func runSmartNetworkTest(timer *time.Timer) {
	s := &smartNetwork
	s.mu.Lock()
	if s.timer != timer {
		s.mu.Unlock()
		return
	}
	s.timer = nil
	s.mu.Unlock()
	if !smartPickEnabled() || isCoreSuspended() || !isProxyRunning() {
		return
	}
	s.mu.Lock()
	s.tested = time.Now()
	s.mu.Unlock()
	testSmartGroups()
}

func isProxyRunning() bool {
	runLock.Lock()
	defer runLock.Unlock()
	return isRunning
}

func isCoreSuspended() bool {
	suspendModeLock.Lock()
	defer suspendModeLock.Unlock()
	return currentSuspendMode != 0
}

func testSmartGroups() {
	providers := map[cp.ProxyProvider]struct{}{}
	for _, proxy := range tunnel.Proxies() {
		_, group, ok := proxyGroupOf(proxy)
		if !ok {
			continue
		}
		if _, ok := group.(*outboundgroup.URLTest); !ok {
			continue
		}
		for _, provider := range group.Providers() {
			providers[provider] = struct{}{}
		}
	}
	if len(providers) == 0 {
		return
	}
	var wg sync.WaitGroup
	for provider := range providers {
		wg.Add(1)
		go func() {
			defer wg.Done()
			provider.HealthCheck()
		}()
	}
	wg.Wait()
	resetSmartPicks(nil)
}
