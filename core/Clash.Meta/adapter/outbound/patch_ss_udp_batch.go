package outbound

import (
	"io"
	"net"
	"net/netip"
	"sync"
	"time"
	"unsafe"

	"github.com/metacubex/mihomo/common/net/packet"
	"github.com/metacubex/mihomo/common/pool"
	"github.com/metacubex/mihomo/constant/features"

	shadowsocks "github.com/metacubex/sing-shadowsocks2"
	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
	N "github.com/metacubex/sing/common/network"
)

const (
	udpBatchMaxPacketsStd    = packet.UDPBatchWriteSize
	udpBatchMaxPacketsLowMem = 16
	udpBatchSlotSize         = 2048
)

type udpBatchSlab struct {
	buf    []byte
	slices [][]byte
	put    func()
}

var udpBatchSlabPool sync.Pool

func init() {
	udpBatchSlabPool.New = func() any {
		maxPkts := udpBatchMaxPacketsStd
		if features.WithLowMemory {
			maxPkts = udpBatchMaxPacketsLowMem
		}
		s := &udpBatchSlab{
			buf:    make([]byte, maxPkts*udpBatchSlotSize),
			slices: make([][]byte, 0, maxPkts),
		}
		s.put = func() {
			s.slices = s.slices[:0]
			udpBatchSlabPool.Put(s)
		}
		return s
	}
}

func udpAddrToAddrPort(addr net.Addr) netip.AddrPort {
	if ua, ok := addr.(*net.UDPAddr); ok && ua != nil {
		return netip.AddrPortFrom(ua.AddrPort().Addr().Unmap(), ua.AddrPort().Port())
	}
	return netip.AddrPort{}
}

// ssBatchCaptureConn bridges sing-shadowsocks Method.DialPacketConn's net.Conn
// interface to either direct single-packet I/O or zero-syscall batch capture.
// Read and Write sides are strictly separate (read goroutine vs write goroutine).
type ssBatchCaptureConn struct {
	rawPC      net.PacketConn
	serverAddr net.Addr

	// Write-side state (guarded by ssBatchPacketConn.writeMu)
	captureWrite bool
	outSlab      *udpBatchSlab
	outOff       int
	inPlaceSlot  []byte

	// Read-side state (owned exclusively by reader goroutine)
	captureRead bool
	inData      []byte
}

func (c *ssBatchCaptureConn) Read(b []byte) (int, error) {
	if c.captureRead {
		if len(c.inData) == 0 {
			return 0, io.EOF
		}
		n := copy(b, c.inData)
		c.inData = nil
		return n, nil
	}
	n, _, err := c.rawPC.ReadFrom(b)
	return n, err
}

func sliceWithin(sub, parent []byte) bool {
	if len(sub) == 0 || len(parent) == 0 {
		return false
	}
	subStart := uintptr(unsafe.Pointer(&sub[0]))
	parentStart := uintptr(unsafe.Pointer(&parent[0]))
	if subStart < parentStart {
		return false
	}
	offset := subStart - parentStart
	return offset <= uintptr(len(parent)) && uintptr(len(sub)) <= uintptr(len(parent))-offset
}

func (c *ssBatchCaptureConn) Write(b []byte) (int, error) {
	if c.captureWrite {
		n := len(b)
		if sliceWithin(b, c.inPlaceSlot) {
			c.outOff += len(c.inPlaceSlot)
			c.inPlaceSlot = nil
			c.outSlab.slices = append(c.outSlab.slices, b)
			return n, nil
		}
		c.inPlaceSlot = nil
		if c.outOff+n <= len(c.outSlab.buf) {
			dst := c.outSlab.buf[c.outOff : c.outOff+n]
			copy(dst, b)
			c.outOff += n
			c.outSlab.slices = append(c.outSlab.slices, dst)
		} else {
			cp := make([]byte, n)
			copy(cp, b)
			c.outSlab.slices = append(c.outSlab.slices, cp)
		}
		return n, nil
	}
	return c.rawPC.WriteTo(b, c.serverAddr)
}

func (c *ssBatchCaptureConn) Close() error                       { return c.rawPC.Close() }
func (c *ssBatchCaptureConn) LocalAddr() net.Addr                { return c.rawPC.LocalAddr() }
func (c *ssBatchCaptureConn) RemoteAddr() net.Addr               { return c.serverAddr }
func (c *ssBatchCaptureConn) SetDeadline(t time.Time) error      { return c.rawPC.SetDeadline(t) }
func (c *ssBatchCaptureConn) SetReadDeadline(t time.Time) error  { return c.rawPC.SetReadDeadline(t) }
func (c *ssBatchCaptureConn) SetWriteDeadline(t time.Time) error { return c.rawPC.SetWriteDeadline(t) }

