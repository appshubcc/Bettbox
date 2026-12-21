package outbound

import (
	"bytes"
	"context"
	"encoding/binary"
	"fmt"
	"net"
	"net/netip"
	"os"
	"strconv"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/net/packet"
	"github.com/metacubex/mihomo/transport/trojan"

	"github.com/metacubex/sing-shadowsocks/shadowaead_2022"
	shadowsocks "github.com/metacubex/sing-shadowsocks2"
	"github.com/metacubex/sing/common/bufio"
	"github.com/metacubex/sing/common/buf"
	M "github.com/metacubex/sing/common/metadata"
	N "github.com/metacubex/sing/common/network"
	"github.com/metacubex/sing/common/uot"
)

var e2eDst = netip.MustParseAddrPort("198.51.100.10:9002")

func e2eMethod(t testing.TB) shadowsocks.Method {
	cipher := os.Getenv("E2E_CIPHER")
	if cipher == "" {
		cipher = "aes-128-gcm"
	}
	opts := shadowsocks.MethodOptions{Password: "e2e-pass-123"}
	if cipher == "2022-blake3-aes-128-gcm" {
		opts.Password = "AAAAAAAAAAAAAAAAAAAAAA=="
	}
	m, err := shadowsocks.CreateMethod(cipher, opts)
	if err != nil {
		t.Fatalf("CreateMethod: %v", err)
	}
	return m
}

func e2ePayload(seq uint32, size int) []byte {
	b := make([]byte, size)
	binary.BigEndian.PutUint32(b[0:4], seq)
	binary.BigEndian.PutUint32(b[4:8], uint32(size))
	for i := 8; i < size; i++ {
		b[i] = byte(seq*13 + uint32(i)*5)
	}
	return b
}

func e2eCheck(b []byte) (uint32, bool) {
	if len(b) < 8 {
		return 0, false
	}
	seq := binary.BigEndian.Uint32(b[0:4])
	if int(binary.BigEndian.Uint32(b[4:8])) != len(b) {
		return seq, false
	}
	return seq, bytes.Equal(b, e2ePayload(seq, len(b)))
}

func TestE2EServer(t *testing.T) {
	mode := os.Getenv("E2E_SERVER")
	if mode == "" {
		t.Skip("E2E_SERVER not set")
	}
	listen := os.Getenv("E2E_LISTEN")
	switch mode {
	case "ss":
		pc, err := net.ListenPacket("udp4", listen)
		if err != nil {
			t.Fatal(err)
		}
		_ = pc.(*net.UDPConn).SetReadBuffer(8 << 20)
		srv := e2eMethod(t).DialPacketConn(&udpServerConn{pc: pc})
		fmt.Println("READY")
		for {
			b := buf.NewPacket()
			dest, err := srv.ReadPacket(b)
			if err != nil {
				b.Release()
				if ne, ok := err.(net.Error); ok && ne.Timeout() {
					continue
				}
				continue
			}
			_ = srv.WritePacket(b, dest)
		}
	case "ss2022":
		pc, err := net.ListenPacket("udp4", listen)
		if err != nil {
			t.Fatal(err)
		}
		_ = pc.(*net.UDPConn).SetReadBuffer(8 << 20)
		svc, err := shadowaead_2022.NewServiceWithPassword("2022-blake3-aes-128-gcm", "AAAAAAAAAAAAAAAAAAAAAA==", 300, e2eEchoHandler{}, time.Now)
		if err != nil {
			t.Fatal(err)
		}
		out := bufio.NewPacketConn(pc)
		fmt.Println("READY")
		for {
			b := buf.NewPacket()
			n, from, err := pc.ReadFrom(b.FreeBytes())
			if err != nil {
				b.Release()
				continue
			}
			b.Truncate(n)
			_ = svc.NewPacket(context.Background(), out, b, M.Metadata{Source: M.SocksaddrFromNet(from)})
		}
	case "socks":
		pc, err := net.ListenPacket("udp4", listen)
		if err != nil {
			t.Fatal(err)
		}
		_ = pc.(*net.UDPConn).SetReadBuffer(8 << 20)
		fmt.Println("READY")
		rb := make([]byte, 65536)
		for {
			n, from, err := pc.ReadFrom(rb)
			if err != nil {
				continue
			}
			if _, _, ok := decodeSocks5UDPZeroCopy(rb[:n]); !ok {
				continue
			}
			_, _ = pc.WriteTo(rb[:n], from)
		}
	case "trojan", "uot":
		ln, err := net.Listen("tcp4", listen)
		if err != nil {
			t.Fatal(err)
		}
		fmt.Println("READY")
		for {
			c, err := ln.Accept()
			if err != nil {
				return
			}
			go func(c net.Conn) {
				defer c.Close()
				if mode == "trojan" {
					pc := trojan.NewPacketConn(c)
					for {
						data, put, addr, err := pc.WaitReadFrom()
						if err != nil {
							return
						}
						_, werr := pc.WriteTo(data, addr)
						put()
						if werr != nil {
							return
						}
					}
				}
				req, err := uot.ReadRequest(c)
				if err != nil {
					return
				}
				pc := uot.NewConn(c, *req)
				rb := make([]byte, 65536)
				for {
					n, addr, err := pc.ReadFrom(rb)
					if err != nil {
						return
					}
					if _, err := pc.WriteTo(rb[:n], addr); err != nil {
						return
					}
				}
			}(c)
		}
	}
}

