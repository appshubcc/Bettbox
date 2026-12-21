//go:build linux || android

package packet

import (
	"bytes"
	"encoding/binary"
	"fmt"
	"net"
	"net/netip"
	"os"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/pool"
)

func harnessPayload(seq uint32, size int) []byte {
	if size < 8 {
		size = 8
	}
	b := make([]byte, size)
	binary.BigEndian.PutUint32(b[0:4], seq)
	binary.BigEndian.PutUint32(b[4:8], uint32(size))
	for i := 8; i < size; i++ {
		b[i] = byte(seq*31 + uint32(i)*7)
	}
	return b
}

func harnessCheck(b []byte) (uint32, error) {
	if len(b) < 8 {
		return 0, fmt.Errorf("short datagram len=%d", len(b))
	}
	seq := binary.BigEndian.Uint32(b[0:4])
	size := binary.BigEndian.Uint32(b[4:8])
	if int(size) != len(b) {
		return seq, fmt.Errorf("seq=%d len=%d want=%d", seq, len(b), size)
	}
	want := harnessPayload(seq, int(size))
	if !bytes.Equal(want, b) {
		return seq, fmt.Errorf("seq=%d content mismatch", seq)
	}
	return seq, nil
}

type harnessReceiver struct {
	conn *enhanceUDPConn
	mu   sync.Mutex
	seqs []uint32
	errs []error
	done chan struct{}
}

func newHarnessReceiver(t *testing.T, network, addr string, batch bool) *harnessReceiver {
	t.Helper()
	pc, err := net.ListenPacket(network, addr)
	if err != nil {
		t.Skipf("listen %s %s: %v", network, addr, err)
	}
	uc := pc.(*net.UDPConn)
	_ = uc.SetReadBuffer(8 << 20)
	r := &harnessReceiver{conn: NewEnhancePacketConn(uc).(*enhanceUDPConn), done: make(chan struct{})}
	go func() {
		defer close(r.done)
		var dst [UDPBatchReadSize]BatchPacket
		for {
			if batch {
				n, put, err := r.conn.WaitReadBatchFrom(dst[:])
				if err != nil {
					return
				}
				r.mu.Lock()
				for i := 0; i < n; i++ {
					seq, cerr := harnessCheck(dst[i].Data)
					r.seqs = append(r.seqs, seq)
					if cerr != nil {
						r.errs = append(r.errs, cerr)
					}
					if !dst[i].From.IsValid() {
						r.errs = append(r.errs, fmt.Errorf("seq=%d invalid From", seq))
					}
				}
				r.mu.Unlock()
				if put != nil {
					put()
				}
				continue
			}
			data, put, _, err := r.conn.WaitReadFrom()
			if err != nil {
				return
			}
			seq, cerr := harnessCheck(data)
			r.mu.Lock()
			r.seqs = append(r.seqs, seq)
			if cerr != nil {
				r.errs = append(r.errs, cerr)
			}
			r.mu.Unlock()
			if put != nil {
				put()
			}
		}
	}()
	return r
}

func (r *harnessReceiver) addrPort() netip.AddrPort {
	return r.conn.LocalAddr().(*net.UDPAddr).AddrPort()
}

func (r *harnessReceiver) wait(t *testing.T, want int) []uint32 {
	t.Helper()
	deadline := time.Now().Add(10 * time.Second)
	for time.Now().Before(deadline) {
		r.mu.Lock()
		n := len(r.seqs)
		r.mu.Unlock()
		if n >= want {
			break
		}
		time.Sleep(5 * time.Millisecond)
	}
	time.Sleep(50 * time.Millisecond)
	r.mu.Lock()
	defer r.mu.Unlock()
	for _, e := range r.errs {
		t.Errorf("receiver: %v", e)
	}
	r.errs = nil
	out := append([]uint32(nil), r.seqs...)
	r.seqs = r.seqs[:0]
	return out
}

func harnessSender(t *testing.T, network, addr string) *enhanceUDPConn {
	t.Helper()
	pc, err := net.ListenPacket(network, addr)
	if err != nil {
		t.Skipf("listen %s %s: %v", network, addr, err)
	}
	uc := pc.(*net.UDPConn)
	_ = uc.SetWriteBuffer(8 << 20)
	return NewEnhancePacketConn(uc).(*enhanceUDPConn)
}

func harnessSizes(pattern string, n int) []int {
	sizes := make([]int, n)
	for i := range sizes {
		switch pattern {
		case "train":
			sizes[i] = 1200
			if i%16 == 15 {
				sizes[i] = 300
			}
		case "mixed":
			sizes[i] = []int{1200, 1200, 1200, 64, 1452, 1472, 8, 1200, 9000, 1200}[i%10]
			if sizes[i] > pool.UDPBufferSize {
				sizes[i] = pool.UDPBufferSize
			}
		case "large":
			sizes[i] = 1400
		}
	}
	return sizes
}

