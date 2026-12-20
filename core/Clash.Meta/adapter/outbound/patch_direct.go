package outbound

import (
	"net"
	"sync"

	"github.com/metacubex/mihomo/common/callback"
	C "github.com/metacubex/mihomo/constant"
)

var activeDirectSrcPorts = struct {
	sync.Mutex
	counts map[uint16]int
}{counts: make(map[uint16]int)}

func wrapDirectSrcPort(conn C.PacketConn, srcPort uint16) C.PacketConn {
	if srcPort == 0 {
		return conn
	}
	acquireDirectSrcPort(srcPort)
	return callback.NewCloseCallbackPacketConn(conn, func() {
		releaseDirectSrcPort(srcPort)
	})
}

func acquireDirectSrcPort(port uint16) {
	activeDirectSrcPorts.Lock()
	activeDirectSrcPorts.counts[port]++
	activeDirectSrcPorts.Unlock()
}

func releaseDirectSrcPort(port uint16) {
	activeDirectSrcPorts.Lock()
	if activeDirectSrcPorts.counts[port] <= 1 {
		delete(activeDirectSrcPorts.counts, port)
	} else {
		activeDirectSrcPorts.counts[port]--
	}
	activeDirectSrcPorts.Unlock()
}

func isDirectSrcPortActive(port uint16) bool {
	activeDirectSrcPorts.Lock()
	active := activeDirectSrcPorts.counts[port] > 0
	activeDirectSrcPorts.Unlock()
	return active
}

func directSrcPortCollides(pc net.PacketConn, srcPort uint16) bool {
	addr, ok := pc.LocalAddr().(*net.UDPAddr)
	if !ok || addr.Port <= 0 || addr.Port > 65535 {
		return false
	}
	port := uint16(addr.Port)
	return port == srcPort || isDirectSrcPortActive(port)
}

func avoidActiveDirectSrcPort(pc net.PacketConn, listen func() (net.PacketConn, error), srcPort uint16) (net.PacketConn, error) {
	for attempt := 0; attempt < 4; attempt++ {
		if !directSrcPortCollides(pc, srcPort) {
			return pc, nil
		}
		defer pc.Close()
		var err error
		pc, err = listen()
		if err != nil {
			return nil, err
		}
	}
	return pc, nil
}
