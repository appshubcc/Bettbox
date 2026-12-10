package adapter

import (
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/atomic"
	C "github.com/metacubex/mihomo/constant"
)

const maxSlotMillis = (1 << 48) - 1

type delaySlot struct {
	mu   sync.Mutex
	head uint8
	size uint8
	buf  [defaultHistoriesNum]uint64
	last atomic.Uint64
}

func encodeSlot(item C.DelayHistory) uint64 {
	var ms uint64
	if !item.Time.IsZero() {
		raw := item.Time.UnixMilli()
		if raw > 0 {
			if raw > maxSlotMillis {
				raw = maxSlotMillis
			}
			ms = uint64(raw)
		}
	}
	return (ms << 16) | uint64(item.Delay)
}

func decodeSlot(v uint64) C.DelayHistory {
	var t time.Time
	if ms := int64(v >> 16); ms > 0 {
		t = time.UnixMilli(ms)
	}
	return C.DelayHistory{
		Time:  t,
		Delay: uint16(v),
	}
}

func (s *delaySlot) Put(items ...C.DelayHistory) {
	s.mu.Lock()
	defer s.mu.Unlock()
	for _, item := range items {
		s.buf[s.head] = encodeSlot(item)
		s.head = (s.head + 1) % defaultHistoriesNum
		if s.size < defaultHistoriesNum {
			s.size++
		}
	}
	if len(items) > 0 {
		s.last.Store(s.buf[(s.head+defaultHistoriesNum-1)%defaultHistoriesNum])
	}
}

func (s *delaySlot) Pop() C.DelayHistory {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.size == 0 {
		return C.DelayHistory{}
	}
	v := s.buf[(s.head+defaultHistoriesNum-s.size)%defaultHistoriesNum]
	s.size--
	if s.size == 0 {
		s.last.Store(0)
	}
	return decodeSlot(v)
}

func (s *delaySlot) Len() int64 {
	s.mu.Lock()
	defer s.mu.Unlock()
	return int64(s.size)
}

func (s *delaySlot) Last() C.DelayHistory {
	v := s.last.Load()
	if v == 0 {
		return C.DelayHistory{}
	}
	return decodeSlot(v)
}

func (s *delaySlot) Copy() []C.DelayHistory {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.size == 0 {
		return nil
	}
	items := make([]C.DelayHistory, s.size)
	start := (s.head + defaultHistoriesNum - s.size) % defaultHistoriesNum
	for i := range items {
		items[i] = decodeSlot(s.buf[(int(start)+i)%defaultHistoriesNum])
	}
	return items
}

type proxyStates struct {
	mu     sync.RWMutex
	states map[string]*internalProxyState
}

func (s *proxyStates) Load(url string) (*internalProxyState, bool) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	state, ok := s.states[url]
	return state, ok
}

func (s *proxyStates) LoadOrStoreFn(url string, valueFn func() *internalProxyState) (*internalProxyState, bool) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if state, ok := s.states[url]; ok {
		return state, true
	}
	if s.states == nil {
		s.states = make(map[string]*internalProxyState, 1)
	}
	state := valueFn()
	s.states[url] = state
	return state, false
}

func (s *proxyStates) Range(f func(url string, state *internalProxyState) bool) {
	s.mu.RLock()
	defer s.mu.RUnlock()
	for url, state := range s.states {
		if !f(url, state) {
			return
		}
	}
}

func (p *Proxy) LastTestTime(url string) time.Time {
	if state, ok := p.extra.Load(url); ok {
		return state.history.Last().Time
	}
	return time.Time{}
}