type ssBatchPacketConn struct {
	rawPC          net.PacketConn
	epc            packet.EnhancePacketConn
	rawBatchReader packet.BatchWaitReadFrom
	rawBatchWriter packet.BatchWriteTo
	serverAddr     net.Addr
	serverAddrPort netip.AddrPort

	captureConn   *ssBatchCaptureConn
	ssPC          N.NetPacketConn
	frontHeadroom int
	rearHeadroom  int

	writeMu sync.Mutex
	encBuf  []byte
}

func (c *ssBatchPacketConn) getEncBuf(need int) []byte {
	if cap(c.encBuf) >= need {
		return c.encBuf[:need]
	}
	size := c.frontHeadroom + 1500 + c.rearHeadroom
	if size < 2048 {
		size = 2048
	}
	if need > size {
		size = need
	}
	c.encBuf = make([]byte, size)
	return c.encBuf[:need]
}

func newSSBatchPacketConn(method shadowsocks.Method, rawPC net.PacketConn, serverAddr net.Addr) net.PacketConn {
	epc := packet.NewEnhancePacketConn(rawPC)
	batchReader, _ := epc.(packet.BatchWaitReadFrom)
	batchWriter, _ := epc.(packet.BatchWriteTo)

	captureConn := &ssBatchCaptureConn{
		rawPC:      rawPC,
		serverAddr: serverAddr,
	}
	ssPC := method.DialPacketConn(captureConn)

	return &ssBatchPacketConn{
		rawPC:          rawPC,
		epc:            epc,
		rawBatchReader: batchReader,
		rawBatchWriter: batchWriter,
		serverAddr:     serverAddr,
		serverAddrPort: udpAddrToAddrPort(serverAddr),
		captureConn:    captureConn,
		ssPC:           ssPC,
		frontHeadroom:  N.CalculateFrontHeadroom(ssPC),
		rearHeadroom:   N.CalculateRearHeadroom(ssPC),
	}
}

func (c *ssBatchPacketConn) writeSingleLocked(p []byte, dest M.Socksaddr, fallbackAddr net.Addr) error {
	need := c.frontHeadroom + len(p) + c.rearHeadroom
	if need <= 4096 {
		b := buf.With(c.getEncBuf(need))
		b.Resize(c.frontHeadroom, 0)
		_, _ = b.Write(p)
		return c.ssPC.WritePacket(b, dest)
	}
	_, err := c.ssPC.WriteTo(p, fallbackAddr)
	return err
}

func (c *ssBatchPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	c.writeMu.Lock()
	defer c.writeMu.Unlock()
	if err := c.writeSingleLocked(p, M.SocksaddrFromNet(addr), addr); err != nil {
		return 0, err
	}
	return len(p), nil
}

func (c *ssBatchPacketConn) WriteBatchTo(payloads [][]byte, dst netip.AddrPort) (int, error) {
	if len(payloads) == 0 {
		return 0, nil
	}
	dest := M.SocksaddrFromNetIP(dst)
	if c.rawBatchWriter == nil || !c.serverAddrPort.IsValid() || len(payloads) == 1 {
		udpAddr := net.UDPAddrFromAddrPort(dst)
		c.writeMu.Lock()
		defer c.writeMu.Unlock()
		for i, p := range payloads {
			if err := c.writeSingleLocked(p, dest, udpAddr); err != nil {
				return i, err
			}
		}
		return len(payloads), nil
	}

	c.writeMu.Lock()
	defer c.writeMu.Unlock()

	slab := udpBatchSlabPool.Get().(*udpBatchSlab)
	defer slab.put()

	sentTotal := 0
	slab.slices = slab.slices[:0]
	c.captureConn.captureWrite = true
	c.captureConn.outSlab = slab
	c.captureConn.outOff = 0
	c.captureConn.inPlaceSlot = nil

	resetCapture := func() {
		c.captureConn.captureWrite = false
		c.captureConn.outSlab = nil
		c.captureConn.inPlaceSlot = nil
	}
	flushSlab := func() error {
		if len(slab.slices) == 0 {
			return nil
		}
		c.captureConn.captureWrite = false
		n, werr := c.rawBatchWriter.WriteBatchTo(slab.slices, c.serverAddrPort)
		sentTotal += n
		slab.slices = slab.slices[:0]
		c.captureConn.outOff = 0
		c.captureConn.inPlaceSlot = nil
		if werr != nil {
			return werr
		}
		if n == 0 {
			return io.ErrShortWrite
		}
		c.captureConn.captureWrite = true
		return nil
	}

	var encErr error
	for _, p := range payloads {
		need := c.frontHeadroom + len(p) + c.rearHeadroom
		if (c.captureConn.outOff+need > len(slab.buf) || len(slab.slices) >= cap(slab.slices)) && len(slab.slices) > 0 {
			if err := flushSlab(); err != nil {
				resetCapture()
				return sentTotal, err
			}
		}
		var b *buf.Buffer
		if c.captureConn.outOff+need <= len(slab.buf) {
			slot := slab.buf[c.captureConn.outOff : c.captureConn.outOff+need]
			c.captureConn.inPlaceSlot = slot
			b = buf.With(slot)
		} else {
			c.captureConn.inPlaceSlot = nil
			b = buf.NewSize(need)
		}
		b.Resize(c.frontHeadroom, 0)
		_, _ = b.Write(p)
		if err := c.ssPC.WritePacket(b, dest); err != nil {
			encErr = err
			break
		}
	}
	err := flushSlab()
	resetCapture()
	if err != nil {
		return sentTotal, err
	}
	if encErr != nil {
		return sentTotal, encErr
	}
	return sentTotal, nil
}

