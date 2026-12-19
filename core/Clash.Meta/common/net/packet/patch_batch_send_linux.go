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
	"time"
	"unsafe"

	"github.com/metacubex/mihomo/constant/features"

	"golang.org/x/sys/unix"
)

const (
	udpGSOMaxSegments  = 64
	udpGSOMaxPayload   = 65507 - 28 // safe IPv4/IPv6 UDP payload limit for GSO
	udpGSOMaxSegSizeV4 = 1472
	udpGSOMaxSegSizeV6 = 1452
	udpGSOMinSegSize   = 512
	udpSendBatchLowMem = 16
	udpSendBatchStd    = UDPBatchWriteSize
)

var (
	udpGSOProbeOnce     sync.Once
	udpGSOUnsupported   atomic.Bool
	sendmmsgUnsupported atomic.Bool
	udpSendBatchPool    sync.Pool
	udpGSOSendPool      sync.Pool
)

type udpSendBatchState struct {
	msgs []linuxMmsghdr
	iovs []unix.Iovec
	sa   unix.RawSockaddrAny
}

type udpGSOSendState struct {
	buf []byte
	oob []byte
	iov unix.Iovec
	msg unix.Msghdr
	sa  unix.RawSockaddrAny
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
	udpGSOSendPool.New = func() any {
		bufSize := udpGSOMaxPayload
		if features.WithLowMemory {
			bufSize = udpSendBatchLowMem * udpGSOMaxSegSizeV4
		}
		return &udpGSOSendState{
			buf: make([]byte, bufSize),
			oob: make([]byte, unix.CmsgSpace(2)),
		}
	}
}

// udpGSOSupported probes once per process whether the running kernel genuinely
// supports SOL_UDP / UDP_SEGMENT. Pre-4.18 Linux/Android kernels silently
// ignore unknown SOL_UDP cmsgs and transmit the concatenated payload as a
// single corrupt datagram, so we verify both getsockopt(SOL_UDP, UDP_SEGMENT)
// and a real 2-segment loopback send/receive roundtrip.
func udpGSOSupported() bool {
	if udpGSOUnsupported.Load() {
		return false
	}
	udpGSOProbeOnce.Do(func() {
		if !probeUDPGSO() {
			udpGSOUnsupported.Store(true)
		}
	})
	return !udpGSOUnsupported.Load()
}

func buildUDPGSOControl(oob []byte, segSize uint16) {
	for i := range oob {
		oob[i] = 0
	}
	hdr := (*unix.Cmsghdr)(unsafe.Pointer(&oob[0]))
	hdr.Level = unix.SOL_UDP
	hdr.Type = unix.UDP_SEGMENT
	hdr.SetLen(unix.CmsgLen(2))
	*(*uint16)(unsafe.Pointer(&oob[unix.CmsgLen(0)])) = segSize
}

func sendMsgNoBlock(rawConn interface {
	Write(func(uintptr) bool) error
}, msg *unix.Msghdr, keepAlive any) (unix.Errno, error) {
	var sendErrno unix.Errno
	err := rawConn.Write(func(fd uintptr) bool {
		for {
			_, _, errno := unix.Syscall(unix.SYS_SENDMSG, fd, uintptr(unsafe.Pointer(msg)), unix.MSG_DONTWAIT)
			runtime.KeepAlive(keepAlive)
			if errno == unix.EINTR {
				continue
			}
			if errno == unix.EAGAIN || errno == unix.EWOULDBLOCK {
				return false
			}
			sendErrno = errno
			return true
		}
	})
	return sendErrno, err
}

