package tunnel

import (
	"context"
	"net"
	"net/netip"
	"sync"
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"
)

func TestPacketSenderInlineNATAndSpill(t *testing.T) {
	s := newPacketSender().(*packetSender)

	if s.ctx != nil || s.cancel != nil {
		t.Fatal("expected lazy context to start nil")
	}
	if s.mapping.originToTarget.m != nil || s.mapping.targetToOrigin.m != nil {
		t.Fatal("expected maps to start nil")
	}

	fakeIP := netip.MustParseAddr("198.18.0.10")
	realIP1 := netip.MustParseAddr("1.1.1.1")
	s.AddMapping(&C.Metadata{DstIP: fakeIP}, &C.Metadata{DstIP: realIP1})

	if s.mapping.originToTarget.m != nil || s.mapping.targetToOrigin.m != nil {
		t.Fatal("single mapping should stay inline without allocating maps")
	}
	if got := s.mapping.lookupTarget(&C.Metadata{DstIP: fakeIP}); got != realIP1 {
		t.Fatalf("inline lookupTarget=%v want=%v", got, realIP1)
	}
	if got := s.RestoreReadFrom(realIP1); got != fakeIP {
		t.Fatalf("inline RestoreReadFrom=%v want=%v", got, fakeIP)
	}

	otherReal := netip.MustParseAddr("8.8.8.8")
	s.AddMapping(&C.Metadata{DstIP: fakeIP}, &C.Metadata{DstIP: otherReal})
	if got := s.mapping.lookupTarget(&C.Metadata{DstIP: fakeIP}); got != realIP1 {
		t.Fatalf("valid inline record should not be overwritten: got=%v want=%v", got, realIP1)
	}

	hostMeta := &C.Metadata{Host: "dns.example", DstIP: netip.MustParseAddr("198.18.0.11")}
	realIP2 := netip.MustParseAddr("9.9.9.9")
	s.AddMapping(hostMeta, &C.Metadata{DstIP: realIP2})

	if s.mapping.originToTarget.m == nil || s.mapping.targetToOrigin.m == nil {
		t.Fatal("second distinct target should spill to maps")
	}
	if got := s.mapping.lookupTarget(&C.Metadata{DstIP: fakeIP}); got != realIP1 {
		t.Fatalf("spilled lookupTarget(fakeIP)=%v want=%v", got, realIP1)
	}
	if got := s.mapping.lookupTarget(&C.Metadata{Host: "dns.example"}); got != realIP2 {
		t.Fatalf("spilled lookupTarget(host)=%v want=%v", got, realIP2)
	}
	if got := s.RestoreReadFrom(realIP1); got != fakeIP {
		t.Fatalf("spilled RestoreReadFrom(realIP1)=%v want=%v", got, fakeIP)
	}
	if got := s.RestoreReadFrom(realIP2); got != hostMeta.DstIP {
		t.Fatalf("spilled RestoreReadFrom(realIP2)=%v want=%v", got, hostMeta.DstIP)
	}
	unmapped := netip.MustParseAddr("4.2.2.1")
	if got := s.RestoreReadFrom(unmapped); got != unmapped {
		t.Fatalf("unmapped RestoreReadFrom=%v want=%v", got, unmapped)
	}
}

func TestPacketSenderInlineInvalidOverwrite(t *testing.T) {
	s := newPacketSender().(*packetSender)
	origin := &C.Metadata{Host: "app.example", DstIP: netip.MustParseAddr("198.18.0.20")}
	validTarget := netip.MustParseAddr("203.0.113.5")

	s.AddMapping(origin, &C.Metadata{})
	if got := s.mapping.lookupTarget(&C.Metadata{Host: "app.example"}); got.IsValid() {
		t.Fatalf("expected invalid target before overwrite, got=%v", got)
	}
	s.AddMapping(origin, &C.Metadata{DstIP: validTarget})
	if got := s.mapping.lookupTarget(&C.Metadata{Host: "app.example"}); got != validTarget {
		t.Fatalf("expected overwrite of invalid inline target: got=%v want=%v", got, validTarget)
	}
}

func TestPacketSenderLazyContextAndClose(t *testing.T) {
	s1 := newPacketSender().(*packetSender)
	s1.Close()
	ctxClosed := s1.resolveContext()
	if ctxClosed.Err() == nil {
		t.Fatal("expected already-canceled context after Close")
	}

	s2 := newPacketSender().(*packetSender)
	ctx := s2.resolveContext()
	if ctx.Err() != nil {
		t.Fatalf("unexpected err before Close: %v", ctx.Err())
	}
	s2.Close()
	select {
	case <-ctx.Done():
	case <-time.After(time.Second):
		t.Fatal("context was not canceled on Close")
	}
}

