package outbound

import (
	"errors"
	"net"
	"os"
	"testing"
	"time"

	N "github.com/metacubex/mihomo/common/net"
	"github.com/metacubex/mihomo/common/net/deadline"
	C "github.com/metacubex/mihomo/constant"
	anypipe "github.com/metacubex/mihomo/transport/anytls/pipe"
	"github.com/metacubex/mihomo/transport/trojan"
	"github.com/metacubex/mihomo/transport/vless"

	vmessSing "github.com/metacubex/sing-vmess"
	M "github.com/metacubex/sing/common/metadata"
	"github.com/metacubex/sing/common/uot"
)

type pipeConnAdapter struct {
	r *anypipe.PipeReader
	w *anypipe.PipeWriter
}

func (c *pipeConnAdapter) Read(p []byte) (int, error)  { return c.r.Read(p) }
func (c *pipeConnAdapter) Write(p []byte) (int, error) { return c.w.Write(p) }
func (c *pipeConnAdapter) Close() error                { _ = c.r.Close(); return c.w.Close() }
func (c *pipeConnAdapter) LocalAddr() net.Addr         { return &net.TCPAddr{} }
func (c *pipeConnAdapter) RemoteAddr() net.Addr        { return &net.TCPAddr{} }
func (c *pipeConnAdapter) SetDeadline(t time.Time) error {
	_ = c.r.SetReadDeadline(t)
	return c.w.SetWriteDeadline(t)
}
func (c *pipeConnAdapter) SetReadDeadline(t time.Time) error  { return c.r.SetReadDeadline(t) }
func (c *pipeConnAdapter) SetWriteDeadline(t time.Time) error { return c.w.SetWriteDeadline(t) }

func hasDeadlineWrapper(pc C.PacketConn) bool {
	cpc, ok := pc.(*packetConn)
	if !ok {
		return false
	}
	switch cpc.EnhancePacketConn.(type) {
	case *deadline.EnhancePacketConn, *deadline.EnhanceSingPacketConn:
		return true
	default:
		return false
	}
}

func assertNativeReadTimeout(t *testing.T, name string, pc C.PacketConn) {
	t.Helper()
	if hasDeadlineWrapper(pc) {
		t.Fatalf("%s unexpectedly wrapped in DeadlineEnhancePacketConn", name)
	}
	if err := pc.SetReadDeadline(time.Now().Add(25 * time.Millisecond)); err != nil {
		t.Fatalf("%s SetReadDeadline failed: %v", name, err)
	}
	start := time.Now()
	_, put, _, err := pc.WaitReadFrom()
	if put != nil {
		put()
	}
	if !errors.Is(err, os.ErrDeadlineExceeded) {
		t.Fatalf("%s WaitReadFrom err = %v, want os.ErrDeadlineExceeded", name, err)
	}
	if elapsed := time.Since(start); elapsed > 500*time.Millisecond {
		t.Fatalf("%s WaitReadFrom timed out too slowly: %v", name, elapsed)
	}
}

func TestNativeDeadlineBypassAndTimeoutForMainstreamProtocols(t *testing.T) {
	base := NewBase(BaseOption{Name: "test", Addr: "127.0.0.1:443", Type: C.Direct})
	dst := &net.UDPAddr{IP: net.IPv4(198, 51, 100, 10), Port: 9002}

	t.Run("trojan", func(t *testing.T) {
		c1, c2 := net.Pipe()
		defer c1.Close()
		defer c2.Close()
		pc := newPacketConn(trojan.NewPacketConn(c1), base, true)
		assertNativeReadTimeout(t, "trojan", pc)
	})

	t.Run("vless-plain", func(t *testing.T) {
		c1, c2 := net.Pipe()
		defer c1.Close()
		defer c2.Close()
		client, err := vless.NewClient("ecaffd81-1128-4fd8-a991-a2555206046d", nil)
		if err != nil {
			t.Fatal(err)
		}
		pc := newPacketConn(N.NewThreadSafePacketConn(client.PacketConn(c1, dst)), base, true)
		assertNativeReadTimeout(t, "vless-plain", pc)
	})

	t.Run("vless-xudp", func(t *testing.T) {
		c1, c2 := net.Pipe()
		defer c1.Close()
		defer c2.Close()
		var gid [8]byte
		pc := newPacketConn(N.NewThreadSafePacketConn(vmessSing.NewXUDPConn(c1, gid, M.SocksaddrFromNet(dst))), base, true)
		assertNativeReadTimeout(t, "vless-xudp", pc)
	})

	t.Run("anytls-uot", func(t *testing.T) {
		pr, pw := anypipe.Pipe()
		c := &pipeConnAdapter{r: pr, w: pw}
		defer c.Close()
		pc := newPacketConn(N.NewThreadSafePacketConn(uot.NewLazyConn(c, uot.Request{Destination: M.SocksaddrFromNet(dst)})), base, true)
		assertNativeReadTimeout(t, "anytls-uot", pc)
	})

	t.Run("vmess-packetconn", func(t *testing.T) {
		c1, c2 := net.Pipe()
		defer c1.Close()
		defer c2.Close()
		pc := newPacketConn(newVmessPacketConn(c1, dst), base, true)
		assertNativeReadTimeout(t, "vmess-packetconn", pc)
	})
}

type discardConn struct {
	net.Conn
	writes int
}

func (d *discardConn) Write(p []byte) (int, error) {
	d.writes++
	return len(p), nil
}

func TestVmessPacketConnWriteToMatchAndMismatch(t *testing.T) {
	dc := &discardConn{}
	dst := &net.UDPAddr{IP: net.IPv4(198, 51, 100, 10), Port: 9002}
	sameVal := &net.UDPAddr{IP: net.IPv4(198, 51, 100, 10).To16(), Port: 9002}
	diffPort := &net.UDPAddr{IP: net.IPv4(198, 51, 100, 10), Port: 9003}
	diffIP := &net.UDPAddr{IP: net.IPv4(198, 51, 100, 11), Port: 9002}

	pc := newVmessPacketConn(dc, dst)
	payload := []byte("vmess-udp-payload")

	if n, err := pc.WriteTo(payload, dst); err != nil || n != len(payload) {
		t.Fatalf("same-ptr WriteTo failed: n=%d err=%v", n, err)
	}
	if n, err := pc.WriteTo(payload, sameVal); err != nil || n != len(payload) {
		t.Fatalf("v4-mapped same-addr WriteTo failed: n=%d err=%v", n, err)
	}
	if _, err := pc.WriteTo(payload, diffPort); !errors.Is(err, ErrUDPRemoteAddrMismatch) {
		t.Fatalf("diffPort err = %v, want ErrUDPRemoteAddrMismatch", err)
	}
	if _, err := pc.WriteTo(payload, diffIP); !errors.Is(err, ErrUDPRemoteAddrMismatch) {
		t.Fatalf("diffIP err = %v, want ErrUDPRemoteAddrMismatch", err)
	}
	if _, err := pc.WriteTo(payload, nil); !errors.Is(err, ErrUDPRemoteAddrMismatch) {
		t.Fatalf("nil addr err = %v, want ErrUDPRemoteAddrMismatch", err)
	}
	if dc.writes != 2 {
		t.Fatalf("writes = %d, want 2", dc.writes)
	}
	if allocs := testing.AllocsPerRun(100, func() {
		if _, err := pc.WriteTo(payload, sameVal); err != nil {
			t.Fatal(err)
		}
	}); allocs != 0 {
		t.Fatalf("vmessPacketConn.WriteTo allocs = %.1f, want 0", allocs)
	}
}
