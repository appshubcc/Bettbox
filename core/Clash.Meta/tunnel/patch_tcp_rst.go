package tunnel

import (
	"net"

	"github.com/metacubex/sing/common"
)

type tcpLingerSetter interface {
	SetLinger(sec int) error
}

// abortTCPConn sets SO_LINGER=0 on the underlying TCP connection (for example
// *mipstack.TCPConn or *net.TCPConn) before Close so the local client receives
// an immediate TCP RST instead of a graceful FIN when outbound dialing fails.
func abortTCPConn(conn net.Conn) {
	var cur any = conn
	for depth := 0; depth < 8 && cur != nil; depth++ {
		if ls, ok := cur.(tcpLingerSetter); ok {
			_ = ls.SetLinger(0)
			return
		}
		u, ok := cur.(common.WithUpstream)
		if !ok {
			return
		}
		next := u.Upstream()
		if next == cur {
			return
		}
		cur = next
	}
}
