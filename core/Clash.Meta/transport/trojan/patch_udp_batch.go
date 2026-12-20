package trojan

import (
	"encoding/binary"
	"errors"
	"net/netip"

	"github.com/metacubex/mihomo/common/net/packet"
	"github.com/metacubex/mihomo/common/pool"
	"github.com/metacubex/mihomo/transport/socks5"
)

const trojanBatchSlabSize = 32 * 1024

var _ packet.BatchWriteTo = (*PacketConn)(nil)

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
