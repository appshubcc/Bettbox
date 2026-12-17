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

	"github.com/metacubex/mihomo/common/pool"
	"github.com/metacubex/mihomo/constant/features"

	"golang.org/x/sys/unix"
)

const udpBatchReadSizeLowMemory = 8

type linuxMmsghdr struct {
	Hdr unix.Msghdr
	Len uint32
}

type udpBatchState struct {
	msgs  []linuxMmsghdr
	iovs  []unix.Iovec
	addrs []unix.RawSockaddrAny
	buf   []byte
	slot  int
	put   func()
}

var (
	recvmmsgUnsupported atomic.Bool
	udpBatchStatePool   sync.Pool
)

func init() {
	udpBatchStatePool.New = newUDPBatchState
}

func newUDPBatchState() any {
	size := UDPBatchReadSize
	if features.WithLowMemory {
		size = udpBatchReadSizeLowMemory
	}
	slot := pool.UDPBufferSize
	s := &udpBatchState{
		msgs:  make([]linuxMmsghdr, size),
		iovs:  make([]unix.Iovec, size),
		addrs: make([]unix.RawSockaddrAny, size),
		buf:   make([]byte, size*slot),
		slot:  slot,
	}
	for i := 0; i < size; i++ {
		s.iovs[i].Base = &s.buf[i*slot]
		s.iovs[i].SetLen(slot)
		s.msgs[i].Hdr.Name = (*byte)(unsafe.Pointer(&s.addrs[i]))
		s.msgs[i].Hdr.Namelen = unix.SizeofSockaddrAny
		s.msgs[i].Hdr.Iov = &s.iovs[i]
		s.msgs[i].Hdr.SetIovlen(1)
	}
	s.put = func() {
		udpBatchStatePool.Put(s)
	}
	return s
}

func parseRawSockaddr(sa *unix.RawSockaddrAny, namelen uint32) netip.AddrPort {
	if namelen < 2 {
		return netip.AddrPort{}
	}
	switch sa.Addr.Family {
	case unix.AF_INET:
		if namelen < unix.SizeofSockaddrInet4 {
			return netip.AddrPort{}
		}
		sa4 := (*unix.RawSockaddrInet4)(unsafe.Pointer(sa))
		port := binary.BigEndian.Uint16((*[2]byte)(unsafe.Pointer(&sa4.Port))[:])
		return netip.AddrPortFrom(netip.AddrFrom4(sa4.Addr), port)
	case unix.AF_INET6:
		if namelen < unix.SizeofSockaddrInet6 {
			return netip.AddrPort{}
		}
		sa6 := (*unix.RawSockaddrInet6)(unsafe.Pointer(sa))
		port := binary.BigEndian.Uint16((*[2]byte)(unsafe.Pointer(&sa6.Port))[:])
		addr := netip.AddrFrom16(sa6.Addr).Unmap()
		if sa6.Scope_id != 0 && !addr.Is4() {
			addr = addr.WithZone(strconv.FormatUint(uint64(sa6.Scope_id), 10))
		}
		return netip.AddrPortFrom(addr, port)
	default:
		return netip.AddrPort{}
	}
}

func (c *enhanceUDPConn) waitReadSingleBatch(dst []BatchPacket) (int, func(), error) {
	data, put, addr, err := c.WaitReadFrom()
	if err != nil {
		if put != nil {
			put()
		}
		return 0, nil, err
	}
	var from netip.AddrPort
	if udpAddr, ok := addr.(*net.UDPAddr); ok && udpAddr != nil {
		from = udpAddr.AddrPort()
	}
	dst[0] = BatchPacket{Data: data, From: from}
	return 1, put, nil
}

func (c *enhanceUDPConn) WaitReadBatchFrom(dst []BatchPacket) (n int, put func(), err error) {
	if len(dst) == 0 {
		return 0, nil, nil
	}
	if recvmmsgUnsupported.Load() || len(dst) == 1 {
		return c.waitReadSingleBatch(dst)
	}
	if c.rawConn == nil {
		c.rawConn, _ = c.UDPConn.SyscallConn()
	}
	if c.rawConn == nil {
		return c.waitReadSingleBatch(dst)
	}

	var (
		state    *udpBatchState
		readN    int
		readErr  error
		fallback bool
	)
	err = c.rawConn.Read(func(fd uintptr) (done bool) {
		state = udpBatchStatePool.Get().(*udpBatchState)
		limit := len(state.msgs)
		if len(dst) < limit {
			limit = len(dst)
		}
		for i := 0; i < limit; i++ {
			state.msgs[i].Hdr.Namelen = unix.SizeofSockaddrAny
			state.msgs[i].Hdr.Flags = 0
			state.msgs[i].Len = 0
		}
		for {
			r1, _, errno := unix.Syscall6(
				unix.SYS_RECVMMSG,
				fd,
				uintptr(unsafe.Pointer(&state.msgs[0])),
				uintptr(limit),
				unix.MSG_DONTWAIT,
				0,
				0,
			)
			runtime.KeepAlive(state)
			if errno == 0 {
				readN = int(r1)
				return true
			}
			if errno == unix.EINTR {
				continue
			}
			udpBatchStatePool.Put(state)
			state = nil
			if errno == unix.EAGAIN || errno == unix.EWOULDBLOCK {
				return false
			}
			if errno == unix.ENOSYS || errno == unix.EPERM {
				recvmmsgUnsupported.Store(true)
				fallback = true
				return true
			}
			readErr = errno
			return true
		}
	})
	if err != nil {
		if state != nil {
			state.put()
		}
		return 0, nil, err
	}
	if fallback {
		return c.waitReadSingleBatch(dst)
	}
	if readErr != nil {
		return 0, nil, readErr
	}
	if readN <= 0 {
		if state != nil {
			state.put()
		}
		return 0, nil, nil
	}
	for i := 0; i < readN; i++ {
		msgLen := int(state.msgs[i].Len)
		if msgLen > state.slot {
			msgLen = state.slot
		}
		dst[i] = BatchPacket{
			Data: state.buf[i*state.slot : i*state.slot+msgLen],
			From: parseRawSockaddr(&state.addrs[i], state.msgs[i].Hdr.Namelen),
		}
	}
	return readN, state.put, nil
}
