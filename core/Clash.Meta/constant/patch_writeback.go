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
