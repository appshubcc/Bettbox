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
