package nat

import (
	"net/netip"

	C "github.com/metacubex/mihomo/constant"
)

func (w *writeBackProxy) WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error) {
	return C.WriteBackAddrPortVia(w.wb.Load(), (C.WriteBack).WriteBack, b, addr)
}
