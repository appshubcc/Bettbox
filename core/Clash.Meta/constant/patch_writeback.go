package constant

import (
	"net"
	"net/netip"
)

type WriteBackAddrPort interface {
	WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error)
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

func WriteBackAddrPortVia[T any](target T, fallback func(T, []byte, net.Addr) (int, error), b []byte, addr netip.AddrPort) (int, error) {
	if writer, ok := any(target).(WriteBackAddrPort); ok {
		return writer.WriteBackAddrPort(b, addr)
	}
	return fallback(target, b, net.UDPAddrFromAddrPort(addr))
}

func (s *packetAdapter) WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error) {
	return WriteBackAddrPortVia(s.UDPPacket, (UDPPacket).WriteBack, b, addr)
}
