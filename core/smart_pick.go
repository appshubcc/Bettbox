package main

import (
	"maps"
	"math"
	"slices"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

const (
	smartPickDebounce  = 2 * time.Second
	smartPickMaxWait   = 10 * time.Second
	smartFlakyFailures = 2
	smartFlakyPercent  = 3
)

type smartLevel struct {
	tolerance float64
	ratio     float64
	margin    int
	entry     bool
}

var (
	smartLazy     = &smartLevel{tolerance: 1.1998, ratio: 2, margin: 100, entry: true}
	smartBalanced = &smartLevel{tolerance: 1.1314, ratio: 2, margin: 100, entry: true}
	smartActive   = &smartLevel{tolerance: 1.0666, ratio: 1.6, margin: 60}
)

func smartLevelOf(name string) *smartLevel {
	switch name {
	case "lazy":
		return smartLazy
	case "active":
		return smartActive
	}
	return smartBalanced
}

type smartMember struct {
	node   constant.Proxy
	url    string
	rank   int
	cost   float64
	median int
	swing  int
	flaky  bool
}

func (m smartMember) alive(proxy constant.Proxy) bool {
	if m.node != nil {
		proxy = m.node
	}
	if !math.IsInf(m.cost, 1) {
		return proxy.AliveForTestUrl(m.url)
	}
	return proxy.LastDelayForTestUrl(m.url) != math.MaxUint16
}

func (m smartMember) slow(delays []constant.DelayHistory, level *smartLevel, kept bool) bool {
	limit := m.median + max(level.margin/2, 2*m.swing)
	return m.node == nil && len(delays) > 1 && smartOverLimit(delays, limit, kept, level.entry)
}

type smartRanking struct {
	url     string
	members map[string]smartMember
}

func sameSmartRanking(a, b *smartRanking) bool {
	if a == nil || b == nil {
		return a == b
	}
	return a.url == b.url && maps.Equal(a.members, b.members)
}

type smartSnapshot struct {
	groups map[string]*smartRanking
	urls   map[string]struct{}
	deps   map[string]struct{}
}

func (s *smartSnapshot) ranking(group string) *smartRanking {
	if s == nil {
		return nil
	}
	return s.groups[group]
}

var smartState struct {
	mu        sync.Mutex
	rebuildMu sync.Mutex
	enabled   bool
	gen       uint64
	timer     *time.Timer
	since     time.Time
	snapshot  atomic.Pointer[smartSnapshot]
	level     atomic.Pointer[smartLevel]
}

func init() {
	outboundgroup.SmartPick = pickSmartNode
}

func configureSmartPick(enable bool) {
	s := &smartState
	s.mu.Lock()
	if s.enabled == enable {
		s.mu.Unlock()
		return
	}
	s.enabled = enable
	s.mu.Unlock()
	if enable {
		go rebuildSmartPick()
		return
	}
	invalidateSmartPick()
	resetSmartPicks(nil)
}

func configureSmartSensitivity(name string) {
	level := smartLevelOf(name)
	if smartState.level.Swap(level) == level || !smartPickEnabled() {
		return
	}
	resetSmartPicks(nil)
}

func currentSmartLevel() *smartLevel {
	if level := smartState.level.Load(); level != nil {
		return level
	}
	return smartBalanced
}

func invalidateSmartPick() {
	s := &smartState
	s.mu.Lock()
	s.gen++
	if s.timer != nil {
		s.timer.Stop()
		s.timer = nil
	}
	s.snapshot.Store(nil)
	s.mu.Unlock()
}

func smartPickEnabled() bool {
	s := &smartState
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.enabled
}

func reloadSmartPick() {
	invalidateSmartPick()
	go rebuildSmartPick()
}

func clearSmartPick() {
	invalidateSmartPick()
	resetSmartPicks(nil)
	scheduleSmartPick()
}

func scheduleSmartPick() {
	s := &smartState
	s.mu.Lock()
	defer s.mu.Unlock()
	if !s.enabled {
		return
	}
	now := time.Now()
	if s.timer == nil {
		s.since = now
		var timer *time.Timer
		timer = time.AfterFunc(smartPickDebounce, func() { runSmartPick(timer) })
		s.timer = timer
		return
	}
	s.timer.Reset(max(0, min(smartPickDebounce, s.since.Add(smartPickMaxWait).Sub(now))))
}

func noteSmartSample(url string) {
	if snapshot := smartState.snapshot.Load(); snapshot != nil {
		if _, ok := snapshot.urls[url]; ok {
			scheduleSmartPick()
		}
	}
}

func noteSmartGroup(group string) {
	if snapshot := smartState.snapshot.Load(); snapshot != nil {
		if _, ok := snapshot.deps[group]; ok {
			scheduleSmartPick()
		}
	}
}

func runSmartPick(timer *time.Timer) {
	s := &smartState
	s.mu.Lock()
	if s.timer != timer {
		s.mu.Unlock()
		return
	}
	s.timer = nil
	s.mu.Unlock()
	rebuildSmartPick()
}

func rebuildSmartPick() {
	s := &smartState
	s.rebuildMu.Lock()
	defer s.rebuildMu.Unlock()
	s.mu.Lock()
	enabled, gen := s.enabled, s.gen
	s.mu.Unlock()
	if !enabled {
		return
	}
	snapshot := buildSmartSnapshot(tunnel.Proxies(), time.Now().Unix())
	s.mu.Lock()
	current := s.enabled && s.gen == gen
	var old *smartSnapshot
	if current {
		old = s.snapshot.Swap(snapshot)
	}
	s.mu.Unlock()
	if current {
		resetSmartPicks(func(group string) bool {
			return !sameSmartRanking(old.ranking(group), snapshot.ranking(group))
		})
	}
}

func resetSmartPicks(changed func(group string) bool) {
	reset := false
	for name, proxy := range tunnel.Proxies() {
		if _, group, ok := proxyGroupOf(proxy); ok {
			if urlTest, ok := group.(*outboundgroup.URLTest); ok && (changed == nil || changed(name)) {
				urlTest.ResetPick()
				reset = true
			}
		}
	}
	if reset && isGroupPushEnabled() {
		checkGroupsChanged()
	}
}

func buildSmartSnapshot(proxies map[string]constant.Proxy, now int64) *smartSnapshot {
	type groupTargets struct {
		name    string
		url     string
		targets []delayRankTarget
		nodes   map[string]constant.Proxy
	}
	var groups []groupTargets
	wanted := map[string]map[string]struct{}{}
	deps := map[string]struct{}{}
	for name, proxy := range proxies {
		outbound, group, ok := proxyGroupOf(proxy)
		if !ok {
			continue
		}
		if _, ok := group.(*outboundgroup.URLTest); !ok {
			continue
		}
		shape, err := groupShapeOf(outbound)
		if err != nil || shape.testUrl == nil {
			continue
		}
		item := groupTargets{name: name, url: *shape.testUrl, nodes: map[string]constant.Proxy{}}
		for _, member := range group.Proxies() {
			node, url := resolveSmartMember(member, item.url, deps)
			if delayFingerprint(node) == 0 {
				continue
			}
			if node != member {
				item.nodes[member.Name()] = node
			}
			item.targets = append(item.targets, delayRankTarget{Name: member.Name(), Proxy: node.Name(), Url: url})
			if wanted[url] == nil {
				wanted[url] = map[string]struct{}{}
			}
			wanted[url][node.Name()] = struct{}{}
		}
		groups = append(groups, item)
	}
	series := make(map[string]map[string]delaySeries, len(wanted))
	for url, names := range wanted {
		series[url] = loadDelaySeries(url, slices.Collect(maps.Keys(names)), now)
	}
	snapshot := &smartSnapshot{
		groups: make(map[string]*smartRanking, len(groups)),
		urls:   make(map[string]struct{}, len(wanted)),
		deps:   deps,
	}
	for url := range wanted {
		snapshot.urls[url] = struct{}{}
	}
	stats := map[[2]string]delayStats{}
	for _, item := range groups {
		ranking := &smartRanking{url: item.url, members: make(map[string]smartMember, len(item.targets))}
		items := make([]delayRanked, 0, len(item.targets))
		for _, target := range item.targets {
			key := [2]string{target.Url, target.Proxy}
			stat, ok := stats[key]
			if !ok {
				stat = seriesDelayStats(series[target.Url][target.Proxy])
				stats[key] = stat
			}
			items = append(items, delayRanked{name: target.Name, proxy: target.Proxy, stats: stat})
			ranking.members[target.Name] = smartMember{node: item.nodes[target.Name], url: target.Url, cost: math.Inf(1)}
		}
		for rank, ranked := range rankDelayStats(items) {
			member := ranking.members[ranked.name]
			member.rank = rank
			member.cost = delayRankCost(ranked.stats)
			member.median, member.swing = ranked.stats.Median, ranked.stats.Swing
			member.flaky = isFlakySeries(series[member.url][ranked.proxy], now)
			ranking.members[ranked.name] = member
		}
		snapshot.groups[item.name] = ranking
	}
	return snapshot
}

func isFlakySeries(series delaySeries, now int64) bool {
	tests, failures := 0, 0
	for _, bucket := range series.buckets {
		if bucket.hour() >= delayHourOf(now)-1 {
			tests += bucket.total()
			failures += bucket.total() - bucket.ok()
		}
	}
	return failures >= smartFlakyFailures && failures*100 >= tests*smartFlakyPercent
}

func resolveSmartMember(proxy constant.Proxy, url string, deps map[string]struct{}) (constant.Proxy, string) {
	inner := ""
	for {
		outbound, group, ok := proxyGroupOf(proxy)
		if !ok {
			break
		}
		deps[proxy.Name()] = struct{}{}
		inner = ""
		if shape, err := groupShapeOf(outbound); err == nil && shape.testUrl != nil {
			inner = *shape.testUrl
		}
		name := group.Now()
		proxy = nil
		for _, member := range group.Proxies() {
			if member.Name() == name {
				proxy = member
				break
			}
		}
		if proxy == nil {
			return nil, ""
		}
	}
	if inner != "" {
		url = inner
	}
	return proxy, delayTestURL(url)
}

func freshSmartDelays(proxy constant.Proxy, url string, since time.Time) []constant.DelayHistory {
	source, ok := proxy.(interface {
		DelayHistoryForTestUrl(url string) []constant.DelayHistory
	})
	if !ok {
		return nil
	}
	history := source.DelayHistoryForTestUrl(url)
	start := len(history)
	for start > 0 && history[start-1].Time.After(since) {
		start--
	}
	return history[start:]
}

func smartGateLimit(delays []int, level *smartLevel) int {
	if len(delays) == 0 {
		return math.MaxInt
	}
	slices.Sort(delays)
	base := delays[len(delays)/4]
	return max(int(float64(base)*level.ratio), base+level.margin)
}

func smartOverLimit(delays []constant.DelayHistory, limit int, kept, entry bool) bool {
	over := func(i int) bool {
		return delays[i].Delay == 0 || int(delays[i].Delay) > limit
	}
	n := len(delays)
	if n == 0 {
		return false
	}
	if kept {
		return over(n-1) && (n == 1 || over(n-2))
	}
	return over(n-1) || entry && n > 1 && delays[n-2].Delay > 0 && over(n-2)
}

func pickSmartNode(group, url string, proxies []constant.Proxy, current constant.Proxy) constant.Proxy {
	snapshot := smartState.snapshot.Load()
	if snapshot == nil {
		return nil
	}
	ranking := snapshot.groups[group]
	if ranking == nil || ranking.url != url {
		return nil
	}
	type candidate struct {
		proxy  constant.Proxy
		member smartMember
		delays []constant.DelayHistory
		tier   int
	}
	since := time.Unix(0, smartNetwork.changed.Load())
	candidates := make([]candidate, 0, len(proxies))
	var fresh []int
	alive := 0
	for _, proxy := range proxies {
		member, ok := ranking.members[proxy.Name()]
		if !ok || !member.alive(proxy) {
			continue
		}
		alive++
		if math.IsInf(member.cost, 1) {
			continue
		}
		delays := freshSmartDelays(proxy, url, since)
		if n := len(delays); n > 0 && delays[n-1].Delay > 0 {
			fresh = append(fresh, int(delays[n-1].Delay))
		}
		candidates = append(candidates, candidate{proxy: proxy, member: member, delays: delays})
	}
	if len(candidates) == 0 || len(candidates)*2 < alive {
		return nil
	}
	level := currentSmartLevel()
	limit := smartGateLimit(fresh, level)
	var best, kept *candidate
	for i := range candidates {
		item := &candidates[i]
		isKept := current != nil && item.proxy.Name() == current.Name()
		if smartOverLimit(item.delays, limit, isKept, level.entry) {
			continue
		}
		if !isKept && item.member.flaky {
			item.tier = 2
		} else if item.member.slow(item.delays, level, isKept) {
			item.tier = 1
		}
		if best == nil || item.tier < best.tier || item.tier == best.tier && item.member.rank < best.member.rank {
			best = item
		}
		if isKept && item.proxy.LastDelayForTestUrl(url) != math.MaxUint16 {
			kept = item
		}
	}
	if best == nil {
		return nil
	}
	if kept == nil || kept.member.cost > best.member.cost*level.tolerance {
		return best.proxy
	}
	if best.tier < kept.tier && int(kept.proxy.LastDelayForTestUrl(url))*4 > int(best.proxy.LastDelayForTestUrl(url))*5 {
		return best.proxy
	}
	return kept.proxy
}
