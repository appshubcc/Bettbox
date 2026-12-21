package tunnel

import (
	"context"
	"net"
	"net/netip"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/net/packet"
	C "github.com/metacubex/mihomo/constant"
)

type mockBatchPacketConn struct {
	C.PacketConn
	mu       sync.Mutex
	batches  []int
	dsts     []netip.AddrPort
	bytes    int64
	uploaded atomic.Int64
	doneCh   chan struct{}
	wantPkts int
	gotPkts  int
}

func (m *mockBatchPacketConn) WriteBatchTo(payloads [][]byte, dst netip.AddrPort) (int, error) {
	m.mu.Lock()
	m.batches = append(m.batches, len(payloads))
	m.dsts = append(m.dsts, dst)
	for _, p := range payloads {
		m.bytes += int64(len(p))
	}
	m.gotPkts += len(payloads)
	done := m.wantPkts > 0 && m.gotPkts >= m.wantPkts
	m.mu.Unlock()
	if done && m.doneCh != nil {
		select {
		case <-m.doneCh:
		default:
			close(m.doneCh)
		}
	}
	return len(payloads), nil
}

func (m *mockBatchPacketConn) RecordUploaded(n int64) {
	m.uploaded.Add(n)
}

func (m *mockBatchPacketConn) Upstream() any                   { return m }
func (m *mockBatchPacketConn) WriterReplaceable() bool         { return true }
func (m *mockBatchPacketConn) SetReadDeadline(time.Time) error { return nil }
func (m *mockBatchPacketConn) ResolveUDP(context.Context, *C.Metadata) error {
	return nil
}

type mockTrackedWrapper struct {
	C.PacketConn
	inner    any
	uploaded atomic.Int64
}

func (w *mockTrackedWrapper) RecordUploaded(n int64) { w.uploaded.Add(n) }
func (w *mockTrackedWrapper) Upstream() any          { return w.inner }

type mockNonReplaceableWrapper struct {
	C.PacketConn
	inner any
}

func (w *mockNonReplaceableWrapper) Upstream() any           { return w.inner }
func (w *mockNonReplaceableWrapper) WriterReplaceable() bool { return false }

type batchMockUDPPacket struct {
	data    []byte
	dropped atomic.Int32
	lAddr   net.Addr
}

func (p *batchMockUDPPacket) Data() []byte                            { return p.data }
func (p *batchMockUDPPacket) WriteBack([]byte, net.Addr) (int, error) { return 0, nil }
func (p *batchMockUDPPacket) Drop()                                   { p.dropped.Add(1) }
func (p *batchMockUDPPacket) LocalAddr() net.Addr                     { return p.lAddr }

func TestResolveUDPBatchWriter(t *testing.T) {
	base := &mockBatchPacketConn{}
	wrapped := &mockTrackedWrapper{inner: base}
	bw, onUp := resolveUDPBatchWriter(wrapped)
	if bw == nil || onUp == nil {
		t.Fatalf("expected non-nil batchWriter and onUpload, got (bw=%v, onUp!=nil=%v)", bw, onUp != nil)
	}
	onUp(42)
	if wrapped.uploaded.Load() != 42 {
		t.Fatalf("uploaded = %d, want 42", wrapped.uploaded.Load())
	}

	blocked := &mockTrackedWrapper{inner: &mockNonReplaceableWrapper{inner: base}}
	if bw2, _ := resolveUDPBatchWriter(blocked); bw2 != nil {
		t.Fatalf("expected nil batchWriter when intermediate wrapper is not WriterReplaceable")
	}
}

func TestPacketSenderSendBatchGroupingAndAccounting(t *testing.T) {
	addrA := netip.MustParseAddrPort("198.51.100.10:9002")
	addrB := netip.MustParseAddrPort("198.51.100.30:9002")

	base := &mockBatchPacketConn{
		doneCh:   make(chan struct{}),
		wantPkts: 5,
	}
	tracked := &mockTrackedWrapper{PacketConn: base, inner: base}

	s := newPacketSender().(*packetSender)
	s.Process(tracked, nil)

	dsts := []netip.AddrPort{addrA, addrA, addrB, addrB, addrA}
	rawPkts := make([]*batchMockUDPPacket, len(dsts))
	adapters := make([]C.PacketAdapter, len(dsts))
	var wantBytes int64
	for i, d := range dsts {
		payload := make([]byte, 100+i*10)
		wantBytes += int64(len(payload))
		mp := &batchMockUDPPacket{data: payload, lAddr: &net.UDPAddr{IP: net.IPv4(10, 0, 0, 1), Port: 50000}}
		rawPkts[i] = mp
		meta := &C.Metadata{
			NetWork: C.UDP,
			SrcIP:   netip.MustParseAddr("10.0.0.1"),
			SrcPort: 50000,
			DstIP:   d.Addr(),
			DstPort: d.Port(),
		}
		adapters[i] = C.NewPacketAdapter(mp, meta)
	}

	s.SendBatch(adapters)

	select {
	case <-base.doneCh:
	case <-time.After(2 * time.Second):
		t.Fatalf("timed out waiting for batch send")
	}
	for deadline := time.Now().Add(2 * time.Second); rawPkts[len(rawPkts)-1].dropped.Load() == 0 && time.Now().Before(deadline); {
		time.Sleep(time.Millisecond)
	}
	s.Close()

	base.mu.Lock()
	defer base.mu.Unlock()
	if len(base.batches) != 3 || base.batches[0] != 2 || base.batches[1] != 2 || base.batches[2] != 1 {
		t.Fatalf("batch grouping = %v, want [2 2 1]", base.batches)
	}
	if base.dsts[0] != addrA || base.dsts[1] != addrB || base.dsts[2] != addrA {
		t.Fatalf("batch dsts = %v, want [%v %v %v]", base.dsts, addrA, addrB, addrA)
	}
	if base.bytes != wantBytes || tracked.uploaded.Load() != wantBytes {
		t.Fatalf("bytes=%d uploaded=%d, want %d", base.bytes, tracked.uploaded.Load(), wantBytes)
	}
	for i, mp := range rawPkts {
		if mp.dropped.Load() != 1 {
			t.Fatalf("packet %d dropped %d times, want 1", i, mp.dropped.Load())
		}
	}
}

var _ packet.BatchWriteTo = (*mockBatchPacketConn)(nil)