func harnessSend(t *testing.T, c *enhanceUDPConn, dst netip.AddrPort, seq *uint32, sizes []int) int {
	t.Helper()
	sent := 0
	for off := 0; off < len(sizes); off += 48 {
		end := off + 48
		if end > len(sizes) {
			end = len(sizes)
		}
		payloads := make([][]byte, 0, end-off)
		for _, s := range sizes[off:end] {
			payloads = append(payloads, harnessPayload(*seq, s))
			*seq++
		}
		n, err := c.WriteBatchTo(payloads, dst)
		if err != nil {
			t.Fatalf("WriteBatchTo: n=%d err=%v", n, err)
		}
		if n != len(payloads) {
			t.Fatalf("WriteBatchTo short: n=%d want=%d", n, len(payloads))
		}
		sent += n
		time.Sleep(2 * time.Millisecond)
	}
	return sent
}

func harnessState(phase string, conns map[string]*enhanceUDPConn) string {
	parts := []string{
		"phase=" + phase,
		fmt.Sprintf("recvmmsg_off=%v", recvmmsgUnsupported.Load()),
		fmt.Sprintf("sendmmsg_off=%v", sendmmsgUnsupported.Load()),
		fmt.Sprintf("gso_off=%v", udpGSOUnsupported.Load()),
	}
	for _, k := range []string{"A", "B"} {
		if c, ok := conns[k]; ok {
			parts = append(parts, fmt.Sprintf("cap%s=%d", k, c.gsoMaxSeg.Load()))
		}
	}
	return "STATE " + strings.Join(parts, " ")
}

func harnessVerify(t *testing.T, got []uint32, first, count uint32) {
	t.Helper()
	if uint32(len(got)) != count {
		t.Errorf("received %d datagrams want %d", len(got), count)
	}
	for i, s := range got {
		if s != first+uint32(i) {
			t.Errorf("order: index %d seq=%d want=%d", i, s, first+uint32(i))
			return
		}
	}
}

func TestHarnessK28Fault(t *testing.T) {
	if os.Getenv("HARNESS_K28") == "" {
		t.Skip("HARNESS_K28 not set")
	}
	network := os.Getenv("HARNESS_NET")
	if network == "" {
		network = "udp4"
	}
	addr := "127.0.0.1:0"
	if network == "udp6" {
		addr = "[::1]:0"
	}
	pattern := os.Getenv("HARNESS_PATTERN")
	if pattern == "" {
		pattern = "train"
	}
	rounds := 3
	recv := newHarnessReceiver(t, network, addr, os.Getenv("HARNESS_SINGLE_READ") == "")
	defer recv.conn.Close()
	a := harnessSender(t, network, addr)
	defer a.Close()
	b := harnessSender(t, network, addr)
	defer b.Close()
	conns := map[string]*enhanceUDPConn{"A": a, "B": b}
	dst := recv.addrPort()
	var seq uint32
	for round := 0; round < rounds; round++ {
		for _, name := range []string{"A", "B"} {
			first := seq
			sizes := harnessSizes(pattern, 160)
			n := harnessSend(t, conns[name], dst, &seq, sizes)
			got := recv.wait(t, n)
			harnessVerify(t, got, first, uint32(n))
			t.Log(harnessState(fmt.Sprintf("%s%d", name, round), conns))
			fmt.Println(harnessState(fmt.Sprintf("%s%d", name, round), conns))
		}
	}
	_ = recv.conn.Close()
	<-recv.done
}

func harnessFDs() int {
	ents, _ := os.ReadDir("/proc/self/fd")
	return len(ents)
}

func TestHarnessK28Concurrent(t *testing.T) {
	sessions := 32
	if testing.Short() {
		sessions = 8
	}
	time.Sleep(50 * time.Millisecond)
	baseFD := harnessFDs()
	var wg sync.WaitGroup
	for s := 0; s < sessions; s++ {
		wg.Add(1)
		go func(s int) {
			defer wg.Done()
			recv := newHarnessReceiver(t, "udp4", "127.0.0.1:0", true)
			snd := harnessSender(t, "udp4", "127.0.0.1:0")
			dst := recv.addrPort()
			var seq uint32
			var swg sync.WaitGroup
			var mu sync.Mutex
			for w := 0; w < 2; w++ {
				swg.Add(1)
				go func(w int) {
					defer swg.Done()
					for r := 0; r < 10; r++ {
						payloads := make([][]byte, 0, 24)
						mu.Lock()
						for k := 0; k < 24; k++ {
							size := 900
							if (s+r+k)%5 == 0 {
								size = 200
							}
							payloads = append(payloads, harnessPayload(seq, size))
							seq++
						}
						mu.Unlock()
						if n, err := snd.WriteBatchTo(payloads, dst); err != nil || n != len(payloads) {
							t.Errorf("session %d: n=%d err=%v", s, n, err)
							return
						}
					}
				}(w)
			}
			swg.Wait()
			got := recv.wait(t, 2*10*24)
			if len(got) != 2*10*24 {
				t.Errorf("session %d received %d want %d", s, len(got), 2*10*24)
			}
			_ = snd.Close()
			_ = recv.conn.Close()
			<-recv.done
		}(s)
	}
	wg.Wait()
	time.Sleep(100 * time.Millisecond)
	if fd := harnessFDs(); fd > baseFD {
		t.Errorf("fd leak: before=%d after=%d", baseFD, fd)
	}
}

