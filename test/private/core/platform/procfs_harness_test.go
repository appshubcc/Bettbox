//go:build linux

package platform

import (
	"bufio"
	"fmt"
	"net"
	"os"
	"os/exec"
	"strconv"
	"strings"
	"sync"
	"sync/atomic"
	"syscall"
	"testing"
	"time"
)

func TestMain(m *testing.M) {
	if mode := os.Getenv("PROCFS_HELPER"); mode != "" {
		var (
			pc  net.PacketConn
			ln  net.Listener
			err error
		)
		switch mode {
		case "udp-wild":
			pc, err = net.ListenPacket("udp4", "0.0.0.0:0")
		case "udp-local":
			pc, err = net.ListenPacket("udp4", "127.0.0.1:0")
		case "tcp-dial":
			var c net.Conn
			c, err = net.Dial("tcp4", os.Getenv("PROCFS_TARGET"))
			if err == nil {
				fmt.Println(c.LocalAddr().(*net.TCPAddr).Port)
			}
		}
		if err != nil {
			fmt.Println("ERR", err)
			os.Exit(1)
		}
		if pc != nil {
			fmt.Println(pc.LocalAddr().(*net.UDPAddr).Port)
		}
		_ = ln
		bufio.NewReader(os.Stdin).ReadString('\n')
		os.Exit(0)
	}
	os.Exit(m.Run())
}

func procfsHelper(t *testing.T, mode, target string, uid uint32) (int, func()) {
	t.Helper()
	cmd := exec.Command(os.Args[0], "-test.run=^$")
	cmd.Env = append(os.Environ(), "PROCFS_HELPER="+mode, "PROCFS_TARGET="+target)
	cmd.SysProcAttr = &syscall.SysProcAttr{Credential: &syscall.Credential{Uid: uid, Gid: uid}}
	stdin, _ := cmd.StdinPipe()
	stdout, _ := cmd.StdoutPipe()
	if err := cmd.Start(); err != nil {
		t.Skipf("start helper as uid %d: %v", uid, err)
	}
	line, err := bufio.NewReader(stdout).ReadString('\n')
	if err != nil || strings.HasPrefix(line, "ERR") {
		t.Fatalf("helper: %q %v", line, err)
	}
	port, err := strconv.Atoi(strings.TrimSpace(line))
	if err != nil {
		t.Fatalf("helper port %q: %v", line, err)
	}
	return port, func() {
		_ = stdin.Close()
		_ = cmd.Wait()
	}
}

func TestHarnessProcfsUID(t *testing.T) {
	if os.Getuid() != 0 {
		t.Skip("needs root to run helpers as another uid")
	}
	if netIndexOfLocal < 0 || netIndexOfUid < 0 {
		t.Fatalf("procfs columns not detected: local=%d uid=%d", netIndexOfLocal, netIndexOfUid)
	}
	const uid = 4321
	src := net.IPv4(127, 0, 0, 1)

	port, stop := procfsHelper(t, "udp-local", "", uid)
	got := QuerySocketUidFromProcFs(&net.UDPAddr{IP: src, Port: port}, nil)
	stop()
	if got != uid {
		t.Errorf("udp bound to 127.0.0.1: uid=%d want %d", got, uid)
	}

	ln, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()
	go func() {
		for {
			c, err := ln.Accept()
			if err != nil {
				return
			}
			defer c.Close()
		}
	}()
	port, stop = procfsHelper(t, "tcp-dial", ln.Addr().String(), uid)
	got = QuerySocketUidFromProcFs(&net.TCPAddr{IP: src, Port: port}, nil)
	stop()
	if got != uid {
		t.Errorf("tcp connected: uid=%d want %d", got, uid)
	}

	port, stop = procfsHelper(t, "udp-wild", "", uid)
	got = QuerySocketUidFromProcFs(&net.UDPAddr{IP: src, Port: port}, nil)
	stop()
	if got != uid {
		t.Errorf("udp bound to 0.0.0.0 (sendto without connect): uid=%d want %d", got, uid)
	}
}

func TestHarnessProcfsConcurrentClose(t *testing.T) {
	if netIndexOfLocal < 0 || netIndexOfUid < 0 {
		t.Skip("procfs columns not detected")
	}
	var (
		stop    atomic.Bool
		wg      sync.WaitGroup
		ports   sync.Map
		queries atomic.Int64
		found   atomic.Int64
	)
	for w := 0; w < 4; w++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for !stop.Load() {
				pc, err := net.ListenPacket("udp4", "127.0.0.1:0")
				if err != nil {
					continue
				}
				p := pc.LocalAddr().(*net.UDPAddr).Port
				ports.Store(p, true)
				time.Sleep(time.Millisecond)
				_ = pc.Close()
				ports.Delete(p)
			}
		}()
	}
	for q := 0; q < 4; q++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for !stop.Load() {
				ports.Range(func(k, _ any) bool {
					uid := QuerySocketUidFromProcFs(&net.UDPAddr{IP: net.IPv4(127, 0, 0, 1), Port: k.(int)}, nil)
					queries.Add(1)
					if uid == os.Getuid() {
						found.Add(1)
					} else if uid != -1 {
						t.Errorf("unexpected uid %d", uid)
					}
					return false
				})
			}
		}()
	}
	time.Sleep(3 * time.Second)
	stop.Store(true)
	wg.Wait()
	t.Logf("queries=%d found=%d", queries.Load(), found.Load())
	if queries.Load() == 0 || found.Load() == 0 {
		t.Errorf("no successful lookups")
	}
}

func TestHarnessPurgeNativeMemory(t *testing.T) {
	for i := 0; i < 3; i++ {
		PurgeNativeMemory()
		if got := QuerySocketUidFromProcFs(&net.UDPAddr{IP: net.IPv4(127, 0, 0, 1), Port: 1}, nil); got != -1 {
			t.Fatalf("unexpected uid %d", got)
		}
	}
}