type e2eEchoHandler struct{}

func (e2eEchoHandler) NewConnection(ctx context.Context, conn net.Conn, metadata M.Metadata) error {
	return conn.Close()
}

func (e2eEchoHandler) NewPacketConnection(ctx context.Context, conn N.PacketConn, metadata M.Metadata) error {
	for {
		b := buf.NewPacket()
		dest, err := conn.ReadPacket(b)
		if err != nil {
			b.Release()
			return err
		}
		out := buf.NewSize(b.Len() + 128)
		out.Resize(64, 0)
		_, _ = out.Write(b.Bytes())
		b.Release()
		if err := conn.WritePacket(out, dest); err != nil {
			return err
		}
	}
}

func (e2eEchoHandler) NewError(ctx context.Context, err error) {}

type e2eClient struct {
	write func([][]byte) (int, error)
	read  func(func([]byte, netip.AddrPort)) error
	close func()
}

func newE2EClient(t *testing.T, mode, server string) *e2eClient {
	switch mode {
	case "ss", "socks":
		raw, err := net.ListenPacket("udp4", "0.0.0.0:0")
		if err != nil {
			t.Fatal(err)
		}
		_ = raw.(*net.UDPConn).SetReadBuffer(8 << 20)
		sa, _ := net.ResolveUDPAddr("udp4", server)
		var pc net.PacketConn
		if mode == "ss" {
			pc = newSSBatchPacketConn(e2eMethod(t), raw, sa)
		} else {
			a, b := net.Pipe()
			_ = b
			pc = newSocksPacketConn(raw, sa, a)
		}
		bw := pc.(packet.BatchWriteTo)
		br := pc.(packet.BatchWaitReadFrom)
		single := os.Getenv("E2E_SINGLE") != ""
		return &e2eClient{
			write: func(p [][]byte) (int, error) {
				if single {
					for i, x := range p {
						if _, err := pc.WriteTo(x, net.UDPAddrFromAddrPort(e2eDst)); err != nil {
							return i, err
						}
					}
					return len(p), nil
				}
				return bw.WriteBatchTo(p, e2eDst)
			},
			read: func(fn func([]byte, netip.AddrPort)) error {
				var dst [packet.UDPBatchReadSize]packet.BatchPacket
				for {
					if single {
						data, put, addr, err := pc.(packet.EnhancePacketConn).WaitReadFrom()
						if err != nil {
							return err
						}
						fn(data, udpAddrToAddrPort(addr))
						put()
						continue
					}
					n, put, err := br.WaitReadBatchFrom(dst[:])
					if err != nil {
						return err
					}
					for i := 0; i < n; i++ {
						fn(dst[i].Data, dst[i].From)
					}
					if put != nil {
						put()
					}
				}
			},
			close: func() { _ = pc.Close() },
		}
	case "trojan", "uot":
		c, err := net.Dial("tcp4", server)
		if err != nil {
			t.Fatal(err)
		}
		var (
			bw packet.BatchWriteTo
			ep interface {
				WaitReadFrom() ([]byte, func(), net.Addr, error)
			}
		)
		if mode == "trojan" {
			pc := trojan.NewPacketConn(c)
			bw, ep = pc, pc
		} else {
			pc := newUOTBatchPacketConn(c, uot.Request{Destination: M.SocksaddrFromNetIP(e2eDst)})
			bw, ep = pc, pc
		}
		return &e2eClient{
			write: func(p [][]byte) (int, error) { return bw.WriteBatchTo(p, e2eDst) },
			read: func(fn func([]byte, netip.AddrPort)) error {
				for {
					data, put, addr, err := ep.WaitReadFrom()
					if err != nil {
						return err
					}
					fn(data, udpAddrToAddrPort(addr))
					if put != nil {
						put()
					}
				}
			},
			close: func() { _ = c.Close() },
		}
	}
	t.Fatalf("unknown mode %s", mode)
	return nil
}

