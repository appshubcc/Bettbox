//go:build linux

package toolbox

import (
	"context"
	"encoding/json"
	"fmt"
	"net/netip"
	"os"
	"strings"
	"testing"
	"time"
)

func TestHarnessTraceroute(t *testing.T) {
	target := os.Getenv("TRACE_TARGET")
	if target == "" {
		t.Skip("TRACE_TARGET not set")
	}
	dst := netip.MustParseAddr(target)
	if conn, _, dgram, err := openLocalICMP(dst); err == nil {
		fmt.Printf("ICMP socket dgram=%v\n", dgram)
		_ = conn.Close()
	} else {
		fmt.Printf("ICMP socket error=%v denied=%v\n", err, localPingDenied(err))
	}
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	state := runTraceroute(ctx, 1, TracerouteParams{Target: target, MaxHops: 8, Count: 3, Interval: 500}, nil)
	out, _ := json.Marshal(state)
	fmt.Println("TRACE", string(out))
	if want := os.Getenv("TRACE_ERROR"); want != "" {
		if state.Error != want {
			t.Fatalf("error=%q want %q", state.Error, want)
		}
		return
	}
	if state.Error != "" {
		t.Fatalf("traceroute error %q", state.Error)
	}
	expect := strings.Split(os.Getenv("TRACE_EXPECT"), ",")
	if state.Reached != len(expect) {
		t.Errorf("reached=%d want %d", state.Reached, len(expect))
	}
	for i, want := range expect {
		if i >= len(state.Hops) {
			t.Errorf("hop %d missing", i+1)
			continue
		}
		h := state.Hops[i]
		if h.TTL != i+1 || len(h.Addrs) != 1 || h.Addrs[0] != want {
			t.Errorf("hop %d: ttl=%d addrs=%v want %s", i+1, h.TTL, h.Addrs, want)
		}
		if h.Received != h.Sent || h.Sent == 0 {
			t.Errorf("hop %d: sent=%d received=%d", i+1, h.Sent, h.Received)
		}
	}
}

func TestHarnessLocalPing(t *testing.T) {
	target := os.Getenv("PING_TARGET")
	if target == "" {
		t.Skip("PING_TARGET not set")
	}
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	defer cancel()
	state := runLocalPing(ctx, 1, LocalPingParams{Target: target, Protocol: "icmp", Count: 4, Interval: 200, Size: 56}, nil)
	out, _ := json.Marshal(state)
	fmt.Println("PING", string(out))
	if want := os.Getenv("PING_ERROR"); want != "" {
		if state.Error != want {
			t.Fatalf("error=%q want %q", state.Error, want)
		}
		return
	}
	if state.Error != "" || len(state.Replies) != 4 {
		t.Fatalf("error=%q replies=%d", state.Error, len(state.Replies))
	}
	wantTTL := os.Getenv("PING_TTL")
	for _, r := range state.Replies {
		if r.Status != localPingStatusOK {
			t.Errorf("seq %d status %s", r.Seq, r.Status)
		}
		if wantTTL != "" && fmt.Sprint(r.TTL) != wantTTL {
			t.Errorf("seq %d ttl %d want %s", r.Seq, r.TTL, wantTTL)
		}
	}
}
