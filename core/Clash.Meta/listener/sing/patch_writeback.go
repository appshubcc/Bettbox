package sing

import (
	"errors"
	"net"
	"net/netip"

	C "github.com/metacubex/mihomo/constant"
)

func (c *packet) WriteBackAddrPort(b []byte, addr netip.AddrPort) (n int, err error) {
	c.mutex.Lock()
	defer c.mutex.Unlock()
	conn := *c.writer
	if conn == nil {
		err = errors.New("writeBack to closed connection")
		return
	}
	if writer, ok := conn.(C.WriteBackAddrPort); ok {
		return writer.WriteBackAddrPort(b, addr)
	}
	return conn.WriteTo(b, net.UDPAddrFromAddrPort(addr))
}
