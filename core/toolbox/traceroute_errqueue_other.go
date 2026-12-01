//go:build !linux

package toolbox

import "net"

func traceErrQueueReader(net.PacketConn, bool) func([]byte) (traceEvent, bool, error) {
	return nil
}
