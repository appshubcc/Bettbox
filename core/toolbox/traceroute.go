package toolbox

import (
	"context"
	"crypto/rand"
	"encoding/binary"
	"encoding/json"
	"errors"
	"math"
	"net"
	"net/netip"
	"slices"
	"sync"
	"sync/atomic"
	"time"

	"golang.org/x/net/icmp"
	"golang.org/x/net/ipv4"
	"golang.org/x/net/ipv6"
)

const (
	tracerouteMaxHops     = 64
	tracerouteMaxCount    = 999
	tracerouteMinInterval = 500
	tracerouteMaxInterval = 10000
	traceroutePayload     = 24
	tracerouteWait        = 2 * time.Second
	tracerouteStagger     = 25 * time.Millisecond
	tracerouteNotify      = 120 * time.Millisecond

	traceStatusReply       = "reply"
	traceStatusHop         = "hop"
	traceStatusUnreachable = "unreachable"
	traceStatusLost        = "lost"
)

type TracerouteParams struct {
	Target   string `json:"target"`
	MaxHops  int    `json:"max-hops"`
	Count    int    `json:"count"`
	Interval int    `json:"interval"`
}

type TracerouteHop struct {
	TTL         int      `json:"ttl"`
	Addrs       []string `json:"addrs"`
	Sent        int      `json:"sent"`
	Received    int      `json:"received"`
	Last        float64  `json:"last"`
	Best        float64  `json:"best"`
	Worst       float64  `json:"worst"`
	Avg         float64  `json:"avg"`
	StDev       float64  `json:"stdev"`
	Unreachable bool     `json:"unreachable"`
	sum         float64
	squares     float64
}

type TracerouteState struct {
	Session  int             `json:"session"`
	Phase    string          `json:"phase"`
	Target   string          `json:"target"`
	Address  string          `json:"address"`
	MaxHops  int             `json:"max-hops"`
	Count    int             `json:"count"`
	Interval int             `json:"interval"`
	Round    int             `json:"round"`
	Reached  int             `json:"reached"`
	Elapsed  float64         `json:"elapsed"`
	Hops     []TracerouteHop `json:"hops"`
	Error    string          `json:"error"`
}

type traceReply struct {
	status string
	from   netip.Addr
	rtt    float64
}

type traceProber interface {
	probe(ctx context.Context, ttl, seq int) traceReply
	close()
}

type traceEvent struct {
	status string
	from   netip.Addr
	id     int
	seq    int
	at     time.Time
}

var (
	tracerouteLock   sync.Mutex
	tracerouteCancel context.CancelFunc
	tracerouteSerial int
)

func normalizeTracerouteParams(params TracerouteParams) TracerouteParams {
	if params.MaxHops <= 0 {
		params.MaxHops = 30
	}
	params.MaxHops = min(params.MaxHops, tracerouteMaxHops)
	if params.Count <= 0 {
		params.Count = 10
	}
	params.Count = min(params.Count, tracerouteMaxCount)
	if params.Interval <= 0 {
		params.Interval = 1000
	}
	params.Interval = max(tracerouteMinInterval, min(params.Interval, tracerouteMaxInterval))
	return params
}

func (h *TracerouteHop) add(reply traceReply) {
	h.Sent++
	if reply.status == traceStatusLost {
		return
	}
	if reply.from.IsValid() && !reply.from.IsUnspecified() {
		addr := reply.from.Unmap().String()
		if !slices.Contains(h.Addrs, addr) {
			h.Addrs = append(h.Addrs, addr)
		}
	}
	if reply.status == traceStatusUnreachable {
		h.Unreachable = true
	}
	h.Received++
	h.Last = reply.rtt
	if h.Received == 1 || reply.rtt < h.Best {
		h.Best = reply.rtt
	}
	h.Worst = max(h.Worst, reply.rtt)
	h.sum += reply.rtt
	h.squares += reply.rtt * reply.rtt
	n := float64(h.Received)
	h.Avg = h.sum / n
	h.StDev = math.Sqrt(max(0, h.squares/n-h.Avg*h.Avg))
}