func (c *ssBatchPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	return c.ssPC.ReadFrom(p)
}

func (c *ssBatchPacketConn) WaitReadFrom() (data []byte, put func(), addr net.Addr, err error) {
	for {
		rawData, rawPut, _, rerr := c.epc.WaitReadFrom()
		if rerr != nil {
			if rawPut != nil {
				rawPut()
			}
			return nil, nil, nil, rerr
		}
		if len(rawData) == 0 {
			if rawPut != nil {
				rawPut()
			}
			continue
		}
		outBuf := pool.Get(pool.UDPBufferSize)
		decBuf := buf.With(outBuf)

		c.captureConn.captureRead = true
		c.captureConn.inData = rawData
		dest, derr := c.ssPC.ReadPacket(decBuf)
		c.captureConn.captureRead = false
		c.captureConn.inData = nil
		if rawPut != nil {
			rawPut()
		}
		if derr != nil {
			_ = pool.Put(outBuf)
			return nil, nil, nil, derr
		}
		if dest.IsFqdn() {
			addr = dest
		} else {
			addr = dest.UDPAddr()
		}
		return decBuf.Bytes(), func() { _ = pool.Put(outBuf) }, addr, nil
	}
}

func (c *ssBatchPacketConn) WaitReadBatchFrom(dst []packet.BatchPacket) (int, func(), error) {
	if len(dst) == 0 {
		return 0, nil, nil
	}
	if c.rawBatchReader == nil || len(dst) == 1 {
		data, put, addr, err := c.WaitReadFrom()
		if err != nil || len(data) == 0 {
			if put != nil {
				put()
			}
			return 0, nil, err
		}
		dst[0] = packet.BatchPacket{Data: data, From: udpAddrToAddrPort(addr)}
		return 1, put, nil
	}

	var rawBatch [packet.UDPBatchReadSize]packet.BatchPacket
	limit := len(dst)
	if limit > len(rawBatch) {
		limit = len(rawBatch)
	}

	n, rawPut, err := c.rawBatchReader.WaitReadBatchFrom(rawBatch[:limit])
	if err != nil || n == 0 {
		if rawPut != nil {
			rawPut()
		}
		return 0, nil, err
	}

	outSlab := udpBatchSlabPool.Get().(*udpBatchSlab)
	outOff, valid := 0, 0

	c.captureConn.captureRead = true
	for i := 0; i < n; i++ {
		raw := rawBatch[i].Data
		if len(raw) == 0 {
			continue
		}
		slotNeed := len(raw)
		if slotNeed < 256 {
			slotNeed = 256
		}
		var decSlice []byte
		if outOff+slotNeed <= len(outSlab.buf) {
			decSlice = outSlab.buf[outOff : outOff+slotNeed]
			outOff += slotNeed
		} else {
			decSlice = make([]byte, slotNeed)
		}
		decBuf := buf.With(decSlice)
		c.captureConn.inData = raw
		dest, derr := c.ssPC.ReadPacket(decBuf)
		if derr != nil {
			continue
		}
		var from netip.AddrPort
		if dest.IsIP() {
			from = netip.AddrPortFrom(dest.Addr.Unmap(), dest.Port)
		}
		dst[valid] = packet.BatchPacket{Data: decBuf.Bytes(), From: from}
		valid++
	}
	c.captureConn.captureRead = false
	c.captureConn.inData = nil
	if rawPut != nil {
		rawPut()
	}

	if valid == 0 {
		outSlab.put()
		return 0, nil, nil
	}
	return valid, outSlab.put, nil
}

func (c *ssBatchPacketConn) Close() error                       { return c.ssPC.Close() }
func (c *ssBatchPacketConn) LocalAddr() net.Addr                { return c.rawPC.LocalAddr() }
func (c *ssBatchPacketConn) SetDeadline(t time.Time) error      { return c.rawPC.SetDeadline(t) }
func (c *ssBatchPacketConn) SetReadDeadline(t time.Time) error  { return c.rawPC.SetReadDeadline(t) }
func (c *ssBatchPacketConn) SetWriteDeadline(t time.Time) error { return c.rawPC.SetWriteDeadline(t) }

var _ packet.EnhancePacketConn = (*ssBatchPacketConn)(nil)
var _ packet.BatchWaitReadFrom = (*ssBatchPacketConn)(nil)
var _ packet.BatchWriteTo = (*ssBatchPacketConn)(nil)
