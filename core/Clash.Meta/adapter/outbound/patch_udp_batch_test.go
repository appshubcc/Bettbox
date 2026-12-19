package outbound

import (
	"bytes"
	"encoding/base64"
	"net"
	"net/netip"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/net/packet"
	"github.com/metacubex/mihomo/transport/socks5"

	shadowsocks "github.com/metacubex/sing-shadowsocks2"
	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
)

type udpServerConn struct {
	pc   net.PacketConn
	peer net.Addr
}

func (c *udpServerConn) Read(b []byte) (int, error) {
	n, addr, err := c.pc.ReadFrom(b)
	if err == nil {
		c.peer = addr
	}
	return n, err
}

func (c *udpServerConn) Write(b []byte) (int, error)        { return c.pc.WriteTo(b, c.peer) }
func (c *udpServerConn) Close() error                       { return c.pc.Close() }
func (c *udpServerConn) LocalAddr() net.Addr                { return c.pc.LocalAddr() }
func (c *udpServerConn) RemoteAddr() net.Addr               { return c.peer }
func (c *udpServerConn) SetDeadline(t time.Time) error      { return c.pc.SetDeadline(t) }
func (c *udpServerConn) SetReadDeadline(t time.Time) error  { return c.pc.SetReadDeadline(t) }
func (c *udpServerConn) SetWriteDeadline(t time.Time) error { return c.pc.SetWriteDeadline(t) }

func testSSBatchMethod(t *testing.T, method shadowsocks.Method) {
	t.Helper()

	srvRaw, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatalf("listen server: %v", err)
	}
	defer srvRaw.Close()

	srvConn := &udpServerConn{pc: srvRaw}
	srvSS := method.DialPacketConn(srvConn)

	// Echo decrypted SS UDP packets back with their original destination as source.
	stopCh := make(chan struct{})
	go func() {
		defer close(stopCh)
		for {
			b := buf.NewPacket()
			dest, rerr := srvSS.ReadPacket(b)
			if rerr != nil {
				b.Release()
				return
			}
			_ = srvSS.WritePacket(b, dest)
		}
	}()

	cliRaw, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatalf("listen client: %v", err)
	}
	pc := newSSBatchPacketConn(method, cliRaw, srvRaw.LocalAddr())
	defer pc.Close()

	bw := pc.(packet.BatchWriteTo)
	br := pc.(packet.BatchWaitReadFrom)
	dst := netip.MustParseAddrPort("198.51.100.10:9002")

	// 1) Multi-packet batch write & batch read
	payloads := make([][]byte, 6)
	for i := range payloads {
		p := bytes.Repeat([]byte{byte('a' + i)}, 200)
		p[0] = byte(i)
		payloads[i] = p
	}
	nSent, err := bw.WriteBatchTo(payloads, dst)
	if err != nil || nSent != len(payloads) {
		t.Fatalf("WriteBatchTo = (%d, %v), want (%d, nil)", nSent, err, len(payloads))
	}

	_ = pc.SetReadDeadline(time.Now().Add(2 * time.Second))
	got := make([][]byte, 0, len(payloads))
	var rbuf [16]packet.BatchPacket
	for len(got) < len(payloads) {
		n, put, rerr := br.WaitReadBatchFrom(rbuf[:])
		if rerr != nil {
			t.Fatalf("WaitReadBatchFrom error: %v", rerr)
		}
		for i := 0; i < n; i++ {
			if rbuf[i].From != dst {
				t.Fatalf("packet %d From = %v, want %v", len(got), rbuf[i].From, dst)
			}
			got = append(got, append([]byte(nil), rbuf[i].Data...))
		}
		if put != nil {
			put()
		}
	}
	for i := range payloads {
		if !bytes.Equal(got[i], payloads[i]) {
			t.Fatalf("batch packet %d mismatch", i)
		}
	}

	// 2) Single-packet WriteTo & WaitReadFrom
	single := []byte("single-ss-udp-ping")
	if _, err := pc.WriteTo(single, net.UDPAddrFromAddrPort(dst)); err != nil {
		t.Fatalf("WriteTo failed: %v", err)
	}
	epc := pc.(packet.EnhancePacketConn)
	data, put, addr, err := epc.WaitReadFrom()
	if err != nil {
		t.Fatalf("WaitReadFrom failed: %v", err)
	}
	if !bytes.Equal(data, single) {
		t.Fatalf("single payload mismatch: got %q, want %q", data, single)
	}
	if ua, ok := addr.(*net.UDPAddr); !ok || ua.AddrPort() != dst {
		t.Fatalf("single addr = %v, want %v", addr, dst)
	}
	if put != nil {
		put()
	}

	_ = srvRaw.Close()
	<-stopCh
}