func traceVisible(hops []TracerouteHop, reached, limit int) []TracerouteHop {
	n := reached
	if n == 0 {
		last := 0
		for i := range hops[:limit] {
			if hops[i].Received > 0 {
				last = i + 1
			}
		}
		n = min(last+1, limit)
	}
	visible := make([]TracerouteHop, n)
	for i := range visible {
		visible[i] = hops[i]
		visible[i].Addrs = slices.Clone(hops[i].Addrs)
	}
	return visible
}

func traceSleep(ctx context.Context, d time.Duration) bool {
	if d <= 0 {
		return ctx.Err() == nil
	}
	timer := time.NewTimer(d)
	defer timer.Stop()
	select {
	case <-ctx.Done():
		return false
	case <-timer.C:
		return true
	}
}

func newTracerouteProber(addr netip.Addr) (traceProber, string) {
	prober, err := newTraceProber(addr)
	if err != nil {
		if localPingDenied(err) {
			return nil, localPingErrorDenied
		}
		return nil, localPingErrorNetwork
	}
	return prober, ""
}

func runTraceroute(ctx context.Context, session int, params TracerouteParams, notify func(TracerouteState)) TracerouteState {
	params = normalizeTracerouteParams(params)
	state := TracerouteState{
		Session:  session,
		Phase:    localPingPhaseResolving,
		Target:   params.Target,
		MaxHops:  params.MaxHops,
		Count:    params.Count,
		Interval: params.Interval,
		Hops:     []TracerouteHop{},
	}
	if notify == nil {
		notify = func(TracerouteState) {}
	}
	notify(state)
	addr, code := localPingResolve(ctx, params.Target)
	if ctx.Err() != nil {
		state.Phase = localPingPhaseDone
		return state
	}
	if code == "" {
		state.Address = addr.String()
	}
	var prober traceProber
	if code == "" {
		prober, code = newTracerouteProber(addr)
	}
	if code != "" {
		state.Phase = localPingPhaseDone
		state.Error = code
		return state
	}
	defer prober.close()

	hops := make([]TracerouteHop, params.MaxHops)
	for i := range hops {
		hops[i].TTL = i + 1
		hops[i].Addrs = []string{}
	}
	var limit atomic.Int32
	limit.Store(int32(params.MaxHops))
	state.Phase = localPingPhaseRunning
	start := time.Now()
	notify(state)

	type result struct {
		ttl   int
		reply traceReply
	}
	results := make(chan result, params.MaxHops)
	launches := make(chan int)
	scheduled := make(chan struct{})
	go func() {
		defer close(scheduled)
		interval := time.Duration(params.Interval) * time.Millisecond
		seq := 0
		for round := 1; round <= params.Count; round++ {
			if round > 1 && !traceSleep(ctx, time.Until(start.Add(time.Duration(round-1)*interval))) {
				return
			}
			for ttl := 1; ttl <= int(limit.Load()); ttl++ {
				if ttl > 1 && !traceSleep(ctx, tracerouteStagger) {
					return
				}
				select {
				case <-ctx.Done():
					return
				case launches <- round:
				}
				seq++
				go func(ttl, seq int) {
					probeCtx, cancel := context.WithTimeout(ctx, tracerouteWait)
					reply := prober.probe(probeCtx, ttl, seq)
					cancel()
					results <- result{ttl: ttl, reply: reply}
				}(ttl, seq)
			}
		}
	}()

	dirty := false
	publish := func() {
		dirty = false
		state.Elapsed = time.Since(start).Seconds()
		state.Hops = traceVisible(hops, state.Reached, int(limit.Load()))
		notify(state)
	}
	ticker := time.NewTicker(tracerouteNotify)
	defer ticker.Stop()
	pending := 0
	scheduling := scheduled
	for scheduling != nil || pending > 0 {
		select {
		case round := <-launches:
			pending++
			if round != state.Round {
				state.Round = round
				publish()
			}
		case <-scheduling:
			scheduling = nil
		case <-ticker.C:
			if dirty && ctx.Err() == nil {
				publish()
			}
		case r := <-results:
			pending--
			if ctx.Err() != nil || r.ttl > int(limit.Load()) {
				continue
			}
			hops[r.ttl-1].add(r.reply)
			dirty = true
			switch {
			case r.reply.status == traceStatusReply:
				first := state.Reached == 0
				state.Reached = r.ttl
				limit.Store(int32(r.ttl))
				if first {
					publish()
				}
			case r.reply.status == traceStatusUnreachable && state.Reached == 0:
				limit.Store(int32(r.ttl))
			}
		}
	}

	state.Phase = localPingPhaseDone
	state.Elapsed = time.Since(start).Seconds()
	state.Hops = traceVisible(hops, state.Reached, int(limit.Load()))
	for len(state.Hops) > 0 && state.Hops[len(state.Hops)-1].Sent == 0 {
		state.Hops = state.Hops[:len(state.Hops)-1]
	}
	return state
}

