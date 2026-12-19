package sing

import (
	"context"
	"net"
	"net/netip"
	"testing"
	"unsafe"

	C "github.com/metacubex/mihomo/constant"

	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
)

type stubNetPacketWriter struct {
	singleCalls int
	batchCalls  int
	batchTotal  int
	lastAddr    netip.AddrPort
}

func (w *stubNetPacketWriter) WritePacket(buffer *buf.Buffer, destination M.Socksaddr) error {
	buffer.Release()
	return nil
}

func (w *stubNetPacketWriter) WriteTo(p []byte, addr net.Addr) (int, error) {
	w.singleCalls++
	return len(p), nil
}

func (w *stubNetPacketWriter) WriteBackAddrPort(b []byte, addr netip.AddrPort) (int, error) {
	w.singleCalls++
	w.lastAddr = addr
	return len(b), nil
}

func (w *stubNetPacketWriter) WriteBatchBackAddrPort(payloads [][]byte, addr netip.AddrPort) (int, error) {
	w.batchCalls++
	w.batchTotal += len(payloads)
	w.lastAddr = addr
	return len(payloads), nil
}

type captureTunnel struct {
	C.Tunnel
	pkts  []C.UDPPacket
	metas []*C.Metadata
}

func (ct *captureTunnel) HandleUDPPacket(pkt C.UDPPacket, meta *C.Metadata) {
	ct.pkts = append(ct.pkts, pkt)
	ct.metas = append(ct.metas, meta)
}

func TestDirectUDPPoolAndSourceCache(t *testing.T) {
	ct := &captureTunnel{}
	h := &ListenerHandler{
		ListenerConfig: ListenerConfig{
			Tunnel: ct,
			Type:   C.TUN,
		},
		sourceCache: newDirectUDPSourceCache(),
	}

	srcAP := netip.MustParseAddrPort("198.18.0.1:45000")
	dstAP := netip.MustParseAddrPort("198.51.100.30:9002")
	meta := M.Metadata{
		Source:      M.SocksaddrFromNetIP(srcAP),
		Destination: M.SocksaddrFromNetIP(dstAP),
	}

	w1 := &stubNetPacketWriter{}
	w2 := &stubNetPacketWriter{}

	b1 := buf.NewSize(64)
	_, _ = b1.Write([]byte("pkt-1"))
	h.NewDirectPacketWithRejecter(context.Background(), srcAP, b1, meta, w1, nil)

	b2 := buf.NewSize(64)
	_, _ = b2.Write([]byte("pkt-2"))
	h.NewDirectPacketWithRejecter(context.Background(), srcAP, b2, meta, w1, nil)

	b2Diff := buf.NewSize(64)
	_, _ = b2Diff.Write([]byte("pkt-2-new-writer"))
	h.NewDirectPacketWithRejecter(context.Background(), srcAP, b2Diff, meta, w2, nil)

	if len(ct.pkts) != 3 {
		t.Fatalf("captured %d packets, want 3", len(ct.pkts))
	}

	p1, p2, p2Diff := ct.pkts[0], ct.pkts[1], ct.pkts[2]
	kp1, ok := p1.(C.PacketKeyProvider)
	if !ok || kp1.PacketKey() != "198.18.0.1:45000" {
		t.Fatalf("PacketKey() = %q (ok=%v), want 198.18.0.1:45000", kp1.PacketKey(), ok)
	}
	wb1 := p1.(C.WriteBackProvider).WriteBackTarget()
	wb2 := p2.(C.WriteBackProvider).WriteBackTarget()
	wbDiff := p2Diff.(C.WriteBackProvider).WriteBackTarget()
	if wb1 == nil || wb1 != wb2 {
		t.Fatalf("expected identical cached WriteBackTarget for same (src,dst,writer), got %p vs %p", wb1, wb2)
	}
	if wbDiff == nil || wbDiff == wb1 {
		t.Fatalf("expected refreshed WriteBackTarget when writer changes, got same %p", wbDiff)
	}
	p2Diff.Drop()

	// Verify metadata populated accurately on fast path.
	if ct.metas[0].SrcIP != srcAP.Addr() || ct.metas[0].DstIP != dstAP.Addr() || ct.metas[0].DstPort != 9002 {
		t.Fatalf("unexpected metadata: %+v", ct.metas[0])
	}

	// Verify WriteBatchBackAddrPort on cached WriteBackTarget routes to underlying writer.
	wbb, ok := wb1.(C.WriteBatchBackAddrPort)
	if !ok {
		t.Fatalf("expected directWriteBack to implement WriteBatchBackAddrPort")
	}
	n, err := wbb.WriteBatchBackAddrPort([][]byte{[]byte("a"), []byte("bb")}, dstAP)
	if err != nil || n != 2 || w1.batchCalls != 1 || w1.batchTotal != 2 {
		t.Fatalf("WriteBatchBackAddrPort failed: n=%d err=%v calls=%d total=%d", n, err, w1.batchCalls, w1.batchTotal)
	}

	// Detach first packet (as tunnel does on !loaded) and drop both safely.
	p1.(C.PoolDetachable).DetachPool()
	p1.Drop()
	p2.Drop()

	// Dropping p2 returned it to the pool; verify subsequent packet still works cleanly.
	b3 := buf.NewSize(64)
	_, _ = b3.Write([]byte("pkt-3"))
	h.NewDirectPacketWithRejecter(context.Background(), srcAP, b3, meta, w1, nil)
	if string(ct.pkts[3].Data()) != "pkt-3" {
		t.Fatalf("reused pooled packet data = %q, want pkt-3", string(ct.pkts[3].Data()))
	}
	ct.pkts[3].Drop()
}

