package outbound

import (
	"bufio"
	"encoding/binary"
	"errors"
	"net"
	"net/netip"
	"sync"

	N "github.com/metacubex/mihomo/common/net"
	"github.com/metacubex/mihomo/common/net/packet"
	"github.com/metacubex/mihomo/common/pool"
	"github.com/metacubex/mihomo/constant/features"

	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
	"github.com/metacubex/sing/common/uot"
)

const (
	uotBatchSlabSize        = 32 * 1024
	uotReadBufSizeStandard  = 16 * 1024
	uotReadBufSizeLowMemory = 8 * 1024
)

func uotReadBufSize() int {
	if features.WithLowMemory {
		return uotReadBufSizeLowMemory
	}
	return uotReadBufSizeStandard
}

// bufferedReadConn buffers Read calls on a synchronous stream (such as AnyTLS
// session.Stream backed by io.Pipe) so uot.Conn's small per-packet header
// reads (1B+4B+2B+2B) do not trigger synchronous goroutine handshakes per field.
type bufferedReadConn struct {
	net.Conn
	br *bufio.Reader
}

func (c *bufferedReadConn) Read(p []byte) (int, error) {
	return c.br.Read(p)
}

func (c *bufferedReadConn) Upstream() any {
	return c.Conn
}

var (
	_ N.EnhancePacketConn = (*uotBatchPacketConn)(nil)
	_ packet.BatchWriteTo = (*uotBatchPacketConn)(nil)
)

// uotBatchPacketConn wraps a UoT v2 LazyConn (IsConnect == false) to coalesce
// burst UDP datagrams into contiguous stream writes while serializing WriteTo
// and WriteBatchTo under one mutex (replacing ThreadSafePacketConn).
type uotBatchPacketConn struct {
	N.EnhancePacketConn
	uotConn     *uot.Conn
	rawConn     net.Conn
	isConnect   bool
	writeMu     sync.Mutex
	initialized bool
}

func newUOTBatchPacketConn(rawConn net.Conn, req uot.Request) *uotBatchPacketConn {
	readConn := &bufferedReadConn{
		Conn: rawConn,
		br:   bufio.NewReaderSize(rawConn, uotReadBufSize()),
	}
	uc := uot.NewLazyConn(readConn, req)
	return &uotBatchPacketConn{
		EnhancePacketConn: N.NewEnhancePacketConn(uc),
		uotConn:           uc,
		rawConn:           rawConn,
		isConnect:         req.IsConnect,
	}
}

func (c *uotBatchPacketConn) Upstream() any {
	return c.EnhancePacketConn
}

func (c *uotBatchPacketConn) ReaderReplaceable() bool {
	return true
}

func (c *uotBatchPacketConn) WriteTo(b []byte, addr net.Addr) (int, error) {
	c.writeMu.Lock()
	defer c.writeMu.Unlock()
	n, err := c.uotConn.WriteTo(b, addr)
	if err == nil {
		c.initialized = true
	}
	return n, err
}

func (c *uotBatchPacketConn) WriteBatchTo(payloads [][]byte, dst netip.AddrPort) (int, error) {
	if len(payloads) == 0 {
		return 0, nil
	}
	if !dst.IsValid() {
		return 0, errors.New("invalid UDP destination")
	}
	if c.isConnect {
		uaddr := net.UDPAddrFromAddrPort(dst)
		for i, p := range payloads {
			if _, err := c.WriteTo(p, uaddr); err != nil {
				return i, err
			}
		}
		return len(payloads), nil
	}

	c.writeMu.Lock()
	defer c.writeMu.Unlock()

	sent := 0
	if !c.initialized {
		if _, err := c.uotConn.WriteTo(payloads[0], net.UDPAddrFromAddrPort(dst)); err != nil {
			return 0, err
		}
		c.initialized = true
		sent = 1
		if len(payloads) == 1 {
			return 1, nil
		}
	}

	// Encode UoT v2 destination header once per batch on the stack (IPv4=7B, IPv6=19B).
	var addrStorage [32]byte
	addrBuf := buf.With(addrStorage[:])
	if err := uot.AddrParser.WriteAddrPort(addrBuf, M.SocksaddrFromNetIP(netip.AddrPortFrom(dst.Addr().Unmap(), dst.Port()))); err != nil {
		return sent, err
	}
	addrHdr := addrBuf.Bytes()
	perPktHdr := len(addrHdr) + 2

	slab := pool.Get(uotBatchSlabSize)
	defer pool.Put(slab)

	off := 0
	pending := 0

	flush := func() error {
		if off == 0 {
			return nil
		}
		_, err := c.rawConn.Write(slab[:off])
		if err != nil {
			return err
		}
		sent += pending
		off = 0
		pending = 0
		return nil
	}

	for _, payload := range payloads[sent:] {
		if len(payload) > 0xFFFF {
			if err := flush(); err != nil {
				return sent, err
			}
			return sent, errors.New("UDP payload exceeds UoT max length")
		}
		need := perPktHdr + len(payload)
		if need > len(slab) {
			if err := flush(); err != nil {
				return sent, err
			}
			large := pool.Get(need)
			pos := copy(large, addrHdr)
			binary.BigEndian.PutUint16(large[pos:pos+2], uint16(len(payload)))
			pos += 2
			copy(large[pos:], payload)
			_, err := c.rawConn.Write(large[:need])
			pool.Put(large)
			if err != nil {
				return sent, err
			}
			sent++
			continue
		}
		if off+need > len(slab) {
			if err := flush(); err != nil {
				return sent, err
			}
		}
		off += copy(slab[off:], addrHdr)
		binary.BigEndian.PutUint16(slab[off:off+2], uint16(len(payload)))
		off += 2
		off += copy(slab[off:], payload)
		pending++
	}

	if err := flush(); err != nil {
		return sent, err
	}
	return sent, nil
}
