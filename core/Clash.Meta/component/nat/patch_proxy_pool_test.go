package nat

import (
	"net"
	"net/netip"
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

type slowPathDetachablePacket struct {
	session  string
	pooled   bool
	wbTarget C.WriteBack
	replies  *[]string
	lAddr    net.Addr
}

func (p *slowPathDetachablePacket) Data() []byte { return nil }
func (p *slowPathDetachablePacket) Drop()        {}
func (p *slowPathDetachablePacket) LocalAddr() net.Addr {
	return p.lAddr
}
func (p *slowPathDetachablePacket) WriteBack(b []byte, _ net.Addr) (int, error) {
	*p.replies = append(*p.replies, p.session+":"+string(b))
	return len(b), nil
}
func (p *slowPathDetachablePacket) WriteBackTarget() C.WriteBack { return p.wbTarget }
func (p *slowPathDetachablePacket) DetachPool()                  { p.pooled = false }

// Regression test: a slow-path packet (wbTarget=nil) must never be pooled or
// lose its WriteBack target across Drop() / subsequent sessions.
func TestWriteBackProxySlowPathNoCrossSessionOrNilPanic(t *testing.T) {
	var replies []string
	addrA := &net.UDPAddr{IP: net.IPv4(10, 0, 0, 1), Port: 40001}
	addrB := &net.UDPAddr{IP: net.IPv4(10, 0, 0, 2), Port: 40002}
	metaA := &C.Metadata{NetWork: C.UDP, SrcIP: netip.MustParseAddr("10.0.0.1"), SrcPort: 40001}
	metaB := &C.Metadata{NetWork: C.UDP, SrcIP: netip.MustParseAddr("10.0.0.2"), SrcPort: 40002}

	pktA1 := &slowPathDetachablePacket{session: "sessionA", pooled: false, replies: &replies, lAddr: addrA}
	adA1 := C.NewPacketAdapter(pktA1, metaA)
	adA1.(C.PoolDetachable).DetachPool()
	proxyA := NewWriteBackProxy(adA1)

	// Second packet on session A (slow path: pooled=false, wbTarget=nil)
	pktA2 := &slowPathDetachablePacket{session: "sessionA", pooled: false, replies: &replies, lAddr: addrA}
	adA2 := C.NewPacketAdapter(pktA2, metaA)
	proxyA.UpdateWriteBack(adA2)
	adA2.Drop()

	// Allocate a session B packet
	pktB := &slowPathDetachablePacket{session: "sessionB", pooled: false, replies: &replies, lAddr: addrB}
	adB := C.NewPacketAdapter(pktB, metaB)
	defer adB.Drop()

	// Downlink reply for session A must go to sessionA, never sessionB or panic.
	if _, err := proxyA.WriteBack([]byte("replyA"), addrA); err != nil {
		t.Fatalf("proxyA.WriteBack failed: %v", err)
	}
	if len(replies) != 1 || replies[0] != "sessionA:replyA" {
		t.Fatalf("replies = %v, want [sessionA:replyA]", replies)
	}
}

type zeroAllocWriteBack struct{}

func (zeroAllocWriteBack) WriteBack(b []byte, _ net.Addr) (int, error)             { return len(b), nil }
func (zeroAllocWriteBack) WriteBackAddrPort(b []byte, _ netip.AddrPort) (int, error) { return len(b), nil }

func TestWriteBackProxyNoAllocs(t *testing.T) {
	meta := &C.Metadata{NetWork: C.UDP, SrcIP: netip.MustParseAddr("10.0.0.1"), SrcPort: 40001}
	pkt := &slowPathDetachablePacket{
		wbTarget: zeroAllocWriteBack{},
		lAddr:    &net.UDPAddr{IP: net.IPv4(10, 0, 0, 1), Port: 40001},
	}
	proxy := NewWriteBackProxy(C.NewPacketAdapter(pkt, meta))
	wbSingle := proxy.(C.WriteBackAddrPort)

	dst := netip.MustParseAddrPort("1.1.1.1:53")
	payload := []byte("hello")

	if allocs := testing.AllocsPerRun(100, func() {
		if _, err := wbSingle.WriteBackAddrPort(payload, dst); err != nil {
			t.Fatal(err)
		}
	}); allocs != 0 {
		t.Fatalf("WriteBackAddrPort allocs = %.1f, want 0", allocs)
	}
}
