package toolbox

import (
	"encoding/binary"
	"net"
	"net/netip"
	"syscall"
	"time"

	"golang.org/x/sys/unix"
)

func traceErrQueueReader(conn net.PacketConn, is6 bool) func([]byte) (traceEvent, bool, error) {
	sc, ok := conn.(syscall.Conn)
	if !ok {
		return nil
	}
	raw, err := sc.SyscallConn()
	if err != nil {
		return nil
	}
	var setErr error
	_ = raw.Control(func(fd uintptr) {
		if is6 {
			setErr = unix.SetsockoptInt(int(fd), unix.IPPROTO_IPV6, unix.IPV6_RECVERR, 1)
		} else {
			setErr = unix.SetsockoptInt(int(fd), unix.IPPROTO_IP, unix.IP_RECVERR, 1)
		}
	})
	if setErr != nil {
		return nil
	}
	oob := make([]byte, 512)
	return func(buf []byte) (traceEvent, bool, error) {
		var (
			n, oobn int
			from    unix.Sockaddr
			queued  bool
			recvErr error
		)
		err := raw.Read(func(fd uintptr) bool {
			for {
				n, oobn, _, from, recvErr = unix.Recvmsg(int(fd), buf, oob, unix.MSG_ERRQUEUE|unix.MSG_DONTWAIT)
				if recvErr == unix.EINTR {
					continue
				}
				if recvErr == nil {
					queued = true
					return true
				}
				n, oobn, _, from, recvErr = unix.Recvmsg(int(fd), buf, oob, unix.MSG_DONTWAIT)
				if recvErr == unix.EINTR {
					continue
				}
				queued = false
				return recvErr != unix.EAGAIN && recvErr != unix.EWOULDBLOCK
			}
		})
		if err != nil {
			return traceEvent{}, false, err
		}
		if recvErr != nil {
			return traceEvent{}, false, recvErr
		}
		at := time.Now()
		if !queued {
			event, ok := traceParse(buf[:n], is6)
			event.at = at
			switch addr := from.(type) {
			case *unix.SockaddrInet4:
				event.from = netip.AddrFrom4(addr.Addr)
			case *unix.SockaddrInet6:
				event.from = netip.AddrFrom16(addr.Addr).Unmap()
			}
			return event, ok && event.status == traceStatusReply, nil
		}
		return traceErrQueueEvent(buf[:n], oob[:oobn], is6, at)
	}
}

func traceErrQueueEvent(payload, oob []byte, is6 bool, at time.Time) (traceEvent, bool, error) {
	if len(payload) < 8 {
		return traceEvent{}, false, nil
	}
	messages, err := unix.ParseSocketControlMessage(oob)
	if err != nil {
		return traceEvent{}, false, nil
	}
	for _, m := range messages {
		v4 := m.Header.Level == unix.IPPROTO_IP && m.Header.Type == unix.IP_RECVERR
		v6 := m.Header.Level == unix.IPPROTO_IPV6 && m.Header.Type == unix.IPV6_RECVERR
		if !(v4 || v6) || len(m.Data) < 16 {
			continue
		}
		origin, kind := m.Data[4], m.Data[5]
		event := traceEvent{
			id:  int(binary.BigEndian.Uint16(payload[4:6])),
			seq: int(binary.BigEndian.Uint16(payload[6:8])),
			at:  at,
		}
		switch {
		case origin == unix.SO_EE_ORIGIN_ICMP && kind == 11, origin == unix.SO_EE_ORIGIN_ICMP6 && kind == 3:
			event.status = traceStatusHop
		case origin == unix.SO_EE_ORIGIN_ICMP && kind == 3, origin == unix.SO_EE_ORIGIN_ICMP6 && kind == 1:
			event.status = traceStatusUnreachable
		default:
			continue
		}
		offender := m.Data[16:]
		switch {
		case !is6 && len(offender) >= 8:
			event.from = netip.AddrFrom4([4]byte(offender[4:8]))
		case is6 && len(offender) >= 24:
			event.from = netip.AddrFrom16([16]byte(offender[8:24])).Unmap()
		}
		return event, true, nil
	}
	return traceEvent{}, false, nil
}
