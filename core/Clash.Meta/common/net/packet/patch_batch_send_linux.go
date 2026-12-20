//go:build linux || android

package packet

import (
	"encoding/binary"
	"net"
	"net/netip"
	"runtime"
	"strconv"
	"sync"
	"sync/atomic"
	"unsafe"

	"github.com/metacubex/mihomo/constant/features"

	"golang.org/x/sys/unix"
)

const (
	udpSendBatchLowMem = 16
	udpSendBatchStd    = UDPBatchWriteSize
)

var (
	sendmmsgUnsupported atomic.Bool
	udpSendBatchPool    sync.Pool
)

type udpSendBatchState struct {
	msgs []linuxMmsghdr
	iovs []unix.Iovec
	sa   unix.RawSockaddrAny
}

func init() {
	udpSendBatchPool.New = func() any {
		size := udpSendBatchStd
		if features.WithLowMemory {
			size = udpSendBatchLowMem
		}
		s := &udpSendBatchState{
			msgs: make([]linuxMmsghdr, size),
			iovs: make([]unix.Iovec, size),
		}
		for i := 0; i < size; i++ {
			s.msgs[i].Hdr.Iov = &s.iovs[i]
			s.msgs[i].Hdr.SetIovlen(1)
		}
		return s
	}
}

func (c *enhanceUDPConn) socketFamily() uint32 {
	if fam := c.addrFamily.Load(); fam != 0 {
		return fam
	}
	fam := uint32(4)
	if local, ok := c.UDPConn.LocalAddr().(*net.UDPAddr); ok && local != nil {
		if local.IP != nil && local.IP.To4() == nil {
			fam = 6
		}
	}
	c.addrFamily.Store(fam)
	return fam
}

func fillRawSockaddr(sa *unix.RawSockaddrAny, dst netip.AddrPort, sockFamily uint32) uint32 {
	addr := dst.Addr().Unmap()
	port := dst.Port()
	if addr.Is4() && sockFamily == 4 {
		sa4 := (*unix.RawSockaddrInet4)(unsafe.Pointer(sa))
		*sa4 = unix.RawSockaddrInet4{
			Family: unix.AF_INET,
			Addr:   addr.As4(),
		}
		binary.BigEndian.PutUint16((*[2]byte)(unsafe.Pointer(&sa4.Port))[:], port)
		return unix.SizeofSockaddrInet4
	}
	sa6 := (*unix.RawSockaddrInet6)(unsafe.Pointer(sa))
	ip16 := addr.As16()
	var scopeID uint32
	if !addr.Is4() {
		if z := addr.Zone(); z != "" {
			if n, err := strconv.ParseUint(z, 10, 32); err == nil {
				scopeID = uint32(n)
			} else if ifi, err := net.InterfaceByName(z); err == nil {
				scopeID = uint32(ifi.Index)
			}
		}
	}
	*sa6 = unix.RawSockaddrInet6{
		Family:   unix.AF_INET6,
		Addr:     ip16,
		Scope_id: scopeID,
	}
	binary.BigEndian.PutUint16((*[2]byte)(unsafe.Pointer(&sa6.Port))[:], port)
	return unix.SizeofSockaddrInet6
}

func (c *enhanceUDPConn) writeSendmmsg(rawConn interface {
	Write(func(uintptr) bool) error
}, payloads [][]byte, dst netip.AddrPort) (int, error) {
	if sendmmsgUnsupported.Load() || len(payloads) == 1 {
		return c.writeSingleFallback(payloads, dst)
	}
	state := udpSendBatchPool.Get().(*udpSendBatchState)
	defer udpSendBatchPool.Put(state)

	sockFam := c.socketFamily()
	saLen := fillRawSockaddr(&state.sa, dst, sockFam)
	saPtr := (*byte)(unsafe.Pointer(&state.sa))

	sent := 0
	for sent < len(payloads) {
		chunk := len(payloads) - sent
		if chunk > len(state.msgs) {
			chunk = len(state.msgs)
		}
		for i := 0; i < chunk; i++ {
			p := payloads[sent+i]
			if len(p) > 0 {
				state.iovs[i].Base = &p[0]
			} else {
				state.iovs[i].Base = nil
			}
			state.iovs[i].SetLen(len(p))
			state.msgs[i].Hdr.Name = saPtr
			state.msgs[i].Hdr.Namelen = saLen
			state.msgs[i].Hdr.Control = nil
			state.msgs[i].Hdr.SetControllen(0)
			state.msgs[i].Hdr.Flags = 0
			state.msgs[i].Len = 0
		}

		var (
			nSent    int
			sendErr  error
			fallback bool
		)
		err := rawConn.Write(func(fd uintptr) (done bool) {
			for {
				r1, _, errno := unix.Syscall6(
					unix.SYS_SENDMMSG,
					fd,
					uintptr(unsafe.Pointer(&state.msgs[0])),
					uintptr(chunk),
					unix.MSG_DONTWAIT,
					0,
					0,
				)
				runtime.KeepAlive(state)
				runtime.KeepAlive(payloads)
				if errno == 0 {
					nSent = int(r1)
					return true
				}
				if errno == unix.EINTR {
					continue
				}
				if errno == unix.EAGAIN || errno == unix.EWOULDBLOCK {
					return false
				}
				if errno == unix.ENOSYS || errno == unix.EPERM {
					if errno == unix.ENOSYS {
						sendmmsgUnsupported.Store(true)
					}
					fallback = true
					return true
				}
				sendErr = errno
				return true
			}
		})
		if err != nil {
			return sent, err
		}
		if fallback {
			n, ferr := c.writeSingleFallback(payloads[sent:], dst)
			return sent + n, ferr
		}
		if sendErr != nil {
			return sent, sendErr
		}
		if nSent <= 0 {
			break
		}
		sent += nSent
	}
	return sent, nil
}

func (c *enhanceUDPConn) writeSingleFallback(payloads [][]byte, dst netip.AddrPort) (int, error) {
	for i, p := range payloads {
		if _, err := c.UDPConn.WriteToUDPAddrPort(p, dst); err != nil {
			return i, err
		}
	}
	return len(payloads), nil
}

func (c *enhanceUDPConn) WriteBatchTo(payloads [][]byte, dst netip.AddrPort) (int, error) {
	if len(payloads) == 0 {
		return 0, nil
	}
	if len(payloads) == 1 {
		if _, err := c.UDPConn.WriteToUDPAddrPort(payloads[0], dst); err != nil {
			return 0, err
		}
		return 1, nil
	}
	rawConn := c.getRawConn()
	if rawConn == nil {
		return c.writeSingleFallback(payloads, dst)
	}
	return c.writeSendmmsg(rawConn, payloads, dst)
}
