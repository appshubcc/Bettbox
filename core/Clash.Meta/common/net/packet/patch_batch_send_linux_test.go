//go:build linux || android

package packet

import (
	"bytes"
	"net"
	"testing"
	"time"
)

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

	// 1) Equal-length batch via sendmmsg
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

	// 2) Mixed-length batch via sendmmsg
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
