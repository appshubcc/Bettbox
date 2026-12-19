package constant

import (
	"net"
	"net/netip"
)

type WriteBackAddrPort interface {
	WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error)
}

type WriteBatchBackAddrPort interface {
	WriteBatchBackAddrPort(payloads [][]byte, addr netip.AddrPort) (n int, err error)
}

// WriteBackProvider allows transient pooled UDPPacket implementations to expose
// a stable WriteBack target for nat.WriteBackProxy so pooled packets never escape.
type WriteBackProvider interface {
	WriteBackTarget() WriteBack
}

// PacketKeyProvider allows UDPPacket implementations to supply a pre-cached
// SNAT key without per-packet address formatting allocations.
type PacketKeyProvider interface {
	PacketKey() string
}

// PoolDetachable allows a pooled UDPPacket to detach from pool recycling on
// slow paths (e.g. first packet of a NAT session held by async dial/sniffer).
type PoolDetachable interface {
	DetachPool()
}

func (s *packetAdapter) WriteBackTarget() WriteBack {
	if p, ok := s.UDPPacket.(WriteBackProvider); ok {
		if target := p.WriteBackTarget(); target != nil {
			return target
		}
	}
	return s.UDPPacket
}

func (s *packetAdapter) DetachPool() {
	if d, ok := s.UDPPacket.(PoolDetachable); ok {
		d.DetachPool()
	}
}

func (s *packetAdapter) WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error) {
	if writer, ok := s.UDPPacket.(WriteBackAddrPort); ok {
		return writer.WriteBackAddrPort(b, addr)
	}
	return s.UDPPacket.WriteBack(b, net.UDPAddrFromAddrPort(addr))
}

func (s *packetAdapter) WriteBatchBackAddrPort(payloads [][]byte, addr netip.AddrPort) (n int, err error) {
	if writer, ok := s.UDPPacket.(WriteBatchBackAddrPort); ok {
		return writer.WriteBatchBackAddrPort(payloads, addr)
	}
	if writer, ok := s.UDPPacket.(WriteBackAddrPort); ok {
		for i, payload := range payloads {
			if _, err := writer.WriteBackAddrPort(payload, addr); err != nil {
				return i, err
			}
		}
		return len(payloads), nil
	}
	udpAddr := net.UDPAddrFromAddrPort(addr)
	for i, payload := range payloads {
		if _, err := s.UDPPacket.WriteBack(payload, udpAddr); err != nil {
			return i, err
		}
	}
	return len(payloads), nil
}
