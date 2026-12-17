package net

import (
	"errors"
	"io"
	"net"
	"sync"
	"syscall"

	"github.com/metacubex/mihomo/common/pool"
	"github.com/metacubex/mihomo/constant/features"

	"github.com/metacubex/sing/common"
	"github.com/metacubex/sing/common/buf"
	"github.com/metacubex/sing/common/bufio"
	"github.com/metacubex/sing/common/network"
)

const (
	asyncRelayRawSizeLowMemory = 32 * 1024
	asyncRelayRawSizeStandard  = 64 * 1024
)

type asyncReadableConn interface {
	SetReadReadyCallback(fn func())
	TryRead(p []byte) (int, error)
}

type asyncTCPRelay struct {
	left     net.Conn
	right    net.Conn
	readable asyncReadableConn

	dst               io.Writer
	extWriter         network.ExtendedWriter
	writeCounters     []network.CountFunc
	readOpts          network.ReadWaitOptions
	possiblyRemaining int
	resolved          bool
	useRawWrite       bool
	notFirstWrite     bool

	mu        sync.Mutex
	cached    *buf.Buffer
	scheduled bool
	dirty     bool
	upDone    bool
	downDone  bool
}

func RelayAsync(leftConn, rightConn net.Conn) bool {
	readable, buffered := findAsyncReadable(leftConn)
	if readable == nil {
		return false
	}
	cached := takeBufferedCache(buffered)
	r := &asyncTCPRelay{
		left:              leftConn,
		right:             rightConn,
		readable:          readable,
		dst:               rightConn,
		possiblyRemaining: bufio.MaxCopyExtendedOnceTimes,
		cached:            cached,
		scheduled:         cached != nil,
	}
	readable.SetReadReadyCallback(r.onReadable)
	if cached != nil {
		GoAsync(r.drain)
	}
	go func() {
		_, err := RelayCopy(leftConn, rightConn)
		r.finishDownstream(err)
	}()
	return true
}

func asyncRelayRawBufferSize() int {
	if features.WithLowMemory {
		return asyncRelayRawSizeLowMemory
	}
	return asyncRelayRawSizeStandard
}

func findAsyncReadable(conn net.Conn) (asyncReadableConn, *BufferedConn) {
	var buffered *BufferedConn
	var current any = conn
	for current != nil {
		if readable, ok := current.(asyncReadableConn); ok {
			return readable, buffered
		}
		if layer, ok := current.(*BufferedConn); ok && buffered == nil {
			buffered = layer
			current = layer.ExtendedConn
			continue
		}
		if replaceable, ok := current.(network.ReaderWithUpstream); !ok || !replaceable.ReaderReplaceable() {
			return nil, nil
		}
		var next any
		if upstream, ok := current.(network.WithUpstreamReader); ok {
			next = upstream.UpstreamReader()
		} else if upstream, ok := current.(common.WithUpstream); ok {
			next = upstream.Upstream()
		}
		if next == current {
			return nil, nil
		}
		current = next
	}
	return nil, nil
}

func takeBufferedCache(conn *BufferedConn) *buf.Buffer {
	if conn == nil || conn.r == nil {
		return nil
	}
	reader := conn.r
	conn.r = nil
	length := reader.Buffered()
	if length == 0 {
		return nil
	}
	peeked, _ := reader.Peek(length)
	cached := buf.NewSize(length)
	_, _ = cached.Write(peeked)
	return cached
}

func (r *asyncTCPRelay) onReadable() {
	r.mu.Lock()
	defer r.mu.Unlock()
	if r.upDone {
		return
	}
	if r.scheduled {
		r.dirty = true
		return
	}
	r.scheduled = true
	GoAsync(r.drain)
}

var errAsyncRelayWouldBlock = errors.New("async relay would block")

func (r *asyncTCPRelay) Read(p []byte) (int, error) {
	n, err := r.readable.TryRead(p)
	if errors.Is(err, syscall.EAGAIN) {
		err = errAsyncRelayWouldBlock
	}
	return n, err
}

func (r *asyncTCPRelay) resolveWriter() (done bool, readEOF bool, wouldBlock bool) {
	for {
		r.dst, r.writeCounters = network.UnwrapCountWriter(r.dst, r.writeCounters)
		replaceableWriter, isPossibly := r.dst.(network.WriterPossiblyReplaceable)
		if r.possiblyRemaining != 0 && isPossibly && replaceableWriter.WriterPossiblyReplaceable() {
			r.possiblyRemaining--
			copied, err := bufio.CopyExtendedOnce(r.dst, r, nil, r.writeCounters)
			if copied > 0 {
				r.notFirstWrite = true
			}
			if err != nil {
				if errors.Is(err, errAsyncRelayWouldBlock) {
					return false, false, true
				}
				if errors.Is(err, io.EOF) {
					return true, true, false
				}
				if !r.notFirstWrite {
					_ = network.ReportHandshakeFailure(r, err)
				}
				return true, false, false
			}
			continue
		}
		_, isExt := r.dst.(network.ExtendedWriter)
		r.extWriter = bufio.NewExtendedWriter(r.dst)
		r.readOpts = network.NewReadWaitOptions(r, r.extWriter)
		r.useRawWrite = !isExt && !r.readOpts.NeedHeadroom() && r.readOpts.MTU == 0
		r.resolved = true
		return false, false, false
	}
}

