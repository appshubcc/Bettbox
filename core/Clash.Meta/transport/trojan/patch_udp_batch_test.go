package trojan

import (
	"bytes"
	"net"
	"net/netip"
	"testing"
)

func TestPacketConnWriteBatchToRoundTrip(t *testing.T) {
	c1, c2 := net.Pipe()
	defer c1.Close()
	defer c2.Close()

	clientPC := NewPacketConn(c1)
	serverPC := NewPacketConn(c2)

	dst4 := netip.MustParseAddrPort("198.51.100.10:47003")
	dst6 := netip.MustParseAddrPort("[2001:db8::2]:8080")

	// 40 x 1200B (> 32 KiB slab) + empty + > maxLength (9000B splits into 8192 + 808)
	batch4 := make([][]byte, 40)
	for i := range batch4 {
		p := make([]byte, 1200)
		p[0] = byte(i)
		p[len(p)-1] = byte(0xaa ^ i)
		batch4[i] = p
	}
	oversized := bytes.Repeat([]byte{0x5a}, 9000)
	batch6 := [][]byte{[]byte("trojan-v6-1"), []byte("trojan-v6-2")}

	errCh := make(chan error, 1)
	go func() {
		if n, err := clientPC.WriteBatchTo(batch4, dst4); err != nil || n != len(batch4) {
			errCh <- err
			return
		}
		if n, err := clientPC.WriteBatchTo([][]byte{oversized}, dst4); err != nil || n != 1 {
			errCh <- err
			return
		}
		if n, err := clientPC.WriteBatchTo(batch6, dst6); err != nil || n != len(batch6) {
			errCh <- err
			return
		}
		errCh <- nil
	}()

	for i, want := range batch4 {
		data, put, addr, err := serverPC.WaitReadFrom()
		if err != nil {
			t.Fatalf("WaitReadFrom batch4[%d] err: %v", i, err)
		}
		if addr.String() != dst4.String() || !bytes.Equal(data, want) {
			put()
			t.Fatalf("batch4[%d] mismatch: addr=%v len=%d", i, addr, len(data))
		}
		put()
	}

	// Oversized 9000B splits into 8192 + 808
	var combined []byte
	for part := 0; part < 2; part++ {
		data, put, addr, err := serverPC.WaitReadFrom()
		if err != nil {
			t.Fatalf("WaitReadFrom oversized[%d] err: %v", part, err)
		}
		if addr.String() != dst4.String() {
			put()
			t.Fatalf("oversized[%d] addr = %v, want %v", part, addr, dst4)
		}
		combined = append(combined, data...)
		put()
	}
	if !bytes.Equal(combined, oversized) {
		t.Fatalf("oversized mismatch: got %d want %d", len(combined), len(oversized))
	}

	for i, want := range batch6 {
		data, put, addr, err := serverPC.WaitReadFrom()
		if err != nil {
			t.Fatalf("WaitReadFrom batch6[%d] err: %v", i, err)
		}
		if addr.String() != dst6.String() || !bytes.Equal(data, want) {
			put()
			t.Fatalf("batch6[%d] mismatch: addr=%v", i, addr)
		}
		put()
	}

	if err := <-errCh; err != nil {
		t.Fatalf("writer err: %v", err)
	}
}