func HandleStartTraceroute(paramsString string) string {
	params := TracerouteParams{}
	_ = json.Unmarshal([]byte(paramsString), &params)
	ctx, cancel := context.WithCancel(context.Background())
	tracerouteLock.Lock()
	if tracerouteCancel != nil {
		tracerouteCancel()
	}
	tracerouteCancel = cancel
	tracerouteSerial++
	serial := tracerouteSerial
	tracerouteLock.Unlock()
	defer func() {
		tracerouteLock.Lock()
		if tracerouteSerial == serial {
			tracerouteCancel = nil
		}
		tracerouteLock.Unlock()
		cancel()
	}()
	state := runTraceroute(ctx, serial, params, func(state TracerouteState) {
		notify(MessageTraceroute, state)
	})
	data, _ := json.Marshal(state)
	return string(data)
}

func HandleCancelTraceroute() bool {
	tracerouteLock.Lock()
	defer tracerouteLock.Unlock()
	if tracerouteCancel != nil {
		tracerouteCancel()
		tracerouteCancel = nil
	}
	return true
}

func traceParse(b []byte, is6 bool) (traceEvent, bool) {
	proto := 1
	if is6 {
		proto = 58
	}
	msg, err := icmp.ParseMessage(proto, b)
	if err != nil {
		return traceEvent{}, false
	}
	var inner []byte
	event := traceEvent{}
	switch msg.Type {
	case ipv4.ICMPTypeEchoReply, ipv6.ICMPTypeEchoReply:
		echo, ok := msg.Body.(*icmp.Echo)
		if !ok {
			return event, false
		}
		event.status, event.id, event.seq = traceStatusReply, echo.ID, echo.Seq
		return event, true
	case ipv4.ICMPTypeTimeExceeded, ipv6.ICMPTypeTimeExceeded:
		body, ok := msg.Body.(*icmp.TimeExceeded)
		if !ok {
			return event, false
		}
		event.status, inner = traceStatusHop, body.Data
	case ipv4.ICMPTypeDestinationUnreachable, ipv6.ICMPTypeDestinationUnreachable:
		body, ok := msg.Body.(*icmp.DstUnreach)
		if !ok {
			return event, false
		}
		event.status, inner = traceStatusUnreachable, body.Data
	default:
		return event, false
	}
	echoType := byte(8)
	if is6 {
		if len(inner) < 40 || inner[0]>>4 != 6 || inner[6] != 58 {
			return event, false
		}
		inner, echoType = inner[40:], 128
	} else {
		if len(inner) < 20 || inner[0]>>4 != 4 || inner[9] != 1 {
			return event, false
		}
		ihl := int(inner[0]&0x0f) * 4
		if ihl < 20 || ihl > len(inner) {
			return event, false
		}
		inner = inner[ihl:]
	}
	if len(inner) < 8 || inner[0] != echoType {
		return event, false
	}
	event.id = int(binary.BigEndian.Uint16(inner[4:6]))
	event.seq = int(binary.BigEndian.Uint16(inner[6:8]))
	return event, true
}

func traceTransient(err error) bool {
	return localPingErrno(err) != 0
}

type traceSocket struct {
	conn     net.PacketConn
	p4       *ipv4.PacketConn
	p6       *ipv6.PacketConn
	dst      netip.Addr
	target   net.Addr
	id       int
	matchID  bool
	errQueue bool
	payload  []byte
	recv     func([]byte) (traceEvent, bool, error)

	sendMu  sync.Mutex
	mu      sync.Mutex
	waiting map[int]chan traceEvent
	done    chan struct{}
	once    sync.Once
}

