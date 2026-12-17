package sing

import (
	"context"
	"net"
	"net/netip"
	"sync"
	"testing"

	C "github.com/metacubex/mihomo/constant"

	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
	"github.com/metacubex/sing/common/network"
)

type mockDirectWriter struct {
	lastWriteTo []byte
	lastAddr    netip.AddrPort
	batchCount  int
	singleCount int
}

func (w *mockDirectWriter) WritePacket(buffer *buf.Buffer, destination M.Socksaddr) error {
	buffer.Release()
	return nil
}

func (w *mockDirectWriter) WriteTo(p []byte, addr net.Addr) (int, error) {
	w.lastWriteTo = append([]byte(nil), p...)
	w.singleCount++
	return len(p), nil
}

func (w *mockDirectWriter) WriteBackAddrPort(b []byte, addr netip.AddrPort) (int, error) {
	w.lastWriteTo = append([]byte(nil), b...)
	w.lastAddr = addr
	w.singleCount++
	return len(b), nil
}

func (w *mockDirectWriter) WriteBatchBackAddrPort(payloads [][]byte, addr netip.AddrPort) (int, error) {
	w.lastAddr = addr
	w.batchCount += len(payloads)
	return len(payloads), nil
}

type mockCaptureTunnel struct {
	C.Tunnel
	pkt C.UDPPacket
}

func (t *mockCaptureTunnel) HandleUDPPacket(pkt C.UDPPacket, meta *C.Metadata) {
	t.pkt = pkt
}

func TestPacketLockFreeDirectAndBatchWriteBack(t *testing.T) {
	tun := &mockCaptureTunnel{}
	h := &ListenerHandler{ListenerConfig: ListenerConfig{Tunnel: tun, Type: C.TUN}}
	w := &mockDirectWriter{}
	src := netip.MustParseAddrPort("172.19.0.1:40000")
	dst := netip.MustParseAddrPort("1.1.1.1:53")
	meta := M.Metadata{
		Source:      M.SocksaddrFromNetIP(src),
		Destination: M.SocksaddrFromNetIP(dst),
	}

	b := buf.NewSize(4)
	_, _ = b.Write([]byte("ping"))
	h.NewDirectPacketWithRejecter(context.Background(), src, b, meta, w, nil)

	p, ok := tun.pkt.(*packet)
	if !ok {
		t.Fatal("expected *packet")
	}
	defer p.Drop()
	if p.mutex != nil || p.writer != nil {
		t.Fatal("expected lock-free directWriter without mutex or pointer indirection")
	}

	if _, err := p.WriteBackAddrPort([]byte("pong"), dst); err != nil {
		t.Fatalf("WriteBackAddrPort failed: %v", err)
	}
	if w.singleCount != 1 || w.lastAddr != dst {
		t.Fatalf("singleCount=%d lastAddr=%v", w.singleCount, w.lastAddr)
	}

	n, err := p.WriteBatchBackAddrPort([][]byte{[]byte("a"), []byte("bb")}, dst)
	if err != nil || n != 2 {
		t.Fatalf("WriteBatchBackAddrPort=(%d, %v)", n, err)
	}
	if w.batchCount != 2 {
		t.Fatalf("batchCount=%d want=2", w.batchCount)
	}
}

func TestPacketLockedClosedWriterReturnsError(t *testing.T) {
	var mu sync.Mutex
	var w network.NetPacketWriter = &mockDirectWriter{}
	p := &packet{writer: &w, mutex: &mu}
	dst := netip.MustParseAddrPort("8.8.8.8:53")

	if _, err := p.WriteBackAddrPort([]byte("ok"), dst); err != nil {
		t.Fatalf("expected success before close: %v", err)
	}
	mu.Lock()
	w = nil
	mu.Unlock()

	if _, err := p.WriteBackAddrPort([]byte("fail"), dst); err == nil {
		t.Fatal("expected error after writer cleared")
	}
	if _, err := p.WriteBatchBackAddrPort([][]byte{[]byte("fail")}, dst); err == nil {
		t.Fatal("expected batch error after writer cleared")
	}
	if _, err := p.WriteBack([]byte("fail"), net.UDPAddrFromAddrPort(dst)); err == nil {
		t.Fatal("expected WriteBack error after writer cleared")
	}
}
