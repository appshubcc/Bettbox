//go:build !android

package main

import (
	"net"
	"testing"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/listener"
)

// A port chosen by TCP can already be in use by an unrelated UDP socket.
func occupyMixedPort(t *testing.T, network string) (int, func() error) {
	t.Helper()
	for range 16 {
		tcp, err := net.Listen("tcp4", "127.0.0.1:0")
		if err != nil {
			t.Fatal(err)
		}
		udp, err := net.ListenPacket("udp4", tcp.Addr().String())
		if err != nil {
			_ = tcp.Close()
			continue
		}
		port := tcp.Addr().(*net.TCPAddr).Port
		if network == "tcp" {
			_ = udp.Close()
			return port, tcp.Close
		}
		_ = tcp.Close()
		return port, udp.Close
	}
	t.Fatal("no free loopback TCP/UDP port pair")
	return 0, nil
}

func TestMixedListenerStartup(t *testing.T) {
	previous, running := currentConfig, isRunning
	t.Cleanup(func() {
		stopListeners()
		currentConfig, isRunning = previous, running
	})
	general := &config.General{}
	currentConfig = &config.Config{General: general}
	if !handleStartListener() {
		t.Fatal("mixed-port: 0 must remain supported")
	}
	for _, network := range []string{"tcp", "udp"} {
		t.Run(network, func(t *testing.T) {
			stopListeners()
			isRunning = false
			port, release := occupyMixedPort(t, network)
			general.MixedPort = port
			t.Cleanup(func() { _ = release() })
			if handleStartListener() || isRunning || listener.GetPorts().MixedPort != 0 {
				t.Fatal("failed bind was reported as a running mixed listener")
			}
			if err := release(); err != nil {
				t.Fatal(err)
			}
			for range 2 {
				if !handleStartListener() || !isRunning || listener.GetPorts().MixedPort != general.MixedPort {
					t.Fatal("start failed after releasing the port")
				}
			}
		})
	}
}