func newTraceSocket(conn net.PacketConn, dst netip.Addr, target net.Addr, matchID, errQueue bool) *traceSocket {
	var random [2]byte
	_, _ = rand.Read(random[:])
	p := &traceSocket{
		conn:     conn,
		dst:      dst,
		target:   target,
		id:       int(binary.BigEndian.Uint16(random[:])),
		matchID:  matchID,
		errQueue: errQueue,
		payload:  localPingPayload(traceroutePayload),
		waiting:  map[int]chan traceEvent{},
		done:     make(chan struct{}),
	}
	if dst.Is4() {
		p.p4 = ipv4.NewPacketConn(conn)
	} else {
		p.p6 = ipv6.NewPacketConn(conn)
	}
	if errQueue {
		p.recv = traceErrQueueReader(conn, dst.Is6())
	}
	if p.recv == nil {
		p.recv = p.readFrom
	}
	go p.readLoop()
	return p
}

func (p *traceSocket) readFrom(buf []byte) (traceEvent, bool, error) {
	n, from, err := p.conn.ReadFrom(buf)
	if err != nil {
		return traceEvent{}, false, err
	}
	event, ok := traceParse(buf[:n], p.dst.Is6())
	event.at = time.Now()
	switch addr := from.(type) {
	case *net.IPAddr:
		event.from, _ = netip.AddrFromSlice(addr.IP)
	case *net.UDPAddr:
		event.from, _ = netip.AddrFromSlice(addr.IP)
	}
	event.from = event.from.Unmap()
	return event, ok, nil
}

func (p *traceSocket) readLoop() {
	buf := make([]byte, 65536)
	for {
		event, ok, err := p.recv(buf)
		if err != nil {
			select {
			case <-p.done:
				return
			default:
			}
			var netErr net.Error
			if traceTransient(err) || (errors.As(err, &netErr) && netErr.Timeout()) {
				continue
			}
			return
		}
		if !ok || (p.matchID && event.id != p.id) {
			continue
		}
		p.mu.Lock()
		ch := p.waiting[event.seq]
		p.mu.Unlock()
		if ch != nil {
			select {
			case ch <- event:
			default:
			}
		}
	}
}

func (p *traceSocket) send(data []byte, ttl int) error {
	p.sendMu.Lock()
	defer p.sendMu.Unlock()
	var err error
	if p.p4 != nil {
		err = p.p4.SetTTL(ttl)
	} else {
		err = p.p6.SetHopLimit(ttl)
	}
	if err != nil {
		return err
	}
	for range 3 {
		if _, err = p.conn.WriteTo(data, p.target); err == nil || !p.errQueue || !traceTransient(err) {
			return err
		}
	}
	return err
}

func (p *traceSocket) probe(ctx context.Context, ttl, seq int) traceReply {
	var kind icmp.Type = ipv4.ICMPTypeEcho
	if p.dst.Is6() {
		kind = ipv6.ICMPTypeEchoRequest
	}
	key := seq & 0xffff
	msg := icmp.Message{Type: kind, Body: &icmp.Echo{ID: p.id, Seq: key, Data: p.payload}}
	data, err := msg.Marshal(nil)
	if err != nil {
		return traceReply{status: traceStatusLost}
	}
	ch := make(chan traceEvent, 1)
	p.mu.Lock()
	p.waiting[key] = ch
	p.mu.Unlock()
	defer func() {
		p.mu.Lock()
		delete(p.waiting, key)
		p.mu.Unlock()
	}()
	start := time.Now()
	if err := p.send(data, ttl); err != nil {
		return traceReply{status: traceStatusLost}
	}
	select {
	case event := <-ch:
		return traceReply{status: event.status, from: event.from, rtt: localPingMillis(event.at.Sub(start))}
	case <-ctx.Done():
		return traceReply{status: traceStatusLost}
	}
}

func (p *traceSocket) close() {
	p.once.Do(func() {
		close(p.done)
		_ = p.conn.Close()
	})
}
