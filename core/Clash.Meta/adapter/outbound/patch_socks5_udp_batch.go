package outbound

import (
	"encoding/binary"
	"errors"
	"io"
	"net"
	"net/netip"

	"github.com/metacubex/mihomo/common/net/packet"
	"github.com/metacubex/mihomo/common/pool"
	"github.com/metacubex/mihomo/transport/socks5"
)

func encodeSocks5UDPHeader(dst []byte, ap netip.AddrPort) (int, error) {
	addr := ap.Addr().Unmap()
	port := ap.Port()
	if addr.Is4() {
		if len(dst) < 10 {
			return 0, errors.New("short socks5 header buffer")
		}
		ip4 := addr.As4()
		dst[0], dst[1], dst[2], dst[3] = 0, 0, 0, socks5.AtypIPv4
		copy(dst[4:8], ip4[:])
		binary.BigEndian.PutUint16(dst[8:10], port)
		return 10, nil
	}
	if addr.Is6() {
		if len(dst) < 22 {
			return 0, errors.New("short socks5 header buffer")
		}
		ip6 := addr.As16()
		dst[0], dst[1], dst[2], dst[3] = 0, 0, 0, socks5.AtypIPv6
		copy(dst[4:20], ip6[:])
		binary.BigEndian.PutUint16(dst[20:22], port)
		return 22, nil
	}
	return 0, errors.New("invalid socks5 udp destination")
}

// decodeSocks5UDPZeroCopy decodes a RFC1928 UDP datagram in-place without
// allocating or copying the payload bytes.
func decodeSocks5UDPZeroCopy(raw []byte) (payload []byte, from netip.AddrPort, ok bool) {
	if len(raw) < 10 || raw[2] != 0 {
		return nil, netip.AddrPort{}, false
	}
	switch raw[3] {
	case socks5.AtypIPv4:
		var ip4 [4]byte
		copy(ip4[:], raw[4:8])
		return raw[10:], netip.AddrPortFrom(netip.AddrFrom4(ip4), binary.BigEndian.Uint16(raw[8:10])), true
	case socks5.AtypIPv6:
		if len(raw) < 22 {
			return nil, netip.AddrPort{}, false
		}
		var ip6 [16]byte
		copy(ip6[:], raw[4:20])
		return raw[22:], netip.AddrPortFrom(netip.AddrFrom16(ip6).Unmap(), binary.BigEndian.Uint16(raw[20:22])), true
	case socks5.AtypDomainName:
		if len(raw) < 7 {
			return nil, netip.AddrPort{}, false
		}
		domLen := int(raw[4])
		hdrLen := 5 + domLen + 2
		if len(raw) < hdrLen {
			return nil, netip.AddrPort{}, false
		}
		port := binary.BigEndian.Uint16(raw[5+domLen : hdrLen])
		if ip, err := netip.ParseAddr(string(raw[5 : 5+domLen])); err == nil {
			return raw[hdrLen:], netip.AddrPortFrom(ip.Unmap(), port), true
		}
		return raw[hdrLen:], netip.AddrPort{}, true
	default:
		return nil, netip.AddrPort{}, false
	}
}

func newSocksPacketConn(pc net.PacketConn, bindAddr *net.UDPAddr, tcpConn net.Conn) net.PacketConn {
	epc := packet.NewEnhancePacketConn(pc)
	batchReader, _ := epc.(packet.BatchWaitReadFrom)
	batchWriter, _ := epc.(packet.BatchWriteTo)
	return &socksPacketConn{
		PacketConn:  pc,
		epc:         epc,
		batchReader: batchReader,
		batchWriter: batchWriter,
		rAddr:       bindAddr,
		rAddrPort:   udpAddrToAddrPort(bindAddr),
		tcpConn:     tcpConn,
	}
}

