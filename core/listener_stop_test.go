package main

import (
	"net"
	"testing"

	"github.com/metacubex/mihomo/listener"
	LC "github.com/metacubex/mihomo/listener/config"
)

func TestStopListenersClosesTunnels(t *testing.T) {
	probe, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	addr := probe.Addr().String()
	_ = probe.Close()

	tunnels := []LC.Tunnel{{
		Network: []string{"tcp", "udp"},
		Address: addr,
		Target:  "127.0.0.1:9",
		Proxy:   "DIRECT",
	}}
	listener.PatchTunnel(tunnels, nil)
	listener.LastTunConf = LC.Tun{Enable: true, Device: "test"}

	stopListeners()

	if listener.LastTunConf.Enable {
		t.Fatal("LastTunConf not reset")
	}
	rebind, err := net.Listen("tcp", addr)
	if err != nil {
		t.Fatalf("port still in use: %s", err)
	}
	_ = rebind.Close()

	listener.PatchTunnel(tunnels, nil)
	stopListeners()
}
