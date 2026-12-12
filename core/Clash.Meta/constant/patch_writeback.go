package constant

import (
	"net"
	"net/netip"
)

type WriteBackAddrPort interface {
	WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error)
}

func (s *packetAdapter) WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error) {
	if writer, ok := s.UDPPacket.(WriteBackAddrPort); ok {
		return writer.WriteBackAddrPort(b, addr)
	}
	return s.UDPPacket.WriteBack(b, net.UDPAddrFromAddrPort(addr))
}
