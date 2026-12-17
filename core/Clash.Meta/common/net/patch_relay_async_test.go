package net

import (
	"bytes"
	"io"
	"net"
	"sync"
	"sync/atomic"
	"syscall"
	"testing"
	"time"

	"github.com/metacubex/sing/common/buf"
	"github.com/metacubex/sing/common/network"
)

type mockAsyncReadableConn struct {
	net.Conn
	mu          sync.Mutex
	chunks      [][]byte
	eof         bool
	closed      bool
	cb          func()
	closeWrites int
	writeBuf    bytes.Buffer
}

func newMockAsyncReadableConn() *mockAsyncReadableConn {
	return &mockAsyncReadableConn{}
}

func (c *mockAsyncReadableConn) SetReadReadyCallback(fn func()) {
	c.mu.Lock()
	c.cb = fn
	ready := len(c.chunks) > 0 || c.eof || c.closed
	c.mu.Unlock()
	if fn != nil && ready {
		fn()
	}
}

func (c *mockAsyncReadableConn) push(data []byte) {
	c.mu.Lock()
	cp := append([]byte(nil), data...)
	c.chunks = append(c.chunks, cp)
	cb := c.cb
	c.mu.Unlock()
	if cb != nil {
		cb()
	}
}

func (c *mockAsyncReadableConn) pushEOF() {
	c.mu.Lock()
	c.eof = true
	cb := c.cb
	c.mu.Unlock()
	if cb != nil {
		cb()
	}
}

func (c *mockAsyncReadableConn) TryRead(p []byte) (int, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.closed {
		return 0, net.ErrClosed
	}
	if len(c.chunks) > 0 {
		n := copy(p, c.chunks[0])
		if n < len(c.chunks[0]) {
			c.chunks[0] = c.chunks[0][n:]
		} else {
			c.chunks = c.chunks[1:]
		}
		return n, nil
	}
	if c.eof {
		return 0, io.EOF
	}
	return 0, syscall.EAGAIN
}

func (c *mockAsyncReadableConn) Read(p []byte) (int, error) {
	return 0, io.EOF
}

func (c *mockAsyncReadableConn) Write(p []byte) (int, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.writeBuf.Write(p)
}

func (c *mockAsyncReadableConn) CloseWrite() error {
	c.mu.Lock()
	c.closeWrites++
	c.mu.Unlock()
	return nil
}

func (c *mockAsyncReadableConn) Close() error {
	c.mu.Lock()
	c.closed = true
	c.mu.Unlock()
	return nil
}

func (c *mockAsyncReadableConn) LocalAddr() net.Addr                { return nil }
func (c *mockAsyncReadableConn) RemoteAddr() net.Addr               { return nil }
func (c *mockAsyncReadableConn) SetDeadline(t time.Time) error      { return nil }
func (c *mockAsyncReadableConn) SetReadDeadline(t time.Time) error  { return nil }
func (c *mockAsyncReadableConn) SetWriteDeadline(t time.Time) error { return nil }

type mockCountedConn struct {
	net.Conn
	mu          sync.Mutex
	received    bytes.Buffer
	counted     atomic.Int64
	unwrapCount atomic.Int32
	closeWrite  atomic.Int32
	closed      atomic.Bool
	readBlockCh chan struct{}
}

func newMockCountedConn() *mockCountedConn {
	return &mockCountedConn{readBlockCh: make(chan struct{})}
}

func (c *mockCountedConn) Read(p []byte) (int, error) {
	<-c.readBlockCh
	return 0, io.EOF
}

func (c *mockCountedConn) Write(p []byte) (int, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.received.Write(p)
}

func (c *mockCountedConn) UnwrapWriter() (io.Writer, []network.CountFunc) {
	c.unwrapCount.Add(1)
	return &rawWriterAdapter{conn: c}, []network.CountFunc{func(n int64) {
		c.counted.Add(n)
	}}
}