type harnessSink struct {
	pc   *net.UDPConn
	done chan struct{}
}

func newHarnessSink(b *testing.B) *harnessSink {
	pc, err := net.ListenUDP("udp4", &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1)})
	if err != nil {
		b.Fatal(err)
	}
	_ = pc.SetReadBuffer(8 << 20)
	s := &harnessSink{pc: pc, done: make(chan struct{})}
	go func() {
		defer close(s.done)
		ec := NewEnhancePacketConn(pc).(*enhanceUDPConn)
		var dst [UDPBatchReadSize]BatchPacket
		for {
			n, put, err := ec.WaitReadBatchFrom(dst[:])
			if err != nil {
				return
			}
			_ = n
			if put != nil {
				put()
			}
		}
	}()
	return s
}

func harnessBenchPayloads(n, size int) [][]byte {
	out := make([][]byte, n)
	for i := range out {
		out[i] = harnessPayload(uint32(i), size)
	}
	return out
}

func benchmarkHarnessWrite(b *testing.B, mode string, size int) {
	sink := newHarnessSink(b)
	defer func() { _ = sink.pc.Close(); <-sink.done }()
	pc, _ := net.ListenUDP("udp4", &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1)})
	_ = pc.SetWriteBuffer(8 << 20)
	c := NewEnhancePacketConn(pc).(*enhanceUDPConn)
	defer c.Close()
	dst := sink.pc.LocalAddr().(*net.UDPAddr).AddrPort()
	payloads := harnessBenchPayloads(32, size)
	if mode == "sendmmsg" {
		c.gsoMaxSeg.Store(1)
	}
	b.SetBytes(int64(32 * size))
	b.ReportAllocs()
	b.ResetTimer()
	for i := 0; i < b.N; i++ {
		var err error
		switch mode {
		case "single":
			_, err = c.writeSingleFallback(payloads, dst)
		default:
			_, err = c.WriteBatchTo(payloads, dst)
		}
		if err != nil {
			b.Fatal(err)
		}
	}
	b.StopTimer()
	b.ReportMetric(float64(b.Elapsed().Nanoseconds())/float64(b.N*32), "ns/pkt")
}

func BenchmarkHarnessWriteGSO1200(b *testing.B)      { benchmarkHarnessWrite(b, "gso", 1200) }
func BenchmarkHarnessWriteSendmmsg1200(b *testing.B) { benchmarkHarnessWrite(b, "sendmmsg", 1200) }
func BenchmarkHarnessWriteSingle1200(b *testing.B)   { benchmarkHarnessWrite(b, "single", 1200) }
func BenchmarkHarnessWriteSendmmsg200(b *testing.B)  { benchmarkHarnessWrite(b, "sendmmsg", 200) }
func BenchmarkHarnessWriteSingle200(b *testing.B)    { benchmarkHarnessWrite(b, "single", 200) }

func benchmarkHarnessRead(b *testing.B, batch bool) {
	pc, _ := net.ListenUDP("udp4", &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1)})
	_ = pc.SetReadBuffer(16 << 20)
	ec := NewEnhancePacketConn(pc).(*enhanceUDPConn)
	snd, _ := net.ListenUDP("udp4", &net.UDPAddr{IP: net.IPv4(127, 0, 0, 1)})
	_ = snd.SetWriteBuffer(16 << 20)
	sc := NewEnhancePacketConn(snd).(*enhanceUDPConn)
	sc.gsoMaxSeg.Store(1)
	dst := pc.LocalAddr().(*net.UDPAddr).AddrPort()
	payloads := harnessBenchPayloads(32, 1200)
	var dstBuf [UDPBatchReadSize]BatchPacket
	b.SetBytes(1200)
	b.ReportAllocs()
	b.ResetTimer()
	got := 0
	for got < b.N {
		b.StopTimer()
		for k := 0; k < 4; k++ {
			_, _ = sc.WriteBatchTo(payloads, dst)
		}
		b.StartTimer()
		for k := 0; k < 128 && got < b.N; {
			if batch {
				n, put, err := ec.WaitReadBatchFrom(dstBuf[:])
				if err != nil {
					b.Fatal(err)
				}
				put()
				k += n
				got += n
			} else {
				_, put, _, err := ec.WaitReadFrom()
				if err != nil {
					b.Fatal(err)
				}
				put()
				k++
				got++
			}
		}
	}
	b.StopTimer()
	for {
		_ = pc.SetReadDeadline(time.Now().Add(20 * time.Millisecond))
		if _, put, _, err := ec.WaitReadFrom(); err != nil {
			break
		} else {
			put()
		}
	}
	_ = pc.Close()
	_ = snd.Close()
}

func BenchmarkHarnessReadBatch(b *testing.B)  { benchmarkHarnessRead(b, true) }
func BenchmarkHarnessReadSingle(b *testing.B) { benchmarkHarnessRead(b, false) }
