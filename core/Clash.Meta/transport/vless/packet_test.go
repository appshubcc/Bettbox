package vless

import (
	"bytes"
	"encoding/binary"
	"errors"
	"net"
	"os"
	"testing"
	"time"
)

type writeCountConn struct {
	net.Conn
	writeCalls int
	lastWrite  []byte
}

func (c *writeCountConn) Write(p []byte) (int, error) {
	c.writeCalls++
	c.lastWrite = append(c.lastWrite[:0], p...)
	return c.Conn.Write(p)
}

func TestPacketConnCoalescedSingleWriteAndRead(t *testing.T) {
	c1, c2 := net.Pipe()
	defer c1.Close()
	defer c2.Close()

	wc := &writeCountConn{Conn: c1}
	addr := &net.UDPAddr{IP: net.IPv4(198, 51, 100, 10), Port: 9002}
	tx := &PacketConn{Conn: wc, rAddr: addr}
	rx := &PacketConn{Conn: c2, rAddr: addr}

	payload := []byte("hello-vless-coalesced-udp")
	errCh := make(chan error, 1)
	go func() {
		n, err := tx.WriteTo(payload, addr)
		if err != nil {
			errCh <- err
			return
		}
		if n != len(payload) {
			errCh <- errors.New("short write count")
			return
		}
		errCh <- nil
	}()

	data, put, gotAddr, err := rx.WaitReadFrom()
	if err != nil {
		t.Fatalf("WaitReadFrom failed: %v", err)
	}
	defer put()
	if err := <-errCh; err != nil {
		t.Fatalf("WriteTo failed: %v", err)
	}
	if !bytes.Equal(data, payload) {
		t.Fatalf("WaitReadFrom got %q, want %q", data, payload)
	}
	if gotAddr != addr {
		t.Fatalf("WaitReadFrom addr = %v, want %v", gotAddr, addr)
	}
	if wc.writeCalls != 1 {
		t.Fatalf("expected 1 coalesced Write call, got %d", wc.writeCalls)
	}
	if gotLen := int(binary.BigEndian.Uint16(wc.lastWrite[:2])); gotLen != len(payload) {
		t.Fatalf("frame header length = %d, want %d", gotLen, len(payload))
	}

	// Verify oversize guard
	big := make([]byte, 0x10000)
	if _, err := tx.WriteTo(big, addr); err == nil {
		t.Fatalf("expected error for >65535 byte UDP payload")
	}

	// Verify native SetReadDeadline works through PacketConn
	_ = rx.SetReadDeadline(time.Now().Add(20 * time.Millisecond))
	var rbuf [64]byte
	_, _, rerr := rx.ReadFrom(rbuf[:])
	if !errors.Is(rerr, os.ErrDeadlineExceeded) {
		t.Fatalf("expected os.ErrDeadlineExceeded, got %v", rerr)
	}
}