type dropTunnel struct {
	C.Tunnel
	lastLen int
}

func (dt *dropTunnel) HandleUDPPacket(pkt C.UDPPacket, _ *C.Metadata) {
	dt.lastLen = len(pkt.Data())
	pkt.Drop()
}

func TestDirectUDPSliceZeroAllocAndOversize(t *testing.T) {
	dt := &dropTunnel{}
	h := &ListenerHandler{
		ListenerConfig: ListenerConfig{
			Tunnel: dt,
			Type:   C.TUN,
		},
		sourceCache: newDirectUDPSourceCache(),
	}
	srcAP := netip.MustParseAddrPort("198.18.0.1:46000")
	dstAP := netip.MustParseAddrPort("198.51.100.30:9002")
	w := &stubNetPacketWriter{}
	payload := make([]byte, 1200)
	ctx := context.Background()

	// Warm caches and pools
	h.NewDirectPacketSliceWithRejecter(ctx, srcAP, dstAP, payload, w, nil)
	if dt.lastLen != 1200 {
		t.Fatalf("lastLen = %d, want 1200", dt.lastLen)
	}

	if !testRaceEnabled && !testing.Short() {
		allocs := testing.AllocsPerRun(100, func() {
			h.NewDirectPacketSliceWithRejecter(ctx, srcAP, dstAP, payload, w, nil)
		})
		if allocs > 1 {
			t.Fatalf("NewDirectPacketSliceWithRejecter steady-state allocs = %.1f, want <= 1", allocs)
		}
	}

	// Oversize (>2048B) should cleanly fall back to buf.NewSize
	big := make([]byte, 4096)
	h.NewDirectPacketSliceWithRejecter(ctx, srcAP, dstAP, big, w, nil)
	if dt.lastLen != 4096 {
		t.Fatalf("oversize lastLen = %d, want 4096", dt.lastLen)
	}
}

// Regression test for Phase 2 review (payload ownership): mutating the caller's
// TUN read buffer immediately after NewDirectPacketSliceWithRejecter returns
// must NEVER corrupt the queued packet's payload (for both inline <=2048B and
// oversize >2048B paths).
func TestDirectUDPSliceMutateAfterReturn(t *testing.T) {
	ct := &captureTunnel{}
	h := &ListenerHandler{
		ListenerConfig: ListenerConfig{
			Tunnel: ct,
			Type:   C.TUN,
		},
		sourceCache: newDirectUDPSourceCache(),
	}
	srcAP := netip.MustParseAddrPort("198.18.0.1:47000")
	dstAP := netip.MustParseAddrPort("198.51.100.30:9002")
	w := &stubNetPacketWriter{}
	ctx := context.Background()

	for _, size := range []int{64, 1200, 4096} {
		orig := make([]byte, size)
		for i := range orig {
			orig[i] = byte((i*31 + 7) & 0xff)
		}
		sharedBuf := make([]byte, size)
		copy(sharedBuf, orig)

		ct.pkts = ct.pkts[:0]
		h.NewDirectPacketSliceWithRejecter(ctx, srcAP, dstAP, sharedBuf, w, nil)

		// Immediately clobber the caller's buffer (simulating TUN BatchRead reuse).
		for i := range sharedBuf {
			sharedBuf[i] = 0xFF
		}

		if len(ct.pkts) != 1 {
			t.Fatalf("size=%d: captured %d packets, want 1", size, len(ct.pkts))
		}
		got := ct.pkts[0].Data()
		if len(got) != len(orig) {
			t.Fatalf("size=%d: len(Data())=%d, want %d", size, len(got), len(orig))
		}
		for i := range orig {
			if got[i] != orig[i] {
				t.Fatalf("size=%d: payload corrupted at byte %d: got 0x%02x, want 0x%02x", size, i, got[i], orig[i])
			}
		}
		ct.pkts[0].Drop()
	}
}

// Regression test for Medium #1: slow-path packet must not carry the 2 KB
// inlineBuf used only by the pooled TUN fast-path directPacket.
func TestSlowPathPacketStructRemainsCompact(t *testing.T) {
	if sz := unsafe.Sizeof(packet{}); sz > 256 {
		t.Fatalf("unsafe.Sizeof(packet{}) = %d bytes, want <= 256 (keep inlineBuf on directPacket)", sz)
	}
}
