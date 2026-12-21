package net

import (
	"bufio"
	"bytes"
	"crypto/sha256"
	"errors"
	"fmt"
	"io"
	"math/rand"
	"net"
	"os"
	"runtime"
	"strconv"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

type relayPlainConn struct{ c net.Conn }

func (p *relayPlainConn) Read(b []byte) (int, error)         { return p.c.Read(b) }
func (p *relayPlainConn) Write(b []byte) (int, error)        { return p.c.Write(b) }
func (p *relayPlainConn) Close() error                       { return p.c.Close() }
func (p *relayPlainConn) LocalAddr() net.Addr                { return p.c.LocalAddr() }
func (p *relayPlainConn) RemoteAddr() net.Addr               { return p.c.RemoteAddr() }
func (p *relayPlainConn) SetDeadline(t time.Time) error      { return p.c.SetDeadline(t) }
func (p *relayPlainConn) SetReadDeadline(t time.Time) error  { return p.c.SetReadDeadline(t) }
func (p *relayPlainConn) SetWriteDeadline(t time.Time) error { return p.c.SetWriteDeadline(t) }
func (p *relayPlainConn) CloseWrite() error {
	if cw, ok := p.c.(interface{ CloseWrite() error }); ok {
		return cw.CloseWrite()
	}
	return nil
}

func relayData(seed int64, n int) []byte {
	b := make([]byte, n)
	rand.New(rand.NewSource(seed)).Read(b)
	return b
}

func TestRelayNetnsServer(t *testing.T) {
	if os.Getenv("RELAY_ROLE") != "server" {
		t.Skip()
	}
	ln, err := net.Listen("tcp4", os.Getenv("RELAY_LISTEN"))
	if err != nil {
		t.Fatal(err)
	}
	fmt.Println("READY")
	for {
		c, err := ln.Accept()
		if err != nil {
			return
		}
		go func(c *net.TCPConn) {
			defer c.Close()
			var mode [1]byte
			if _, err := io.ReadFull(c, mode[:]); err != nil {
				return
			}
			switch mode[0] {
			case 'E':
				_, _ = io.Copy(c, c)
				_ = c.CloseWrite()
				_, _ = io.Copy(io.Discard, c)
			case 'Z':
				time.Sleep(3 * time.Second)
				_, _ = io.Copy(c, c)
				_ = c.CloseWrite()
			case 'R':
				_, _ = io.CopyN(io.Discard, c, 256<<10)
				_ = c.SetLinger(0)
			case 'H':
				h := sha256.New()
				_, _ = io.Copy(h, c)
				_, _ = c.Write(h.Sum(nil))
				_, _ = c.Write(relayData(7, 4<<20))
				_ = c.CloseWrite()
			}
		}(c.(*net.TCPConn))
	}
}

func TestRelayNetnsRelay(t *testing.T) {
	if os.Getenv("RELAY_ROLE") != "relay" {
		t.Skip()
	}
	ln, err := net.Listen("tcp4", os.Getenv("RELAY_LISTEN"))
	if err != nil {
		t.Fatal(err)
	}
	stats, err := net.Listen("tcp4", os.Getenv("RELAY_STATS"))
	if err != nil {
		t.Fatal(err)
	}
	var active atomic.Int64
	go func() {
		for {
			c, err := stats.Accept()
			if err != nil {
				return
			}
			runtime.GC()
			var ms runtime.MemStats
			runtime.ReadMemStats(&ms)
			fmt.Fprintf(c, "active=%d goroutines=%d heap=%d bursts=%d\n", active.Load(), runtime.NumGoroutine(), ms.HeapInuse, relayBurstsHeld.Load())
			c.Close()
		}
	}()
	plain := os.Getenv("RELAY_PLAIN") != ""
	fmt.Println("READY")
	for {
		left, err := ln.Accept()
		if err != nil {
			return
		}
		go func(left net.Conn) {
			right, err := net.Dial("tcp4", os.Getenv("RELAY_UPSTREAM"))
			if err != nil {
				left.Close()
				return
			}
			active.Add(1)
			defer active.Add(-1)
			var l, r net.Conn = left, right
			if plain {
				l, r = &relayPlainConn{left}, &relayPlainConn{right}
			}
			Relay(l, r)
		}(left)
	}
}

func relayStats(t *testing.T) string {
	c, err := net.Dial("tcp4", os.Getenv("RELAY_STATS"))
	if err != nil {
		t.Fatal(err)
	}
	defer c.Close()
	line, _ := bufio.NewReader(c).ReadString('\n')
	return line
}

func TestRelayNetnsClient(t *testing.T) {
	if os.Getenv("RELAY_ROLE") != "client" {
		t.Skip()
	}
	addr := os.Getenv("RELAY_ADDR")
	size, _ := strconv.Atoi(os.Getenv("RELAY_SIZE"))
	if size == 0 {
		size = 16 << 20
	}
	conns, _ := strconv.Atoi(os.Getenv("RELAY_CONNS"))
	if conns == 0 {
		conns = 4
	}
	fmt.Print("before ", relayStats(t))

	t.Run("echo", func(t *testing.T) {
		var wg sync.WaitGroup
		for i := 0; i < conns; i++ {
			wg.Add(1)
			go func(i int) {
				defer wg.Done()
				for _, mode := range []byte{'E', 'Z'} {
					c, err := net.Dial("tcp4", addr)
					if err != nil {
						t.Error(err)
						return
					}
					data := relayData(int64(i), size)
					start := time.Now()
					errc := make(chan error, 1)
					go func() {
						_, err := c.Write(append([]byte{mode}, data...))
						if err == nil {
							err = c.(*net.TCPConn).CloseWrite()
						}
						errc <- err
					}()
					_ = c.SetReadDeadline(time.Now().Add(60 * time.Second))
					got, err := io.ReadAll(c)
					werr := <-errc
					c.Close()
					if err != nil || werr != nil {
						t.Errorf("conn %d mode %c: read err=%v write err=%v", i, mode, err, werr)
						continue
					}
					if !bytes.Equal(got, data) {
						t.Errorf("conn %d mode %c: echo mismatch len=%d want=%d", i, mode, len(got), len(data))
					}
					t.Logf("conn %d mode %c %d bytes in %s", i, mode, len(got), time.Since(start).Round(time.Millisecond))
				}
			}(i)
		}
		wg.Wait()
	})

	t.Run("halfclose", func(t *testing.T) {
		c, err := net.Dial("tcp4", addr)
		if err != nil {
			t.Fatal(err)
		}
		defer c.Close()
		data := relayData(99, size)
		_, _ = c.Write([]byte{'H'})
		_, _ = c.Write(data)
		_ = c.(*net.TCPConn).CloseWrite()
		_ = c.SetReadDeadline(time.Now().Add(60 * time.Second))
		got, err := io.ReadAll(c)
		if err != nil {
			t.Fatalf("read: %v", err)
		}
		want := sha256.Sum256(data)
		if len(got) != 32+4<<20 || !bytes.Equal(got[:32], want[:]) || !bytes.Equal(got[32:], relayData(7, 4<<20)) {
			t.Fatalf("half-close response mismatch len=%d", len(got))
		}
	})

	t.Run("rst", func(t *testing.T) {
		c, err := net.Dial("tcp4", addr)
		if err != nil {
			t.Fatal(err)
		}
		defer c.Close()
		_, _ = c.Write([]byte{'R'})
		start := time.Now()
		_ = c.SetDeadline(time.Now().Add(20 * time.Second))
		chunk := relayData(3, 64<<10)
		var werr, rerr error
		for i := 0; i < 1024 && werr == nil; i++ {
			_, werr = c.Write(chunk)
		}
		_, rerr = io.ReadAll(c)
		var ne net.Error
		if (errors.As(werr, &ne) && ne.Timeout()) || (errors.As(rerr, &ne) && ne.Timeout()) {
			t.Fatalf("relay did not propagate reset: write=%v read=%v", werr, rerr)
		}
		t.Logf("after reset: write=%v read=%v in %s", werr, rerr, time.Since(start).Round(time.Millisecond))
	})

	time.Sleep(2 * time.Second)
	after := relayStats(t)
	fmt.Print("after ", after)
	var active, g int
	fmt.Sscanf(after, "active=%d goroutines=%d", &active, &g)
	if active != 0 {
		t.Errorf("relays still active: %s", after)
	}
}
