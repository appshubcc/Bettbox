package nat

import (
	"net"
	"net/netip"

	C "github.com/metacubex/mihomo/constant"
)

func (w *writeBackProxy) WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error) {
	wb := w.wb.Load()
	if writer, ok := wb.(C.WriteBackAddrPort); ok {
		return writer.WriteBackAddrPort(b, addr)
	}
	return wb.WriteBack(b, net.UDPAddrFromAddrPort(addr))
}

func (w *writeBackProxy) WriteBatchBackAddrPort(payloads [][]byte, addr netip.AddrPort) (n int, err error) {
	wb := w.wb.Load()
	if writer, ok := wb.(C.WriteBatchBackAddrPort); ok {
		return writer.WriteBatchBackAddrPort(payloads, addr)
	}
	if writer, ok := wb.(C.WriteBackAddrPort); ok {
		for i, payload := range payloads {
			if _, err := writer.WriteBackAddrPort(payload, addr); err != nil {
				return i, err
			}
		}
		return len(payloads), nil
	}
	udpAddr := net.UDPAddrFromAddrPort(addr)
	for i, payload := range payloads {
		if _, err := wb.WriteBack(payload, udpAddr); err != nil {
			return i, err
		}
	}
	return len(payloads), nil
}