func (c *mockCountedConn) CloseWrite() error {
	c.closeWrite.Add(1)
	return nil
}

func (c *mockCountedConn) Close() error {
	if c.closed.CompareAndSwap(false, true) {
		close(c.readBlockCh)
	}
	return nil
}

func (c *mockCountedConn) LocalAddr() net.Addr                { return nil }
func (c *mockCountedConn) RemoteAddr() net.Addr               { return nil }
func (c *mockCountedConn) SetDeadline(t time.Time) error      { return nil }
func (c *mockCountedConn) SetReadDeadline(t time.Time) error  { return nil }
func (c *mockCountedConn) SetWriteDeadline(t time.Time) error { return nil }

type rawWriterAdapter struct {
	conn *mockCountedConn
}

func (a *rawWriterAdapter) Write(p []byte) (int, error) {
	return a.conn.Write(p)
}

type mockHandshakeExtendedConn struct {
	net.Conn
	mu           sync.Mutex
	handshaked   atomic.Bool
	handshakeSeq bytes.Buffer
	inner        *mockInnerExtendedWriter
	readBlockCh  chan struct{}
	closed       atomic.Bool
}

type mockInnerExtendedWriter struct {
	mu       sync.Mutex
	received bytes.Buffer
	headroom int
	mtu      int
	sawBadHR bool
	sawOver  bool
}

func (w *mockInnerExtendedWriter) Write(p []byte) (int, error) {
	w.mu.Lock()
	defer w.mu.Unlock()
	return w.received.Write(p)
}

func (w *mockInnerExtendedWriter) WriteBuffer(buffer *buf.Buffer) error {
	defer buffer.Release()
	w.mu.Lock()
	defer w.mu.Unlock()
	if buffer.Start() < w.headroom {
		w.sawBadHR = true
	}
	if w.mtu > 0 && buffer.Len() > w.mtu {
		w.sawOver = true
	}
	_, err := w.received.Write(buffer.Bytes())
	return err
}

func (w *mockInnerExtendedWriter) FrontHeadroom() int { return w.headroom }
func (w *mockInnerExtendedWriter) WriterMTU() int     { return w.mtu }

func (c *mockHandshakeExtendedConn) Read(p []byte) (int, error) {
	<-c.readBlockCh
	return 0, io.EOF
}

func (c *mockHandshakeExtendedConn) Write(p []byte) (int, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.handshakeSeq.Write(p)
	c.handshaked.Store(true)
	return len(p), nil
}

func (c *mockHandshakeExtendedConn) WriteBuffer(buffer *buf.Buffer) error {
	defer buffer.Release()
	_, err := c.Write(buffer.Bytes())
	return err
}

func (c *mockHandshakeExtendedConn) Upstream() any { return c.inner }

func (c *mockHandshakeExtendedConn) WriterReplaceable() bool {
	return c.handshaked.Load()
}

func (c *mockHandshakeExtendedConn) WriterPossiblyReplaceable() bool {
	return !c.handshaked.Load()
}

func (c *mockHandshakeExtendedConn) Close() error {
	if c.closed.CompareAndSwap(false, true) {
		close(c.readBlockCh)
	}
	return nil
}

func (c *mockHandshakeExtendedConn) LocalAddr() net.Addr                { return nil }
func (c *mockHandshakeExtendedConn) RemoteAddr() net.Addr               { return nil }
func (c *mockHandshakeExtendedConn) SetDeadline(t time.Time) error      { return nil }
func (c *mockHandshakeExtendedConn) SetReadDeadline(t time.Time) error  { return nil }
func (c *mockHandshakeExtendedConn) SetWriteDeadline(t time.Time) error { return nil }

