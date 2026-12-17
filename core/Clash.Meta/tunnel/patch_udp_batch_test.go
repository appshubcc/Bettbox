package tunnel

import (
	"bytes"
	"errors"
	"net"
	"net/netip"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/net/packet"
	C "github.com/metacubex/mihomo/constant"
)

type batchWriteCall struct {
	addr     netip.AddrPort
	payloads [][]byte
	single   bool
}

type mockBatchWriteBack struct {
	calls   []batchWriteCall
	failAt  int
	callNum int
}

func (w *mockBatchWriteBack) WriteBack(b []byte, addr net.Addr) (int, error) {
	return len(b), nil
}

func (w *mockBatchWriteBack) WriteBackAddrPort(b []byte, addr netip.AddrPort) (int, error) {
	w.callNum++
	cp := append([]byte(nil), b...)
	w.calls = append(w.calls, batchWriteCall{addr: addr, payloads: [][]byte{cp}, single: true})
	if w.failAt > 0 && w.callNum == w.failAt {
		return 0, errors.New("write single error")
	}
	return len(b), nil
}

func (w *mockBatchWriteBack) WriteBatchBackAddrPort(payloads [][]byte, addr netip.AddrPort) (int, error) {
	w.callNum++
	copied := make([][]byte, len(payloads))
	for i, p := range payloads {
		copied[i] = append([]byte(nil), p...)
	}
	w.calls = append(w.calls, batchWriteCall{addr: addr, payloads: copied})
	if w.failAt > 0 && w.callNum == w.failAt {
		return 0, errors.New("write batch error")
	}
	return len(payloads), nil
}

type mockBatchReader struct {
	batches [][]packet.BatchPacket
	idx     int
	puts    atomic.Int32
}

func (r *mockBatchReader) WaitReadBatchFrom(dst []packet.BatchPacket) (int, func(), error) {
	if r.idx >= len(r.batches) {
		return 0, nil, net.ErrClosed
	}
	src := r.batches[r.idx]
	r.idx++
	n := copy(dst, src)
	return n, func() { r.puts.Add(1) }, nil
}

type mockReplaceablePC struct {
	C.PacketConn
	inner       any
	replaceable bool
}

func (m *mockReplaceablePC) Upstream() any           { return m.inner }
func (m *mockReplaceablePC) ReaderReplaceable() bool { return m.replaceable }

type mockTrackerPC struct {
	C.PacketConn
	inner      any
	downloaded atomic.Int64
}

func (m *mockTrackerPC) Upstream() any               { return m.inner }
func (m *mockTrackerPC) RecordDownloaded(n int64)    { m.downloaded.Add(n) }
func (m *mockTrackerPC) SetReadDeadline(t time.Time) error { return nil }
func (m *mockTrackerPC) Close() error                      { return nil }

func TestResolveUDPBatchReaderRespectsReplaceable(t *testing.T) {
	br := &mockBatchReader{}
	wrappedOK := &mockTrackerPC{
		inner: &mockReplaceablePC{inner: br, replaceable: true},
	}
	gotReader, onDown := resolveUDPBatchReader(wrappedOK)
	if gotReader != br || onDown == nil {
		t.Fatalf("expected resolved batchReader and recorder, got (%v, %v)", gotReader, onDown != nil)
	}
	onDown(123)
	if wrappedOK.downloaded.Load() != 123 {
		t.Fatalf("downloaded=%d want=123", wrappedOK.downloaded.Load())
	}

	wrappedBlocked := &mockTrackerPC{
		inner: &mockReplaceablePC{inner: br, replaceable: false},
	}
	if r, _ := resolveUDPBatchReader(wrappedBlocked); r != nil {
		t.Fatal("non-replaceable wrapper must not be bypassed")
	}
}

func TestHandleUDPToLocalBatchGroupingAndNATRestore(t *testing.T) {
	s := newPacketSender().(*packetSender)
	fakeA := netip.MustParseAddr("198.18.0.1")
	realA := netip.MustParseAddr("1.1.1.1")
	realB := netip.MustParseAddr("8.8.8.8")
	s.AddMapping(&C.Metadata{DstIP: fakeA}, &C.Metadata{DstIP: realA})

	addrA := netip.AddrPortFrom(realA, 53)
	addrB := netip.AddrPortFrom(realB, 443)
	fallbackAddr := netip.MustParseAddrPort("9.9.9.9:53")

	reader := &mockBatchReader{
		batches: [][]packet.BatchPacket{
			{
				{Data: []byte("a1"), From: addrA},
				{Data: []byte("a2"), From: addrA},
				{Data: []byte("b1"), From: addrB},
				{Data: []byte("f1"), From: netip.AddrPort{}},
				{Data: []byte("a3"), From: addrA},
				{Data: []byte("a4"), From: addrA},
			},
		},
	}
	wb := &mockBatchWriteBack{}
	pc := &mockTrackerPC{inner: &mockReplaceablePC{inner: reader, replaceable: true}}

	handleUDPToLocalBatch(wb, wb, pc, reader, pc.RecordDownloaded, s, fallbackAddr)

	if reader.puts.Load() != 1 {
		t.Fatalf("puts=%d want=1", reader.puts.Load())
	}
	if pc.downloaded.Load() != 12 {
		t.Fatalf("downloaded=%d want=12", pc.downloaded.Load())
	}
	if len(wb.calls) != 4 {
		t.Fatalf("expected 4 write runs, got %d: %+v", len(wb.calls), wb.calls)
	}
	expectRestoredA := netip.AddrPortFrom(fakeA, 53)
	if wb.calls[0].single || wb.calls[0].addr != expectRestoredA || len(wb.calls[0].payloads) != 2 {
		t.Fatalf("run0 mismatch: %+v", wb.calls[0])
	}
	if !wb.calls[1].single || wb.calls[1].addr != addrB || !bytes.Equal(wb.calls[1].payloads[0], []byte("b1")) {
		t.Fatalf("run1 mismatch: %+v", wb.calls[1])
	}
	if !wb.calls[2].single || wb.calls[2].addr != fallbackAddr || !bytes.Equal(wb.calls[2].payloads[0], []byte("f1")) {
		t.Fatalf("run2 mismatch: %+v", wb.calls[2])
	}
	if wb.calls[3].single || wb.calls[3].addr != expectRestoredA || len(wb.calls[3].payloads) != 2 {
		t.Fatalf("run3 mismatch: %+v", wb.calls[3])
	}
}

func TestHandleUDPToLocalBatchCallsPutOnWriteError(t *testing.T) {
	s := newPacketSender().(*packetSender)
	addrA := netip.MustParseAddrPort("1.1.1.1:53")
	reader := &mockBatchReader{
		batches: [][]packet.BatchPacket{
			{
				{Data: []byte("x1"), From: addrA},
				{Data: []byte("x2"), From: addrA},
			},
		},
	}
	wb := &mockBatchWriteBack{failAt: 1}
	pc := &mockTrackerPC{inner: reader}

	handleUDPToLocalBatch(wb, wb, pc, reader, pc.RecordDownloaded, s, addrA)

	if reader.puts.Load() != 1 {
		t.Fatalf("put must be called on write error, got puts=%d", reader.puts.Load())
	}
}
