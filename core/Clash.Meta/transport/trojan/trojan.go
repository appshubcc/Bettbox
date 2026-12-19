package trojan

import (
	"crypto/sha256"
	"encoding/binary"
	"encoding/hex"
	"errors"
	"io"
	"net"
	"net/netip"
	"sync"

	N "github.com/metacubex/mihomo/common/net"
	"github.com/metacubex/mihomo/common/net/packet"
	"github.com/metacubex/mihomo/common/pool"
	"github.com/metacubex/mihomo/transport/socks5"
)

const (
	// max packet length
	maxLength = 8192

	trojanBatchSlabSize = 32 * 1024
)

var (
	DefaultALPN          = []string{"h2", "http/1.1"}
	DefaultWebsocketALPN = []string{"http/1.1"}

	crlf = []byte{'\r', '\n'}
)

type Command = byte

const (
	CommandTCP byte = 1
	CommandUDP byte = 3
	CommandMux byte = 0x7f

	KeyLength = 56
)

func WriteHeader(w io.Writer, hexPassword [KeyLength]byte, command Command, socks5Addr []byte) error {
	buf := pool.GetBuffer()
	defer pool.PutBuffer(buf)

	buf.Write(hexPassword[:])
	buf.Write(crlf)

	buf.WriteByte(command)
	buf.Write(socks5Addr)
	buf.Write(crlf)

	_, err := w.Write(buf.Bytes())
	return err
}

func writePacket(w io.Writer, socks5Addr, payload []byte) (int, error) {
	buf := pool.GetBuffer()
	defer pool.PutBuffer(buf)

	buf.Write(socks5Addr)
	var lenCRLF [4]byte
	binary.BigEndian.PutUint16(lenCRLF[:2], uint16(len(payload)))
	lenCRLF[2] = '\r'
	lenCRLF[3] = '\n'
	buf.Write(lenCRLF[:])
	buf.Write(payload)

	if _, err := w.Write(buf.Bytes()); err != nil {
		return 0, err
	}
	return len(payload), nil
}

func WritePacket(w io.Writer, socks5Addr, payload []byte) (int, error) {
	if len(payload) <= maxLength {
		return writePacket(w, socks5Addr, payload)
	}

	offset := 0
	total := len(payload)
	for {
		cursor := offset + maxLength
		if cursor > total {
			cursor = total
		}

		n, err := writePacket(w, socks5Addr, payload[offset:cursor])
		if err != nil {
			return offset + n, err
		}

		offset = cursor
		if offset == total {
			break
		}
	}

	return total, nil
}

func ReadPacket(r io.Reader, payload []byte) (net.Addr, int, int, error) {
	addr, err := socks5.ReadAddr(r, payload)
	if err != nil {
		return nil, 0, 0, errors.New("read addr error")
	}
	uAddr := addr.UDPAddr()
	if uAddr == nil {
		return nil, 0, 0, errors.New("parse addr error")
	}

	if _, err = io.ReadFull(r, payload[:2]); err != nil {
		return nil, 0, 0, errors.New("read length error")
	}

	total := int(binary.BigEndian.Uint16(payload[:2]))
	if total > maxLength {
		return nil, 0, 0, errors.New("packet invalid")
	}

	// read crlf
	if _, err = io.ReadFull(r, payload[:2]); err != nil {
		return nil, 0, 0, errors.New("read crlf error")
	}

	length := len(payload)
	if total < length {
		length = total
	}

	if _, err = io.ReadFull(r, payload[:length]); err != nil {
		return nil, 0, 0, errors.New("read packet error")
	}

	return uAddr, length, total - length, nil
}

var (
	_ N.EnhancePacketConn = (*PacketConn)(nil)
	_ packet.BatchWriteTo = (*PacketConn)(nil)
)

type PacketConn struct {
	net.Conn
	remain int
	rAddr  net.Addr
	mux    sync.Mutex
	wMux   sync.Mutex
}

func (pc *PacketConn) WriteTo(b []byte, addr net.Addr) (int, error) {
	pc.wMux.Lock()
	defer pc.wMux.Unlock()
	return WritePacket(pc.Conn, socks5.ParseAddrToSocksAddr(addr), b)
}

func encodeTrojanAddrPort(dst netip.AddrPort, buf *[19]byte) []byte {
	ip := dst.Addr().Unmap()
	if ip.Is4() {
		a4 := ip.As4()
		buf[0] = socks5.AtypIPv4
		copy(buf[1:5], a4[:])
		binary.BigEndian.PutUint16(buf[5:7], dst.Port())
		return buf[:7]
	}
	a16 := ip.As16()
	buf[0] = socks5.AtypIPv6
	copy(buf[1:17], a16[:])
	binary.BigEndian.PutUint16(buf[17:19], dst.Port())
	return buf[:19]
}

