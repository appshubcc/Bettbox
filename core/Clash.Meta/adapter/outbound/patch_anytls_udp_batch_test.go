package outbound

import (
	"bytes"
	"net"
	"net/netip"
	"testing"

	"github.com/metacubex/mihomo/common/net/packet"
	M "github.com/metacubex/sing/common/metadata"
	"github.com/metacubex/sing/common/uot"
)

func TestUOTBatchPacketConnRoundTrip(t *testing.T) {
	c1, c2 := net.Pipe()
	defer c1.Close()
	defer c2.Close()

	dst4 := netip.MustParseAddrPort("198.51.100.10:47003")
	dst6 := netip.MustParseAddrPort("[2001:db8::1]:5353")
	pc := newUOTBatchPacketConn(c1, uot.Request{
		Destination: M.SocksaddrFromNetIP(dst4),
	})
	var _ packet.BatchWriteTo = pc

	// Build a burst > 32 KiB (40 x 1200B = 48 KiB) to test multi-slab flushing + first-packet init.
	batch4 := make([][]byte, 40)
	for i := range batch4 {
		p := make([]byte, 1200)
		p[0] = byte(i)
		p[len(p)-1] = byte(255 - i)
		batch4[i] = p
	}
	batch6 := [][]byte{[]byte("v6-alpha"), []byte("v6-beta-123456")}

	errCh := make(chan error, 1)
	go func() {
		var werr error
		defer func() {
			if werr != nil {
				_ = c1.Close()
			}
			errCh <- werr
		}()
		n, err := pc.WriteBatchTo(batch4, dst4)
		if err != nil || n != len(batch4) {
			werr = err
			return
		}
		// Interleave a regular WriteTo and an IPv6 batch
		if _, err := pc.WriteTo([]byte("single-pkt"), net.UDPAddrFromAddrPort(dst4)); err != nil {
			werr = err
			return
		}
		n, err = pc.WriteBatchTo(batch6, dst6)
		if err != nil || n != len(batch6) {
			werr = err
			return
		}
	}()

	req, err := uot.ReadRequest(c2)
	if err != nil {
		t.Fatalf("uot.ReadRequest err: %v", err)
	}
	if req.IsConnect {
		t.Fatal("expected IsConnect=false")
	}
	srv := uot.NewConn(c2, *req)

	rbuf := make([]byte, 4096)
	for i, want := range batch4 {
		n, addr, err := srv.ReadFrom(rbuf)
		if err != nil {
			t.Fatalf("ReadFrom batch4[%d] err: %v", i, err)
		}
		if addr.String() != dst4.String() {
			t.Fatalf("batch4[%d] addr = %s, want %s", i, addr, dst4)
		}
		if !bytes.Equal(rbuf[:n], want) {
			t.Fatalf("batch4[%d] payload mismatch", i)
		}
	}

	n, addr, err := srv.ReadFrom(rbuf)
	if err != nil || addr.String() != dst4.String() || string(rbuf[:n]) != "single-pkt" {
		t.Fatalf("single WriteTo read = (%q, %v, %v)", string(rbuf[:n]), addr, err)
	}

	for i, want := range batch6 {
		n, addr, err := srv.ReadFrom(rbuf)
		if err != nil {
			t.Fatalf("ReadFrom batch6[%d] err: %v", i, err)
		}
		if addr.String() != dst6.String() {
			t.Fatalf("batch6[%d] addr = %s, want %s", i, addr, dst6)
		}
		if !bytes.Equal(rbuf[:n], want) {
			t.Fatalf("batch6[%d] payload mismatch", i)
		}
	}

	if err := <-errCh; err != nil {
		t.Fatalf("writer err: %v", err)
	}
}
