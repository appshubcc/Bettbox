package main

import (
	"flag"
	"log"
	"math/rand"
	"net"
	"sync"
	"time"
)

var (
	listen  = flag.String("listen", "", "listen address")
	target  = flag.String("target", "", "upstream address")
	loss    = flag.Float64("loss", 0, "drop probability per direction")
	dup     = flag.Float64("dup", 0, "duplicate probability")
	delay   = flag.Duration("delay", 0, "base delay")
	jitter  = flag.Duration("jitter", 0, "random extra delay, reorders packets")
	reorder = flag.Float64("reorder", 0, "probability a packet is held back by 4x jitter")
)

func impair(send func([]byte)) func([]byte) {
	var mu sync.Mutex
	rnd := rand.New(rand.NewSource(time.Now().UnixNano()))
	return func(b []byte) {
		mu.Lock()
		drop := rnd.Float64() < *loss
		copies := 1
		if rnd.Float64() < *dup {
			copies = 2
		}
		var ds []time.Duration
		for i := 0; i < copies; i++ {
			d := *delay
			if *jitter > 0 {
				d += time.Duration(rnd.Int63n(int64(*jitter)))
			}
			if rnd.Float64() < *reorder {
				d += 4 * *jitter
			}
			ds = append(ds, d)
		}
		mu.Unlock()
		if drop {
			return
		}
		cp := append([]byte(nil), b...)
		for _, d := range ds {
			if d == 0 {
				send(cp)
				continue
			}
			time.AfterFunc(d, func() { send(cp) })
		}
	}
}

func main() {
	flag.Parse()
	ln, err := net.ListenPacket("udp4", *listen)
	if err != nil {
		log.Fatal(err)
	}
	_ = ln.(*net.UDPConn).SetReadBuffer(8 << 20)
	up, _ := net.ResolveUDPAddr("udp4", *target)
	var mu sync.Mutex
	peers := map[string]net.PacketConn{}
	buf := make([]byte, 65536)
	for {
		n, from, err := ln.ReadFrom(buf)
		if err != nil {
			continue
		}
		mu.Lock()
		uc, ok := peers[from.String()]
		if !ok {
			uc, err = net.ListenPacket("udp4", "0.0.0.0:0")
			if err != nil {
				mu.Unlock()
				continue
			}
			_ = uc.(*net.UDPConn).SetReadBuffer(8 << 20)
			peers[from.String()] = uc
			client := from
			back := impair(func(b []byte) { _, _ = ln.WriteTo(b, client) })
			go func() {
				rb := make([]byte, 65536)
				for {
					m, _, err := uc.ReadFrom(rb)
					if err != nil {
						return
					}
					back(rb[:m])
				}
			}()
			fwd := impair(func(b []byte) { _, _ = uc.WriteTo(b, up) })
			peers[from.String()+"/fwd"] = &fwdConn{uc, fwd}
		}
		f := peers[from.String()+"/fwd"].(*fwdConn)
		mu.Unlock()
		f.fwd(buf[:n])
	}
}

type fwdConn struct {
	net.PacketConn
	fwd func([]byte)
}
