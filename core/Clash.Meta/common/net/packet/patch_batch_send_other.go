//go:build !linux && !android

package packet

import "net/netip"

func (c *enhanceUDPConn) WriteBatchTo(payloads [][]byte, dst netip.AddrPort) (int, error) {
	for i, p := range payloads {
		if _, err := c.UDPConn.WriteToUDPAddrPort(p, dst); err != nil {
			return i, err
		}
	}
	return len(payloads), nil
}