func (uc *socksPacketConn) WriteBatchTo(payloads [][]byte, dst netip.AddrPort) (int, error) {
	if len(payloads) == 0 {
		return 0, nil
	}
	if uc.batchWriter == nil || !uc.rAddrPort.IsValid() || len(payloads) == 1 {
		udpAddr := net.UDPAddrFromAddrPort(dst)
		for i, p := range payloads {
			if _, err := uc.WriteTo(p, udpAddr); err != nil {
				return i, err
			}
		}
		return len(payloads), nil
	}

	var hdr [22]byte
	hdrLen, err := encodeSocks5UDPHeader(hdr[:], dst)
	if err != nil {
		return 0, err
	}

	slab := udpBatchSlabPool.Get().(*udpBatchSlab)
	defer slab.put()

	sentTotal := 0
	maxPerSlab := len(slab.buf) / udpBatchSlotSize
	if maxPerSlab < 1 {
		maxPerSlab = 1
	}

	for sentTotal < len(payloads) {
		end := sentTotal + maxPerSlab
		if end > len(payloads) {
			end = len(payloads)
		}
		slab.slices = slab.slices[:0]
		off := 0
		for _, p := range payloads[sentTotal:end] {
			need := hdrLen + len(p)
			var dstSlice []byte
			if off+need <= len(slab.buf) {
				dstSlice = slab.buf[off : off+need]
				off += need
			} else {
				dstSlice = make([]byte, need)
			}
			copy(dstSlice[:hdrLen], hdr[:hdrLen])
			copy(dstSlice[hdrLen:], p)
			slab.slices = append(slab.slices, dstSlice)
		}

		n, werr := uc.batchWriter.WriteBatchTo(slab.slices, uc.rAddrPort)
		sentTotal += n
		if werr != nil {
			return sentTotal, werr
		}
		if n == 0 {
			return sentTotal, io.ErrShortWrite
		}
	}
	return sentTotal, nil
}

func (uc *socksPacketConn) WaitReadFrom() (data []byte, put func(), addr net.Addr, err error) {
	if uc.epc == nil {
		readBuf := pool.Get(pool.UDPBufferSize)
		n, a, rerr := uc.ReadFrom(readBuf)
		if rerr != nil {
			_ = pool.Put(readBuf)
			return nil, nil, nil, rerr
		}
		return readBuf[:n], func() { _ = pool.Put(readBuf) }, a, nil
	}
	for {
		raw, rawPut, _, rerr := uc.epc.WaitReadFrom()
		if rerr != nil {
			if rawPut != nil {
				rawPut()
			}
			return nil, nil, nil, rerr
		}
		payload, from, ok := decodeSocks5UDPZeroCopy(raw)
		if !ok {
			if rawPut != nil {
				rawPut()
			}
			continue
		}
		if from.IsValid() {
			addr = net.UDPAddrFromAddrPort(from)
		}
		return payload, rawPut, addr, nil
	}
}

func (uc *socksPacketConn) WaitReadBatchFrom(dst []packet.BatchPacket) (int, func(), error) {
	if len(dst) == 0 {
		return 0, nil, nil
	}
	if uc.batchReader == nil || len(dst) == 1 {
		data, put, addr, err := uc.WaitReadFrom()
		if err != nil {
			return 0, nil, err
		}
		dst[0] = packet.BatchPacket{Data: data, From: udpAddrToAddrPort(addr)}
		return 1, put, nil
	}

	var rawBatch [packet.UDPBatchReadSize]packet.BatchPacket
	limit := len(dst)
	if limit > len(rawBatch) {
		limit = len(rawBatch)
	}
	n, rawPut, err := uc.batchReader.WaitReadBatchFrom(rawBatch[:limit])
	if err != nil || n == 0 {
		if rawPut != nil {
			rawPut()
		}
		return 0, nil, err
	}

	valid := 0
	for i := 0; i < n; i++ {
		if payload, from, ok := decodeSocks5UDPZeroCopy(rawBatch[i].Data); ok {
			dst[valid] = packet.BatchPacket{Data: payload, From: from}
			valid++
		}
	}
	if valid == 0 {
		if rawPut != nil {
			rawPut()
		}
		return 0, nil, nil
	}
	return valid, rawPut, nil
}

var _ packet.EnhancePacketConn = (*socksPacketConn)(nil)
var _ packet.BatchWaitReadFrom = (*socksPacketConn)(nil)
var _ packet.BatchWriteTo = (*socksPacketConn)(nil)