func TestSSBatchPacketConnAEAD(t *testing.T) {
	for _, cipher := range []string{"aes-128-gcm", "chacha20-ietf-poly1305"} {
		t.Run(cipher, func(t *testing.T) {
			m, err := shadowsocks.CreateMethod(cipher, shadowsocks.MethodOptions{Password: "bench-pass-123"})
			if err != nil {
				t.Fatalf("CreateMethod(%s): %v", cipher, err)
			}
			testSSBatchMethod(t, m)
		})
	}
}

func TestSSBatchPacketConn2022WriteBatch(t *testing.T) {
	key := base64.StdEncoding.EncodeToString(bytes.Repeat([]byte{0x42}, 16))
	m, err := shadowsocks.CreateMethod("2022-blake3-aes-128-gcm", shadowsocks.MethodOptions{
		Password: key,
		TimeFunc: time.Now,
	})
	if err != nil {
		t.Fatalf("CreateMethod(2022-blake3-aes-128-gcm): %v", err)
	}

	srvRaw, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatalf("listen server: %v", err)
	}
	defer srvRaw.Close()

	cliRaw, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatalf("listen client: %v", err)
	}
	pc := newSSBatchPacketConn(m, cliRaw, srvRaw.LocalAddr())
	defer pc.Close()

	bw := pc.(packet.BatchWriteTo)
	dst := netip.MustParseAddrPort("198.51.100.10:9002")
	// 20 x 1400B payloads exceed 2048B once SS-2022's ~1.2KB FrontHeadroom is added,
	// exercising Fix #3 (dynamic encBuf & flush-before-overflow slab packing).
	payloads := make([][]byte, 20)
	for i := range payloads {
		payloads[i] = bytes.Repeat([]byte{byte('A' + (i % 26))}, 1400)
	}
	nSent, err := bw.WriteBatchTo(payloads, dst)
	if err != nil || nSent != len(payloads) {
		t.Fatalf("SS-2022 WriteBatchTo = (%d, %v), want (%d, nil)", nSent, err, len(payloads))
	}
	if _, err := pc.WriteTo(bytes.Repeat([]byte("Z"), 1400), net.UDPAddrFromAddrPort(dst)); err != nil {
		t.Fatalf("SS-2022 WriteTo(1400B) failed: %v", err)
	}

	_ = srvRaw.SetReadDeadline(time.Now().Add(2 * time.Second))
	var rbuf [4096]byte
	for i := 0; i < len(payloads)+1; i++ {
		n, _, rerr := srvRaw.ReadFrom(rbuf[:])
		if rerr != nil || n < 1400 {
			t.Fatalf("server recv %d failed: n=%d err=%v", i, n, rerr)
		}
	}
}

func TestSocksPacketConnBatchRoundtrip(t *testing.T) {
	srv, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatalf("listen socks5 relay: %v", err)
	}
	defer srv.Close()

	// Echo raw RFC1928-framed UDP datagrams back unchanged.
	stopCh := make(chan struct{})
	go func() {
		defer close(stopCh)
		var b [2048]byte
		for {
			n, addr, rerr := srv.ReadFrom(b[:])
			if rerr != nil {
				return
			}
			_, _ = srv.WriteTo(b[:n], addr)
		}
	}()

	cliRaw, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatalf("listen client: %v", err)
	}
	c1, c2 := net.Pipe()
	defer c2.Close()

	pc := newSocksPacketConn(cliRaw, srv.LocalAddr().(*net.UDPAddr), c1)
	defer pc.Close()

	bw := pc.(packet.BatchWriteTo)
	br := pc.(packet.BatchWaitReadFrom)
	dst4 := netip.MustParseAddrPort("198.51.100.40:9002")
	dst6 := netip.MustParseAddrPort("[2001:db8::40]:9002")

	for _, dst := range []netip.AddrPort{dst4, dst6} {
		batch := make([][]byte, 5)
		for i := range batch {
			batch[i] = bytes.Repeat([]byte{byte('0' + i)}, 160)
		}
		nSent, err := bw.WriteBatchTo(batch, dst)
		if err != nil || nSent != len(batch) {
			t.Fatalf("WriteBatchTo(%v) = (%d,%v)", dst, nSent, err)
		}
		_ = pc.SetReadDeadline(time.Now().Add(2 * time.Second))
		got := make([][]byte, 0, len(batch))
		var rbuf [16]packet.BatchPacket
		for len(got) < len(batch) {
			n, put, rerr := br.WaitReadBatchFrom(rbuf[:])
			if rerr != nil {
				t.Fatalf("WaitReadBatchFrom(%v) error: %v", dst, rerr)
			}
			for i := 0; i < n; i++ {
				if rbuf[i].From != dst {
					t.Fatalf("From = %v, want %v", rbuf[i].From, dst)
				}
				got = append(got, append([]byte(nil), rbuf[i].Data...))
			}
			if put != nil {
				put()
			}
		}
		for i := range batch {
			if !bytes.Equal(got[i], batch[i]) {
				t.Fatalf("dst %v pkt %d mismatch", dst, i)
			}
		}
	}

	// Single-packet zero-alloc WriteTo & WaitReadFrom
	msg := []byte("single-socks5-udp")
	if _, err := pc.WriteTo(msg, net.UDPAddrFromAddrPort(dst4)); err != nil {
		t.Fatalf("WriteTo failed: %v", err)
	}
	epc := pc.(packet.EnhancePacketConn)
	data, put, addr, err := epc.WaitReadFrom()
	if err != nil {
		t.Fatalf("WaitReadFrom failed: %v", err)
	}
	if !bytes.Equal(data, msg) || addr.(*net.UDPAddr).AddrPort() != dst4 {
		t.Fatalf("single roundtrip mismatch: data=%q addr=%v", data, addr)
	}
	if put != nil {
		put()
	}

	_ = srv.Close()
	<-stopCh
}