func probeUDPGSO() bool {
	network, bindAddr := "udp4", "127.0.0.1:0"
	srv, err := net.ListenPacket(network, bindAddr)
	if err != nil {
		network, bindAddr = "udp6", "[::1]:0"
		srv, err = net.ListenPacket(network, bindAddr)
		if err != nil {
			return false
		}
	}
	defer srv.Close()

	cliRaw, err := net.ListenPacket(network, bindAddr)
	if err != nil {
		return false
	}
	defer cliRaw.Close()

	cliUDP, ok := cliRaw.(*net.UDPConn)
	if !ok {
		return false
	}
	rawConn, err := cliUDP.SyscallConn()
	if err != nil {
		return false
	}

	// Step 1: check getsockopt(SOL_UDP, UDP_SEGMENT). Pre-4.18 kernels return ENOPROTOOPT.
	var sockoptErr error
	if err := rawConn.Control(func(fd uintptr) {
		_, sockoptErr = unix.GetsockoptInt(int(fd), unix.SOL_UDP, unix.UDP_SEGMENT)
	}); err != nil || sockoptErr != nil {
		return false
	}

	// Step 2: send a 2-segment GSO datagram (2 x 64B = 128B) over loopback and
	// confirm the kernel segments it into 2 separate 64B datagrams.
	const segLen = 64
	state := udpGSOSendPool.Get().(*udpGSOSendState)
	defer udpGSOSendPool.Put(state)
	for i := 0; i < segLen; i++ {
		state.buf[i] = 0xAA
		state.buf[segLen+i] = 0xBB
	}
	sockFam := uint32(4)
	if network == "udp6" {
		sockFam = 6
	}
	saLen := fillRawSockaddr(&state.sa, srv.LocalAddr().(*net.UDPAddr).AddrPort(), sockFam)
	buildUDPGSOControl(state.oob, segLen)
	state.iov.Base = &state.buf[0]
	state.iov.SetLen(segLen * 2)
	state.msg = unix.Msghdr{
		Name:    (*byte)(unsafe.Pointer(&state.sa)),
		Namelen: saLen,
		Iov:     &state.iov,
		Control: &state.oob[0],
	}
	state.msg.SetIovlen(1)
	state.msg.SetControllen(len(state.oob))

	sendErrno, err := sendMsgNoBlock(rawConn, &state.msg, state)
	if err != nil {
		return false
	}
	if sendErrno != 0 {
		// On Linux >= 4.18 where getsockopt succeeded, EIO on loopback means the
		// kernel understands UDP_SEGMENT but loopback lacks GSO offload; allow
		// GSO so physical interfaces can still use it (per-socket fallback handles EIO).
		return sendErrno == unix.EIO
	}

	_ = srv.SetReadDeadline(time.Now().Add(200 * time.Millisecond))
	var rbuf [256]byte
	n1, _, err1 := srv.ReadFrom(rbuf[:])
	if err1 != nil || n1 != segLen || rbuf[0] != 0xAA {
		return false
	}
	n2, _, err2 := srv.ReadFrom(rbuf[:])
	return err2 == nil && n2 == segLen && rbuf[0] == 0xBB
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

func (c *enhanceUDPConn) lowerGSOMaxSeg(failedSegSize int) {
	newCap := uint32(1) // disabled
	if failedSegSize > udpGSOMinSegSize {
		newCap = uint32(failedSegSize - 1)
	}
	for {
		cur := c.gsoMaxSeg.Load()
		if cur == 1 || (cur > 1 && cur <= newCap) {
			return
		}
		if c.gsoMaxSeg.CompareAndSwap(cur, newCap) {
			return
		}
	}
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
	var ip16 [16]byte
	var scopeID uint32
	if addr.Is4() {
		ip16 = addr.As16()
	} else {
		ip16 = addr.As16()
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

// gsoRunLength computes the longest prefix of payloads eligible for a single
// Linux UDP_SEGMENT (GSO) sendmsg call: payloads[0..k-2] must have identical
// length segSize, and 0 < len(payloads[k-1]) <= segSize.
func gsoRunLength(payloads [][]byte) (count int, segSize int, totalBytes int) {
	return gsoRunLengthWithLimit(payloads, udpGSOMaxSegSizeV4)
}

func gsoRunLengthWithLimit(payloads [][]byte, maxSegSize int) (count int, segSize int, totalBytes int) {
	if len(payloads) < 2 {
		return 0, 0, 0
	}
	segSize = len(payloads[0])
	if segSize <= 0 || segSize > maxSegSize {
		return 0, 0, 0
	}
	maxSegs := udpGSOMaxSegments
	maxPayload := udpGSOMaxPayload
	if features.WithLowMemory && maxSegs > udpSendBatchLowMem {
		maxSegs = udpSendBatchLowMem
		maxPayload = udpSendBatchLowMem * udpGSOMaxSegSizeV4
	}
	if len(payloads) < maxSegs {
		maxSegs = len(payloads)
	}
	totalBytes = segSize
	count = 1
	for i := 1; i < maxSegs; i++ {
		l := len(payloads[i])
		if l <= 0 || l > segSize || totalBytes+l > maxPayload {
			break
		}
		totalBytes += l
		count++
		if l < segSize {
			// Last segment in a GSO train may be shorter than segSize; must stop here.
			break
		}
	}
	if count < 2 {
		return 0, 0, 0
	}
	return count, segSize, totalBytes
}

func (c *enhanceUDPConn) writeGSO(rawConn interface {
	Write(func(uintptr) bool) error
}, payloads [][]byte, segSize, totalBytes int, dst netip.AddrPort) (usedFallback bool, err error) {
	state := udpGSOSendPool.Get().(*udpGSOSendState)
	defer udpGSOSendPool.Put(state)

	if totalBytes > len(state.buf) {
		return true, nil
	}
	off := 0
	for _, p := range payloads {
		off += copy(state.buf[off:], p)
	}

	saLen := fillRawSockaddr(&state.sa, dst, c.socketFamily())
	buildUDPGSOControl(state.oob, uint16(segSize))
	state.iov.Base = &state.buf[0]
	state.iov.SetLen(off)
	state.msg = unix.Msghdr{
		Name:    (*byte)(unsafe.Pointer(&state.sa)),
		Namelen: saLen,
		Iov:     &state.iov,
		Control: &state.oob[0],
	}
	state.msg.SetIovlen(1)
	state.msg.SetControllen(len(state.oob))

	errno, err := sendMsgNoBlock(rawConn, &state.msg, state)
	if err != nil {
		return false, err
	}
	switch errno {
	case 0:
		return false, nil
	case unix.ENOPROTOOPT, unix.EOPNOTSUPP:
		udpGSOUnsupported.Store(true)
		return true, nil
	case unix.EIO:
		c.gsoMaxSeg.Store(1)
		return true, nil
	case unix.EINVAL, unix.EMSGSIZE:
		c.lowerGSOMaxSeg(segSize)
		return true, nil
	default:
		return false, errno
	}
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
					sendmmsgUnsupported.Store(true)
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

	maxSegSize := udpGSOMaxSegSizeV4
	if dst.Addr().Unmap().Is6() {
		maxSegSize = udpGSOMaxSegSizeV6
	}

	sent := 0
	for sent < len(payloads) {
		rem := payloads[sent:]
		sockCap := c.gsoMaxSeg.Load()
		if sockCap != 1 && udpGSOSupported() {
			effMax := maxSegSize
			if sockCap > 1 && int(sockCap) < effMax {
				effMax = int(sockCap)
			}
			if gsoCount, segSize, totalBytes := gsoRunLengthWithLimit(rem, effMax); gsoCount >= 2 {
				fallback, err := c.writeGSO(rawConn, rem[:gsoCount], segSize, totalBytes, dst)
				if err != nil {
					return sent, err
				}
				if !fallback {
					sent += gsoCount
					continue
				}
				// GSO was rejected on this socket/interface; fall through to sendmmsg for rem.
			}
		}
		n, err := c.writeSendmmsg(rawConn, rem, dst)
		sent += n
		if err != nil {
			return sent, err
		}
		if n == 0 {
			break
		}
	}
	return sent, nil
}
