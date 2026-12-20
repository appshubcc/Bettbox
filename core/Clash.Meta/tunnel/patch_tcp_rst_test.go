package tunnel

import (
	"net"
	"testing"
	"time"

	N "github.com/metacubex/mihomo/common/net"
)

type mockLingerConn struct {
	net.Conn
	lingerSet bool
	lingerVal int
}

func (c *mockLingerConn) SetLinger(sec int) error {
	c.lingerSet = true
	c.lingerVal = sec
	return nil
}

func (c *mockLingerConn) Read([]byte) (int, error)         { return 0, nil }
func (c *mockLingerConn) Write(b []byte) (int, error)      { return len(b), nil }
func (c *mockLingerConn) Close() error                     { return nil }
func (c *mockLingerConn) LocalAddr() net.Addr              { return &net.TCPAddr{} }
func (c *mockLingerConn) RemoteAddr() net.Addr             { return &net.TCPAddr{} }
func (c *mockLingerConn) SetDeadline(time.Time) error      { return nil }
func (c *mockLingerConn) SetReadDeadline(time.Time) error  { return nil }
func (c *mockLingerConn) SetWriteDeadline(time.Time) error { return nil }

func TestAbortTCPConnUnwrapsBufferedConn(t *testing.T) {
	base := &mockLingerConn{}
	wrapped := N.NewBufferedConn(base)
	abortTCPConn(wrapped)
	if !base.lingerSet || base.lingerVal != 0 {
		t.Fatalf("expected SetLinger(0) to be called through BufferedConn, got set=%v val=%d", base.lingerSet, base.lingerVal)
	}
}

func TestAbortTCPConnNoopOnPlainPipe(t *testing.T) {
	c1, c2 := net.Pipe()
	defer c1.Close()
	defer c2.Close()
	// Should not panic when underlying conn does not implement SetLinger.
	abortTCPConn(N.NewBufferedConn(c1))
}