// WriteBatchTo coalesces a burst of UDP datagrams destined to dst into
// contiguous Trojan UDP frames and writes them in <=32 KiB chunks.
func (pc *PacketConn) WriteBatchTo(payloads [][]byte, dst netip.AddrPort) (int, error) {
	if len(payloads) == 0 {
		return 0, nil
	}
	if !dst.IsValid() {
		return 0, errors.New("invalid UDP destination")
	}

	var addrBuf [19]byte
	addrHdr := encodeTrojanAddrPort(dst, &addrBuf)
	perFrameHdr := len(addrHdr) + 4 // u16be len + "\r\n"

	slab := pool.Get(trojanBatchSlabSize)
	defer pool.Put(slab)

	pc.wMux.Lock()
	defer pc.wMux.Unlock()

	sent := 0
	off := 0
	pending := 0

	flush := func() error {
		if off == 0 {
			return nil
		}
		if _, err := pc.Conn.Write(slab[:off]); err != nil {
			return err
		}
		sent += pending
		off = 0
		pending = 0
		return nil
	}

	for _, payload := range payloads {
		if len(payload) <= maxLength {
			need := perFrameHdr + len(payload)
			if off+need > len(slab) {
				if err := flush(); err != nil {
					return sent, err
				}
			}
			off += copy(slab[off:], addrHdr)
			binary.BigEndian.PutUint16(slab[off:off+2], uint16(len(payload)))
			slab[off+2] = '\r'
			slab[off+3] = '\n'
			off += 4
			off += copy(slab[off:], payload)
			pending++
			continue
		}
		// Large payloads > maxLength split identically to WritePacket.
		if err := flush(); err != nil {
			return sent, err
		}
		if _, err := WritePacket(pc.Conn, addrHdr, payload); err != nil {
			return sent, err
		}
		sent++
	}

	if err := flush(); err != nil {
		return sent, err
	}
	return sent, nil
}

func (pc *PacketConn) ReadFrom(b []byte) (int, net.Addr, error) {
	pc.mux.Lock()
	defer pc.mux.Unlock()
	if pc.remain != 0 {
		length := len(b)
		if pc.remain < length {
			length = pc.remain
		}

		n, err := pc.Conn.Read(b[:length])
		if err != nil {
			return 0, nil, err
		}

		pc.remain -= n
		addr := pc.rAddr
		if pc.remain == 0 {
			pc.rAddr = nil
		}

		return n, addr, nil
	}

	addr, n, remain, err := ReadPacket(pc.Conn, b)
	if err != nil {
		return 0, nil, err
	}

	if remain != 0 {
		pc.remain = remain
		pc.rAddr = addr
	}

	return n, addr, nil
}

func (pc *PacketConn) WaitReadFrom() (data []byte, put func(), addr net.Addr, err error) {
	pc.mux.Lock()
	defer pc.mux.Unlock()

	destination, err := socks5.ReadAddr0(pc.Conn)
	if err != nil {
		return nil, nil, nil, err
	}
	udpAddr := destination.UDPAddr()
	if udpAddr == nil {
		return nil, nil, nil, errors.New("parse addr error")
	}
	addr = udpAddr

	data = pool.Get(pool.UDPBufferSize)
	put = func() {
		_ = pool.Put(data)
	}

	_, err = io.ReadFull(pc.Conn, data[:2+2]) // u16be length + CR LF
	if err != nil {
		if put != nil {
			put()
		}
		return nil, nil, nil, err
	}
	length := binary.BigEndian.Uint16(data)
	if length > maxLength {
		if put != nil {
			put()
		}
		return nil, nil, nil, errors.New("packet invalid")
	}

	if length > 0 {
		data = data[:length]
		_, err = io.ReadFull(pc.Conn, data)
		if err != nil {
			if put != nil {
				put()
			}
			return nil, nil, nil, err
		}
	} else {
		if put != nil {
			put()
		}
		return nil, nil, addr, nil
	}

	return
}

func NewPacketConn(conn net.Conn) *PacketConn {
	return &PacketConn{Conn: conn}
}

func Key(password string) (key [56]byte) {
	hash := sha256.Sum224([]byte(password))
	hex.Encode(key[:], hash[:])
	return
}
