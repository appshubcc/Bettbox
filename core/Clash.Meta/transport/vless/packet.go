package vless

import (
	"encoding/binary"
	"errors"
	"io"
	"net"

	"github.com/metacubex/mihomo/common/pool"
)

type PacketConn struct {
	net.Conn
	rAddr net.Addr
}

func (c *PacketConn) WriteTo(b []byte, addr net.Addr) (int, error) {
	if len(b) > 0xffff {
		return 0, errors.New("vless udp packet too large")
	}
	frameLen := 2 + len(b)
	buf := pool.Get(frameLen)
	binary.BigEndian.PutUint16(buf[:2], uint16(len(b)))
	copy(buf[2:], b)
	_, err := c.Conn.Write(buf[:frameLen])
	_ = pool.Put(buf)
	if err != nil {
		return 0, err
	}
	return len(b), nil
}

func (c *PacketConn) ReadFrom(b []byte) (int, net.Addr, error) {
	var hdr [2]byte
	if _, err := io.ReadFull(c.Conn, hdr[:]); err != nil {
		return 0, nil, err
	}
	length := int(binary.BigEndian.Uint16(hdr[:]))
	if len(b) < length {
		n, err := io.ReadFull(c.Conn, b)
		if err == nil {
			_, err = io.CopyN(io.Discard, c.Conn, int64(length-n))
		}
		return n, c.rAddr, err
	}
	n, err := io.ReadFull(c.Conn, b[:length])
	return n, c.rAddr, err
}

func (c *PacketConn) WaitReadFrom() (data []byte, put func(), addr net.Addr, err error) {
	var hdr [2]byte
	if _, err = io.ReadFull(c.Conn, hdr[:]); err != nil {
		return
	}
	length := int(binary.BigEndian.Uint16(hdr[:]))
	readBuf := pool.Get(length)
	put = func() {
		_ = pool.Put(readBuf)
	}
	n, err := io.ReadFull(c.Conn, readBuf[:length])
	if err != nil {
		put()
		put = nil
		return
	}
	data = readBuf[:n]
	addr = c.rAddr
	return
}
