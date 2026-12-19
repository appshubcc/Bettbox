//go:build linux || android

package packet

import (
	"bytes"
	"net"
	"testing"
	"time"
)

func TestGSORunLength(t *testing.T) {
	p100 := make([]byte, 100)
	p50 := make([]byte, 50)
	p1500 := make([]byte, 1500)

	if n, seg, tot := gsoRunLength(nil); n != 0 || seg != 0 || tot != 0 {
		t.Fatalf("nil: got (%d,%d,%d), want (0,0,0)", n, seg, tot)
	}
	if n, _, _ := gsoRunLength([][]byte{p100}); n != 0 {
		t.Fatalf("single packet: got %d, want 0", n)
	}
	if n, _, _ := gsoRunLength([][]byte{p1500, p1500}); n != 0 {
		t.Fatalf("oversize >1472: got %d, want 0", n)
	}
	if n, seg, tot := gsoRunLength([][]byte{p100, p100, p100}); n != 3 || seg != 100 || tot != 300 {
		t.Fatalf("equal run: got (%d,%d,%d), want (3,100,300)", n, seg, tot)
	}
	// Shorter tail segment terminates the GSO run inclusively.
	if n, seg, tot := gsoRunLength([][]byte{p100, p100, p50, p100}); n != 3 || seg != 100 || tot != 250 {
		t.Fatalf("short tail run: got (%d,%d,%d), want (3,100,250)", n, seg, tot)
	}
	// Increasing length cannot start a GSO run.
	if n, _, _ := gsoRunLength([][]byte{p50, p100}); n != 0 {
		t.Fatalf("increasing len: got %d, want 0", n)
	}
	// Cap at udpGSOMaxSegments and udpGSOMaxPayload.
	many := make([][]byte, 80)
	for i := range many {
		many[i] = make([]byte, 1400)
	}
	n, seg, tot := gsoRunLength(many)
	if n < 2 || n > udpGSOMaxSegments || seg != 1400 || tot > udpGSOMaxPayload || tot != n*1400 {
		t.Fatalf("large batch cap: got (%d,%d,%d)", n, seg, tot)
	}
}

func testWriteBatchLoopback(t *testing.T, network, addr string) {
	t.Helper()
	srv, err := net.ListenPacket(network, addr)
	if err != nil {
		t.Skipf("listen %s %s failed: %v", network, addr, err)
	}
	defer srv.Close()

	cliRaw, err := net.ListenPacket(network, addr)
	if err != nil {
		t.Fatalf("client listen %s failed: %v", network, err)
	}
	defer cliRaw.Close()

	epc := NewEnhancePacketConn(cliRaw)
	bw, ok := epc.(BatchWriteTo)
	if !ok {
		t.Fatalf("expected %T to implement BatchWriteTo", epc)
	}
	br, ok := NewEnhancePacketConn(srv).(BatchWaitReadFrom)
	if !ok {
		t.Fatalf("expected server epc to implement BatchWaitReadFrom")
	}

	dst := srv.LocalAddr().(*net.UDPAddr).AddrPort()

	// 1) Equal-length batch (exercises UDP_SEGMENT GSO or seamless sendmmsg fallback)
	equalBatch := make([][]byte, 8)
	for i := range equalBatch {
		b := bytes.Repeat([]byte{byte('A' + i)}, 128)
		b[0] = byte(i)
		equalBatch[i] = b
	}
	sent, err := bw.WriteBatchTo(equalBatch, dst)
	if err != nil || sent != len(equalBatch) {
		t.Fatalf("WriteBatchTo(equal) = (%d, %v), want (%d, nil)", sent, err, len(equalBatch))
	}

	// 2) Mixed-length batch (exercises sendmmsg)
	mixedBatch := [][]byte{
		[]byte("short"),
		bytes.Repeat([]byte("M"), 200),
		[]byte("tail-packet-12345"),
	}
	sent, err = bw.WriteBatchTo(mixedBatch, dst)
	if err != nil || sent != len(mixedBatch) {
		t.Fatalf("WriteBatchTo(mixed) = (%d, %v), want (%d, nil)", sent, err, len(mixedBatch))
	}

	want := append(equalBatch, mixedBatch...)
	_ = srv.SetReadDeadline(time.Now().Add(2 * time.Second))
	got := make([][]byte, 0, len(want))
	var rbuf [16]BatchPacket
	for len(got) < len(want) {
		n, put, rerr := br.WaitReadBatchFrom(rbuf[:])
		if rerr != nil {
			t.Fatalf("WaitReadBatchFrom error after %d/%d packets: %v", len(got), len(want), rerr)
		}
		for i := 0; i < n; i++ {
			cp := append([]byte(nil), rbuf[i].Data...)
			got = append(got, cp)
		}
		if put != nil {
			put()
		}
	}

	if len(got) != len(want) {
		t.Fatalf("received %d packets, want %d", len(got), len(want))
	}
	for i := range want {
		if !bytes.Equal(got[i], want[i]) {
			t.Fatalf("packet %d mismatch: got len=%d, want len=%d", i, len(got[i]), len(want[i]))
		}
	}
}

func TestWriteBatchToLoopbackIPv4(t *testing.T) {
	testWriteBatchLoopback(t, "udp4", "127.0.0.1:0")
}

func TestWriteBatchToLoopbackDualStack(t *testing.T) {
	testWriteBatchLoopback(t, "udp", "127.0.0.1:0")
}

func TestWriteBatchToLoopbackIPv6(t *testing.T) {
	testWriteBatchLoopback(t, "udp6", "[::1]:0")
}

func TestProbeUDPGSOAndLowerCap(t *testing.T) {
	supported := probeUDPGSO()
	t.Logf("probeUDPGSO() on current kernel = %v", supported)

	var c enhanceUDPConn
	c.lowerGSOMaxSeg(1472)
	if got := c.gsoMaxSeg.Load(); got != 1471 {
		t.Fatalf("after lowerGSOMaxSeg(1472): got %d, want 1471", got)
	}
	// Larger failure must not raise the cap back up.
	c.lowerGSOMaxSeg(1500)
	if got := c.gsoMaxSeg.Load(); got != 1471 {
		t.Fatalf("after lowerGSOMaxSeg(1500): got %d, want 1471", got)
	}
	// Failure at or below udpGSOMinSegSize disables GSO on this socket (1).
	c.lowerGSOMaxSeg(udpGSOMinSegSize)
	if got := c.gsoMaxSeg.Load(); got != 1 {
		t.Fatalf("after lowerGSOMaxSeg(%d): got %d, want 1", udpGSOMinSegSize, got)
	}
}
