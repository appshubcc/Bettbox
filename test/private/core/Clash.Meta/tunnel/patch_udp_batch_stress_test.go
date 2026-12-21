package tunnel

import (
	"math/rand"
	"net"
	"net/netip"
	"os"
	"runtime"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"
)

type harnessChurnPC struct {
	*mockBatchPacketConn
	single atomic.Int64
}

func (h *harnessChurnPC) WriteTo(b []byte, addr net.Addr) (int, error) {
	h.single.Add(1)
	return len(b), nil
}

func TestHarnessPacketSenderChurn(t *testing.T) {
	sessions := 300
	if os.Getenv("HARNESS_SHORT") != "" {
		sessions = 60
	}
	baseG := runtime.NumGoroutine()
	var (
		created atomic.Int64
		wg      sync.WaitGroup
		mu      sync.Mutex
		pkts    []*batchMockUDPPacket
	)
	dsts := []netip.AddrPort{
		netip.MustParseAddrPort("198.51.100.10:9002"),
		netip.MustParseAddrPort("198.51.100.20:53"),
	}
	for i := 0; i < sessions; i++ {
		wg.Add(1)
		go func(i int) {
			defer wg.Done()
			rnd := rand.New(rand.NewSource(int64(i)))
			base := &harnessChurnPC{mockBatchPacketConn: &mockBatchPacketConn{}}
			s := newPacketSender().(*packetSender)
			early := rnd.Intn(2) == 0
			if early {
				go s.Process(base, nil)
			}
			var pwg sync.WaitGroup
			for p := 0; p < 3; p++ {
				pwg.Add(1)
				go func(p int) {
					defer pwg.Done()
					rnd := rand.New(rand.NewSource(int64(i*10 + p)))
					for b := 0; b < 20; b++ {
						n := 1 + rnd.Intn(40)
						batch := make([]C.PacketAdapter, n)
						local := make([]*batchMockUDPPacket, n)
						for k := range batch {
							d := dsts[(b+k)%len(dsts)]
							mp := &batchMockUDPPacket{data: make([]byte, 64), lAddr: &net.UDPAddr{IP: net.IPv4(10, 0, 0, 1), Port: 40000 + i}}
							local[k] = mp
							batch[k] = C.NewPacketAdapter(mp, &C.Metadata{NetWork: C.UDP, SrcIP: netip.MustParseAddr("10.0.0.1"), SrcPort: uint16(40000 + i), DstIP: d.Addr(), DstPort: d.Port()})
						}
						created.Add(int64(n))
						mu.Lock()
						pkts = append(pkts, local...)
						mu.Unlock()
						s.SendBatch(batch)
						if rnd.Intn(8) == 0 {
							runtime.Gosched()
						}
					}
				}(p)
			}
			if !early {
				time.Sleep(time.Duration(rnd.Intn(300)) * time.Microsecond)
				go s.Process(base, nil)
			}
			time.Sleep(time.Duration(rnd.Intn(2000)) * time.Microsecond)
			s.Close()
			pwg.Wait()
		}(i)
	}
	wg.Wait()
	deadline := time.Now().Add(10 * time.Second)
	for time.Now().Before(deadline) {
		undropped := 0
		mu.Lock()
		for _, p := range pkts {
			if p.dropped.Load() == 0 {
				undropped++
			}
		}
		mu.Unlock()
		if undropped == 0 {
			break
		}
		time.Sleep(10 * time.Millisecond)
	}
	mu.Lock()
	defer mu.Unlock()
	var zero, multi int
	for _, p := range pkts {
		switch d := p.dropped.Load(); {
		case d == 0:
			zero++
		case d > 1:
			multi++
		}
	}
	if zero != 0 || multi != 0 {
		t.Fatalf("packets=%d never dropped=%d dropped more than once=%d", len(pkts), zero, multi)
	}
	time.Sleep(200 * time.Millisecond)
	if g := runtime.NumGoroutine(); g > baseG+2 {
		buf := make([]byte, 1<<16)
		n := runtime.Stack(buf, true)
		t.Fatalf("goroutines %d > baseline %d\n%s", g, baseG, buf[:n])
	}
	t.Logf("sessions=%d packets=%d", sessions, created.Load())
}