func TestGoAsyncUnboundedNoDeadlock(t *testing.T) {
	const count = 48
	started := make(chan struct{}, count)
	release := make(chan struct{})
	var done atomic.Int32
	for i := 0; i < count; i++ {
		GoAsync(func() {
			started <- struct{}{}
			<-release
			done.Add(1)
		})
	}
	deadline := time.After(3 * time.Second)
	for i := 0; i < count; i++ {
		select {
		case <-started:
		case <-deadline:
			close(release)
			t.Fatalf("only %d/%d tasks started; worker pool blocked", i, count)
		}
	}
	close(release)
	for wait := 0; wait < 100 && done.Load() < count; wait++ {
		time.Sleep(10 * time.Millisecond)
	}
	if got := done.Load(); got != count {
		t.Fatalf("expected %d done, got %d", count, got)
	}
}

func TestRelayAsyncCachesUnwrapAcrossWakeups(t *testing.T) {
	left := newMockAsyncReadableConn()
	right := newMockCountedConn()

	if !RelayAsync(left, right) {
		t.Fatal("RelayAsync returned false")
	}

	var expected bytes.Buffer
	for i := 0; i < 6; i++ {
		chunk := bytes.Repeat([]byte{byte('a' + i)}, 4096)
		expected.Write(chunk)
		left.push(chunk)
		time.Sleep(15 * time.Millisecond)
	}
	left.pushEOF()

	deadline := time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) {
		if right.closeWrite.Load() > 0 {
			break
		}
		time.Sleep(5 * time.Millisecond)
	}
	_ = right.Close()

	right.mu.Lock()
	got := append([]byte(nil), right.received.Bytes()...)
	right.mu.Unlock()

	if !bytes.Equal(got, expected.Bytes()) {
		t.Fatalf("received mismatch: got %d bytes, want %d bytes", len(got), expected.Len())
	}
	if right.counted.Load() != int64(expected.Len()) {
		t.Fatalf("counted=%d want=%d", right.counted.Load(), expected.Len())
	}
	if unwraps := right.unwrapCount.Load(); unwraps != 1 {
		t.Fatalf("expected UnwrapWriter once across wakeups, got %d", unwraps)
	}
}

func TestRelayAsyncPossiblyReplaceableThenExtended(t *testing.T) {
	left := newMockAsyncReadableConn()
	inner := &mockInnerExtendedWriter{headroom: 16, mtu: 1024}
	right := &mockHandshakeExtendedConn{
		inner:       inner,
		readBlockCh: make(chan struct{}),
	}

	if !RelayAsync(left, right) {
		t.Fatal("RelayAsync returned false")
	}

	first := []byte("hello-handshake")
	left.push(first)
	deadline := time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) && !right.handshaked.Load() {
		time.Sleep(5 * time.Millisecond)
	}
	if !right.handshaked.Load() {
		t.Fatal("handshake write did not occur")
	}

	second := bytes.Repeat([]byte("Z"), 2500)
	left.push(second)
	time.Sleep(30 * time.Millisecond)
	left.pushEOF()
	_ = right.Close()

	deadline = time.Now().Add(2 * time.Second)
	for time.Now().Before(deadline) {
		inner.mu.Lock()
		n := inner.received.Len()
		inner.mu.Unlock()
		if n >= len(second) {
			break
		}
		time.Sleep(5 * time.Millisecond)
	}

	right.mu.Lock()
	hsGot := append([]byte(nil), right.handshakeSeq.Bytes()...)
	right.mu.Unlock()
	if !bytes.Equal(hsGot, first) {
		t.Fatalf("handshake payload=%q want=%q", hsGot, first)
	}

	inner.mu.Lock()
	innerGot := append([]byte(nil), inner.received.Bytes()...)
	badHR := inner.sawBadHR
	overMTU := inner.sawOver
	inner.mu.Unlock()

	if !bytes.Equal(innerGot, second) {
		t.Fatalf("inner payload len=%d want=%d", len(innerGot), len(second))
	}
	if badHR {
		t.Fatal("inner writer did not receive required front headroom")
	}
	if overMTU {
		t.Fatal("inner writer received chunk exceeding WriterMTU")
	}
}
