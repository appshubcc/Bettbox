package net

import (
	"errors"
	"net"
	"sync"
	"syscall"

	"github.com/metacubex/sing/common"
	"github.com/metacubex/sing/common/buf"
	"github.com/metacubex/sing/common/network"
)

type asyncReadableConn interface {
	SetReadReadyCallback(fn func())
	TryRead(p []byte) (int, error)
}

type asyncTCPRelay struct {
	left     net.Conn
	right    net.Conn
	readable asyncReadableConn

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
	r := &asyncTCPRelay{left: leftConn, right: rightConn, readable: readable, cached: cached, scheduled: cached != nil}
	readable.SetReadReadyCallback(r.onReadable)
	if cached != nil {
		go r.drain()
	}
	go func() {
		_, err := RelayCopy(leftConn, rightConn)
		r.finishDownstream(err)
	}()
	return true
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
	go r.drain()
}

var errAsyncRelayWouldBlock = errors.New("async relay would block")

func (r *asyncTCPRelay) Read(p []byte) (int, error) {
	n, err := r.readable.TryRead(p)
	if errors.Is(err, syscall.EAGAIN) {
		err = errAsyncRelayWouldBlock
	}
	return n, err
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
	}
	for {
		_, err := RelayCopyWithProfile(r.right, r, buf.BufferSize, buf.BufferSize, 0)
		if !errors.Is(err, errAsyncRelayWouldBlock) {
			r.finishUpload(err == nil)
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