func TestPacketSenderUDPAddrCacheImmutable(t *testing.T) {
	s := newPacketSender().(*packetSender)
	ap1 := netip.MustParseAddrPort("1.1.1.1:53")
	ap2 := netip.MustParseAddrPort("8.8.8.8:443")

	a1 := s.udpAddrFor(ap1)
	a1Again := s.udpAddrFor(ap1)
	if a1 != a1Again {
		t.Fatal("expected cached *net.UDPAddr reuse for identical AddrPort")
	}
	a2 := s.udpAddrFor(ap2)
	if a1 == a2 {
		t.Fatal("expected new *net.UDPAddr for different AddrPort")
	}
	if a1.AddrPort() != ap1 || a2.AddrPort() != ap2 {
		t.Fatalf("mutated cached addr: a1=%v a2=%v", a1.AddrPort(), a2.AddrPort())
	}
}

type mockUDPPacket struct {
	data    []byte
	dropped bool
	mu      sync.Mutex
}

func (p *mockUDPPacket) Data() []byte                                   { return p.data }
func (p *mockUDPPacket) WriteBack(b []byte, addr net.Addr) (int, error) { return len(b), nil }
func (p *mockUDPPacket) LocalAddr() net.Addr {
	return &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 12345}
}
func (p *mockUDPPacket) Drop() {
	p.mu.Lock()
	p.dropped = true
	p.mu.Unlock()
}

type mockPacketConn struct {
	net.PacketConn
	mu       sync.Mutex
	sent     int
	resolveN int
	doneCh   chan struct{}
}

func (c *mockPacketConn) WaitReadFrom() ([]byte, func(), net.Addr, error) {
	return nil, nil, nil, net.ErrClosed
}
func (c *mockPacketConn) Chains() C.Chain                 { return nil }
func (c *mockPacketConn) ProviderChains() C.Chain         { return nil }
func (c *mockPacketConn) AppendToChains(a C.ProxyAdapter) {}
func (c *mockPacketConn) RemoteDestination() string       { return "" }
func (c *mockPacketConn) ResolveUDP(ctx context.Context, m *C.Metadata) error {
	c.mu.Lock()
	c.resolveN++
	c.mu.Unlock()
	m.DstIP = netip.MustParseAddr("1.1.1.1")
	return nil
}
func (c *mockPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	c.mu.Lock()
	c.sent++
	n := c.sent
	c.mu.Unlock()
	if n == 5 {
		close(c.doneCh)
	}
	return len(p), nil
}
func (c *mockPacketConn) SetReadDeadline(t time.Time) error { return nil }
func (c *mockPacketConn) Close() error                      { return nil }

func TestPacketSenderSendZeroAllocHotPath(t *testing.T) {
	s := newPacketSender().(*packetSender)
	pc := &mockPacketConn{doneCh: make(chan struct{})}
	dst := netip.MustParseAddr("1.1.1.1")
	s.AddMapping(&C.Metadata{DstIP: dst}, &C.Metadata{DstIP: dst})
	s.Process(pc, nil)

	for i := 0; i < 5; i++ {
		pkt := &mockUDPPacket{data: []byte("ping")}
		adapter := C.NewPacketAdapter(pkt, &C.Metadata{DstIP: dst, DstPort: 53})
		s.Send(adapter)
	}

	select {
	case <-pc.doneCh:
	case <-time.After(2 * time.Second):
		t.Fatal("timed out waiting for packetSender drain")
	}

	if s.ctx != nil {
		t.Fatal("pure-IP flow should not allocate lazy context")
	}
	if s.mapping.originToTarget.m != nil || s.mapping.targetToOrigin.m != nil {
		t.Fatal("single-target flow should not allocate NAT maps")
	}
	s.Close()
}

func TestPacketSenderMappingZeroAllocLookup(t *testing.T) {
	ip1 := netip.MustParseAddr("198.18.0.10")
	real1 := netip.MustParseAddr("1.1.1.1")
	ip2 := netip.MustParseAddr("198.18.0.11")
	real2 := netip.MustParseAddr("8.8.8.8")

	var m packetSenderMapping
	meta1 := &C.Metadata{DstIP: ip1}
	meta2 := &C.Metadata{DstIP: ip2}
	m.add(meta1, &C.Metadata{DstIP: real1})

	if allocs := testing.AllocsPerRun(100, func() {
		if got := m.lookupTarget(meta1); got != real1 {
			t.Fatalf("inline lookup=%v want=%v", got, real1)
		}
		if got := m.lookupOrigin(real1); got != ip1 {
			t.Fatalf("inline reverse=%v want=%v", got, ip1)
		}
	}); allocs != 0 {
		t.Fatalf("inline mapping lookup allocs = %.1f, want 0", allocs)
	}

	m.add(meta2, &C.Metadata{DstIP: real2})
	if allocs := testing.AllocsPerRun(100, func() {
		if got := m.lookupTarget(meta2); got != real2 {
			t.Fatalf("spilled lookup=%v want=%v", got, real2)
		}
		if got := m.lookupOrigin(real2); got != ip2 {
			t.Fatalf("spilled reverse=%v want=%v", got, ip2)
		}
	}); allocs != 0 {
		t.Fatalf("spilled mapping lookup allocs = %.1f, want 0", allocs)
	}
}
