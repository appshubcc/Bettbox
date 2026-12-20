//go:build !no_easytier

package outbound

import (
	"net"
	"sync"
	"testing"
	"time"
)

func TestEasyTierUsageReclaim(t *testing.T) {
	oldIdle, oldPeak := easyTierReclaimIdle, easyTierReclaimMinPeak
	t.Cleanup(func() { easyTierReclaimIdle, easyTierReclaimMinPeak = oldIdle, oldPeak })
	easyTierReclaimIdle, easyTierReclaimMinPeak = time.Minute, 2

	u := newEasyTierUsage()
	now := time.Now()
	if u.beginReclaim(now.Add(time.Hour)) {
		t.Fatal("no burst yet, must not reclaim")
	}
	if ok, _ := u.tryAcquire(); !ok {
		t.Fatal("first acquire failed")
	}
	if ok, _ := u.tryAcquire(); !ok {
		t.Fatal("second acquire failed")
	}
	if u.beginReclaim(now.Add(time.Hour)) {
		t.Fatal("connections open, must not reclaim")
	}
	u.release()
	u.release()
	if u.beginReclaim(time.Now()) {
		t.Fatal("idle period not reached")
	}
	if !u.beginReclaim(time.Now().Add(2 * time.Minute)) {
		t.Fatal("expected reclaim after idle burst")
	}
	ok, waitCh := u.tryAcquire()
	if ok || waitCh == nil {
		t.Fatalf("acquire during reclaim = (%v, %v), want (false, non-nil)", ok, waitCh)
	}
	u.finish()
	select {
	case <-waitCh:
	default:
		t.Fatal("finish did not close waitCh")
	}
}

func TestEasyTierReclaimable(t *testing.T) {
	yes, no := true, false
	cases := []struct {
		opt  EasyTierOption
		want bool
	}{
		{EasyTierOption{}, true},
		{EasyTierOption{NoListener: &yes}, true},
		{EasyTierOption{NoListener: &no}, false},
		{EasyTierOption{Listeners: []string{"tcp://0.0.0.0:11010"}}, false},
		{EasyTierOption{EnableExitNode: &yes}, false},
		{EasyTierOption{ProxyNetworks: []string{"10.0.0.0/24"}}, false},
		{EasyTierOption{MappedListeners: []string{"tcp://1.2.3.4:11010"}}, false},
	}
	for i, c := range cases {
		if got := c.opt.reclaimable(); got != c.want {
			t.Errorf("case %d: got %v want %v", i, got, c.want)
		}
	}
}

func TestEasyTierUsageOldGenAndDoubleClose(t *testing.T) {
	oldIdle, oldPeak := easyTierReclaimIdle, easyTierReclaimMinPeak
	t.Cleanup(func() { easyTierReclaimIdle, easyTierReclaimMinPeak = oldIdle, oldPeak })
	easyTierReclaimIdle, easyTierReclaimMinPeak = time.Minute, 1

	u1 := newEasyTierUsage()
	u1.tryAcquire()
	c1, c2 := net.Pipe()
	defer c2.Close()
	wrapped := wrapEasyTierConn(NewConn(c1, NewDirect()), u1.release)

	u2 := newEasyTierUsage()
	u2.tryAcquire()

	_ = wrapped.Close()
	_ = wrapped.Close()

	if u2.beginReclaim(time.Now().Add(time.Hour)) {
		t.Fatal("old generation close affected new generation")
	}
	u2.release()
	if !u2.beginReclaim(time.Now().Add(2 * time.Minute)) {
		t.Fatal("expected reclaim after u2 released")
	}
}

func TestEasyTierUsageConcurrentRace(t *testing.T) {
	oldIdle, oldPeak := easyTierReclaimIdle, easyTierReclaimMinPeak
	t.Cleanup(func() { easyTierReclaimIdle, easyTierReclaimMinPeak = oldIdle, oldPeak })
	easyTierReclaimIdle, easyTierReclaimMinPeak = time.Millisecond, 2

	u := newEasyTierUsage()
	var wg sync.WaitGroup
	for i := 0; i < 8; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for j := 0; j < 50; j++ {
				if ok, _ := u.tryAcquire(); ok {
					u.release()
				}
			}
		}()
	}
	wg.Add(1)
	go func() {
		defer wg.Done()
		for j := 0; j < 20; j++ {
			if u.beginReclaim(time.Now().Add(time.Second)) {
				u.finish()
				return
			}
			time.Sleep(time.Millisecond)
		}
	}()
	wg.Wait()
	u.finish()
}
