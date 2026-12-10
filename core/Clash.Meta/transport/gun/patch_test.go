package gun

import (
	"context"
	"errors"
	"net"
	"testing"
)

func newTestClient() *Client {
	return NewClient(func() *Transport {
		return NewTransport(func(context.Context, string, string) (net.Conn, error) {
			return nil, errors.New("unused")
		}, nil, &Config{})
	}, 0, 0, 0)
}

func TestClientCloseIdleDropsIdleTransports(t *testing.T) {
	c := newTestClient()
	first := c.getTransport()
	first.count.Add(-1)
	c.CloseIdle()
	if len(c.transports) != 0 {
		t.Fatalf("idle transport kept: %d", len(c.transports))
	}
	if first.ctx.Err() == nil {
		t.Fatal("idle transport not closed")
	}
	if c.getTransport() == first {
		t.Fatal("closed transport reused")
	}
}

func TestClientCloseIdleKeepsBusyTransports(t *testing.T) {
	c := newTestClient()
	busy := c.getTransport()
	c.CloseIdle()
	if len(c.transports) != 1 || c.transports[0] != busy {
		t.Fatal("busy transport dropped")
	}
	if busy.ctx.Err() != nil {
		t.Fatal("busy transport closed")
	}
}

func TestClientDialHoldsTransportUntilConnClosed(t *testing.T) {
	c := newTestClient()
	conn, err := c.Dial()
	if err != nil {
		t.Fatal(err)
	}
	transport := c.transports[0]
	if got := transport.count.Load(); got != 1 {
		t.Fatalf("count = %d, want 1", got)
	}
	c.CloseIdle()
	if transport.ctx.Err() != nil {
		t.Fatal("transport closed while in use")
	}
	_ = conn.Close()
	if got := transport.count.Load(); got != 0 {
		t.Fatalf("count = %d, want 0", got)
	}
	c.CloseIdle()
	if transport.ctx.Err() == nil {
		t.Fatal("idle transport not closed")
	}
}