func e2eSizes(pattern string, n int) []int {
	out := make([]int, n)
	for i := range out {
		switch pattern {
		case "train":
			out[i] = 1100
		case "big":
			out[i] = 1400
		default:
			out[i] = []int{1100, 1100, 1100, 40, 1300, 600, 1100, 8, 1100, 1350}[i%10]
		}
	}
	return out
}

func TestE2EClient(t *testing.T) {
	mode := os.Getenv("E2E_CLIENT")
	if mode == "" {
		t.Skip("E2E_CLIENT not set")
	}
	total, _ := strconv.Atoi(os.Getenv("E2E_COUNT"))
	if total == 0 {
		total = 2000
	}
	maxLoss, _ := strconv.ParseFloat(os.Getenv("E2E_MAX_LOSS"), 64)
	strictOrder := os.Getenv("E2E_ORDER") != ""
	c := newE2EClient(t, mode, os.Getenv("E2E_SERVER_ADDR"))
	var (
		mu      sync.Mutex
		seen    = make(map[uint32]int)
		bad     int
		badFrom int
		reorder int
		last    = -1
		recvd   int
	)
	done := make(chan error, 1)
	go func() {
		done <- c.read(func(b []byte, from netip.AddrPort) {
			seq, ok := e2eCheck(b)
			mu.Lock()
			defer mu.Unlock()
			recvd++
			if !ok {
				bad++
				return
			}
			if from != e2eDst {
				badFrom++
			}
			seen[seq]++
			if int(seq) < last {
				reorder++
			}
			last = int(seq)
		})
	}()
	sizes := e2eSizes(os.Getenv("E2E_PATTERN"), total)
	start := time.Now()
	var seq uint32
	for off := 0; off < total; off += 32 {
		end := off + 32
		if end > total {
			end = total
		}
		batch := make([][]byte, 0, end-off)
		for _, s := range sizes[off:end] {
			batch = append(batch, e2ePayload(seq, s))
			seq++
		}
		n, err := c.write(batch)
		if err != nil || n != len(batch) {
			t.Fatalf("write: n=%d want %d err=%v", n, len(batch), err)
		}
		time.Sleep(500 * time.Microsecond)
	}
	deadline := time.Now().Add(15 * time.Second)
	for time.Now().Before(deadline) {
		mu.Lock()
		got := len(seen)
		mu.Unlock()
		if got == total {
			break
		}
		time.Sleep(20 * time.Millisecond)
	}
	time.Sleep(300 * time.Millisecond)
	elapsed := time.Since(start)
	c.close()
	<-done
	mu.Lock()
	defer mu.Unlock()
	dups := 0
	for _, v := range seen {
		if v > 1 {
			dups += v - 1
		}
	}
	loss := 100 * float64(total-len(seen)) / float64(total)
	fmt.Printf("E2E mode=%s sent=%d unique=%d recvd=%d loss=%.2f%% dup=%d reorder=%d corrupt=%d badfrom=%d elapsed=%s\n",
		mode, total, len(seen), recvd, loss, dups, reorder, bad, badFrom, elapsed.Round(time.Millisecond))
	if bad != 0 || badFrom != 0 {
		t.Errorf("corrupt=%d badfrom=%d", bad, badFrom)
	}
	if loss > maxLoss {
		t.Errorf("loss %.2f%% > %.2f%%", loss, maxLoss)
	}
	if strictOrder && (reorder != 0 || dups != 0) {
		t.Errorf("order violated: reorder=%d dup=%d", reorder, dups)
	}
}