func TestDecodeSocks5UDPZeroCopyEdgeCases(t *testing.T) {
	// Short packet
	if _, _, ok := decodeSocks5UDPZeroCopy([]byte{0, 0, 0}); ok {
		t.Fatal("expected short packet to fail")
	}
	// Non-zero FRAG byte
	frag := []byte{0, 0, 1, socks5.AtypIPv4, 1, 2, 3, 4, 0, 80, 'x'}
	if _, _, ok := decodeSocks5UDPZeroCopy(frag); ok {
		t.Fatal("expected fragmented packet to fail")
	}
	// Unknown ATYP
	badAtyp := []byte{0, 0, 0, 0x09, 1, 2, 3, 4, 0, 80, 'x'}
	if _, _, ok := decodeSocks5UDPZeroCopy(badAtyp); ok {
		t.Fatal("expected unknown atyp to fail")
	}
	// Domain name with IP string
	dom := append([]byte{0, 0, 0, socks5.AtypDomainName, 9}, []byte("127.0.0.1")...)
	dom = append(dom, 0x00, 0x35, 'o', 'k')
	payload, from, ok := decodeSocks5UDPZeroCopy(dom)
	if !ok || string(payload) != "ok" || from != netip.MustParseAddrPort("127.0.0.1:53") {
		t.Fatalf("domain decode got (%q, %v, %v)", payload, from, ok)
	}
}

func TestSocks5WaitReadFromSkipsMalformedPackets(t *testing.T) {
	srv, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer srv.Close()

	cli, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer cli.Close()

	pc := newSocksPacketConn(cli, srv.LocalAddr().(*net.UDPAddr), nil)
	epc := pc.(packet.EnhancePacketConn)

	// Send one malformed FRAG packet followed by a valid IPv4 SOCKS5 UDP packet.
	badPkt := []byte{0, 0, 1, socks5.AtypIPv4, 1, 2, 3, 4, 0, 80, 'x'}
	validPkt := []byte{0, 0, 0, socks5.AtypIPv4, 198, 51, 100, 10, 0x23, 0x2a, 'o', 'k'}
	if _, err := srv.WriteTo(badPkt, cli.LocalAddr()); err != nil {
		t.Fatal(err)
	}
	if _, err := srv.WriteTo(validPkt, cli.LocalAddr()); err != nil {
		t.Fatal(err)
	}

	_ = cli.SetReadDeadline(time.Now().Add(2 * time.Second))
	data, put, addr, err := epc.WaitReadFrom()
	if err != nil {
		t.Fatalf("WaitReadFrom should skip malformed packet, got err: %v", err)
	}
	defer func() {
		if put != nil {
			put()
		}
	}()
	if string(data) != "ok" || addr.(*net.UDPAddr).AddrPort() != netip.MustParseAddrPort("198.51.100.10:9002") {
		t.Fatalf("got (%q, %v), want (\"ok\", 198.51.100.10:9002)", string(data), addr)
	}
}

var _ = M.Socksaddr{}