func (r *asyncTCPRelay) drainRaw() (done bool, readEOF bool) {
	rawBuf := pool.Get(asyncRelayRawBufferSize())
	defer pool.Put(rawBuf)
	for {
		n, readErr := r.readable.TryRead(rawBuf)
		if n > 0 {
			written, writeErr := r.dst.Write(rawBuf[:n])
			if written > 0 {
				r.notFirstWrite = true
				countRelayBytes(r.writeCounters, int64(written))
			}
			if writeErr != nil {
				if !r.notFirstWrite {
					_ = network.ReportHandshakeFailure(r, writeErr)
				}
				return true, false
			}
			if written < n {
				return true, false
			}
		}
		if readErr != nil {
			if errors.Is(readErr, syscall.EAGAIN) {
				return false, false
			}
			return true, errors.Is(readErr, io.EOF)
		}
	}
}

func (r *asyncTCPRelay) drainExtended() (done bool, readEOF bool) {
	for {
		buffer := r.readOpts.NewBuffer()
		n, readErr := r.readable.TryRead(buffer.FreeBytes())
		if n > 0 {
			buffer.Truncate(n)
			r.readOpts.PostReturn(buffer)
			writeErr := r.extWriter.WriteBuffer(buffer)
			if writeErr != nil {
				buffer.Leak()
				if !r.notFirstWrite {
					_ = network.ReportHandshakeFailure(r, writeErr)
				}
				return true, false
			}
			r.notFirstWrite = true
			countRelayBytes(r.writeCounters, int64(n))
			if readErr != nil {
				if errors.Is(readErr, syscall.EAGAIN) {
					return false, false
				}
				return true, errors.Is(readErr, io.EOF)
			}
			continue
		}
		buffer.Release()
		if readErr != nil {
			if errors.Is(readErr, syscall.EAGAIN) {
				return false, false
			}
			return true, errors.Is(readErr, io.EOF)
		}
	}
}

func (r *asyncTCPRelay) drain() {
	r.mu.Lock()
	cached := r.cached
	r.cached = nil
	r.mu.Unlock()
	if cached != nil {
		_, err := r.right.Write(cached.Bytes())
		cached.Release()
		if err != nil {
			r.finishUpload(false)
			return
		}
		r.notFirstWrite = true
	}
	for {
		if !r.resolved {
			done, readEOF, wouldBlock := r.resolveWriter()
			if done {
				r.finishUpload(readEOF)
				return
			}
			if wouldBlock {
				r.mu.Lock()
				if r.dirty && !r.upDone {
					r.dirty = false
					r.mu.Unlock()
					continue
				}
				r.scheduled = false
				r.mu.Unlock()
				return
			}
		}
		var done, readEOF bool
		if r.useRawWrite {
			done, readEOF = r.drainRaw()
		} else {
			done, readEOF = r.drainExtended()
		}
		if done {
			r.finishUpload(readEOF)
			return
		}
		r.mu.Lock()
		if r.dirty && !r.upDone {
			r.dirty = false
			r.mu.Unlock()
			continue
		}
		r.scheduled = false
		r.mu.Unlock()
		return
	}
}

func (r *asyncTCPRelay) finishUpload(readEOF bool) {
	r.readable.SetReadReadyCallback(nil)
	if readEOF {
		_ = closeWrite(r.right)
	} else {
		_ = r.right.Close()
	}
	r.mu.Lock()
	r.upDone, r.scheduled = true, false
	done := r.downDone
	r.mu.Unlock()
	if done {
		r.closeBoth()
	}
}

func (r *asyncTCPRelay) finishDownstream(err error) {
	if err == nil {
		_ = closeWrite(r.left)
	} else {
		r.readable.SetReadReadyCallback(nil)
		_ = r.left.Close()
	}
	r.mu.Lock()
	r.downDone = true
	if err != nil {
		r.upDone = true
	}
	done := r.upDone
	r.mu.Unlock()
	if done {
		r.closeBoth()
	}
}

func (r *asyncTCPRelay) closeBoth() {
	_ = r.left.Close()
	_ = r.right.Close()
}
