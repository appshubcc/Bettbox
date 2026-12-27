package main

import (
	"bytes"
	"cmp"
	"core/platform"
	"encoding/binary"
	"encoding/json"
	"hash/fnv"
	"math"
	"os"
	"path/filepath"
	"slices"
	"sort"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/bbolt"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/component/profile/cachefile"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
)

const (
	delayStoreFile          = "delay.db"
	delayStoreFlushInterval = 15 * time.Minute
	delayStoreFlushLimit    = 512
	delayStorePendingLimit  = 4096
	delayStoreHoldBack      = 15
	delayStoreGrace         = 15 * time.Second
	delayDedupWindow        = 60
	delayQuickWindow        = 5
	delayClusterGap         = 10
	delayOutageMinNodes     = 5
	delayClusterHoldLimit   = 120
	delayEpoch              = 1735689600
	delayHourSpan           = 60 * 60
	delayRetention          = 7 * 24 * delayHourSpan
	delaySweepInterval      = 24 * delayHourSpan
	delayHeaderSize         = 10
	delayMinScoreTests      = 3
	delayShrinkTests        = 3
	delayShrinkPrior        = 60
	delayHalfLife           = 12 * delayHourSpan
	delayIdleAgeRatio       = 0.1
	delayConfidentTests     = 20
	delayFirstAllowance     = 100
	delayFirstRatio         = 3
	delaySpikeRatio         = 2
	delaySpikeMargin        = 100
	delaySwingFloor         = 150
	delaySpikeScale         = 0.2
	delayRankOffset         = 100
	delayPenaltyWeight      = 0.2
	delayAvailabilityPower  = 2
)

var (
	delayMetaBucket = []byte("\x00meta")
	delayVersionKey = []byte("version")
	delaySweepKey   = []byte("sweep")
	delayVersion    = []byte{3}
)

type delayBucket uint64

func newDelayBucket(hour int64, unified bool, total, ok, spikes, median, p90 int) delayBucket {
	hour = min(max(hour, 0), 1<<19-1)
	total = min(max(total, 0), 0x3f)
	ok = min(max(ok, 0), total)
	spikes = min(max(spikes, 0), ok)
	median = min(max(median, 0), 0x1fff)
	p90 = min(max(p90, 0), 0x1fff)
	var flag uint64
	if unified {
		flag = 1
	}
	return delayBucket(uint64(hour)<<45 | flag<<44 | uint64(total)<<38 | uint64(ok)<<32 | uint64(spikes)<<26 | uint64(median)<<13 | uint64(p90))
}

func (b delayBucket) hour() int64   { return int64(b >> 45) }
func (b delayBucket) unified() bool { return (b>>44)&1 == 1 }
func (b delayBucket) total() int    { return int(b>>38) & 0x3f }
func (b delayBucket) ok() int       { return int(b>>32) & 0x3f }
func (b delayBucket) spikes() int   { return int(b>>26) & 0x3f }
func (b delayBucket) median() int   { return int(b>>13) & 0x1fff }
func (b delayBucket) p90() int      { return int(b) & 0x1fff }
func (b delayBucket) start() int64  { return delayHourStart(b.hour()) }

type delayRaw uint64

func newDelayRaw(sec int64, unified bool, delay int) delayRaw {
	sec = min(max(sec, 0), math.MaxUint32)
	delay = min(max(delay, 0), 0x7fff)
	var flag uint64
	if unified {
		flag = 1
	}
	return delayRaw(uint64(sec)<<16 | flag<<15 | uint64(delay))
}

func (r delayRaw) sec() int64    { return int64(r >> 16) }
func (r delayRaw) unified() bool { return (r>>15)&1 == 1 }
func (r delayRaw) delay() int    { return int(r) & 0x7fff }

func delayHourOf(sec int64) int64 {
	if sec < delayEpoch {
		return -1
	}
	return (sec - delayEpoch) / delayHourSpan
}

func delayHourStart(hour int64) int64 {
	return delayEpoch + hour*delayHourSpan
}

func delaySpikeLimit(median int) int {
	return max(median*delaySpikeRatio, median+delaySpikeMargin)
}

func delayTopCount(ok int) int {
	return ok - (9*ok+9)/10 + 1
}

type delaySample struct {
	scope   string
	url     string
	name    string
	sec     int64
	delay   uint16
	unified bool
}

var delayStore struct {
	mu         sync.Mutex
	flushMu    sync.RWMutex
	dbMu       sync.Mutex
	pending    []delaySample
	timer      *time.Timer
	profile    string
	network    string
	scope      string
	graceUntil time.Time
	enabled    bool
	db         *bbolt.DB
}

func delayScopeOf(profilePath string) string {
	base := filepath.Base(profilePath)
	if base == "." || base == string(filepath.Separator) {
		return ""
	}
	return strings.TrimSuffix(base, filepath.Ext(base))
}

func configureDelayStore(enable bool) {
	s := &delayStore
	s.mu.Lock()
	s.enabled = enable
	s.mu.Unlock()
	if !enable {
		resetDelayStore(false)
	}
}

func clearDelayStore() {
	resetDelayStore(true)
	clearSmartPick()
}

func resetDelayStore(remove bool) {
	s := &delayStore
	s.flushMu.Lock()
	defer s.flushMu.Unlock()
	s.mu.Lock()
	if s.timer != nil {
		s.timer.Stop()
		s.timer = nil
	}
	s.pending = nil
	s.mu.Unlock()
	s.dbMu.Lock()
	defer s.dbMu.Unlock()
	if s.db != nil {
		_ = s.db.Close()
		s.db = nil
	}
	if !remove {
		return
	}
	homeDir := constant.Path.HomeDir()
	if homeDir == "" {
		return
	}
	path := filepath.Join(homeDir, delayStoreFile)
	if info, err := os.Lstat(path); err != nil || !info.Mode().IsRegular() {
		return
	}
	if err := os.Remove(path); err != nil {
		log.Warnln("[DelayStore] remove failed: %v", err)
	}
}

func delayScopeWith(profile, network string) string {
	if profile == "" || network == "" {
		return profile
	}
	return profile + "\x00" + network
}

func delayScopeOwned(profile, name string) bool {
	return name == profile || strings.HasPrefix(name, profile+"\x00")
}

func clearDelayScope(profilePath string) {
	scope := delayScopeOf(profilePath)
	if scope == "" {
		return
	}
	owned := func(name string) bool {
		return delayScopeOwned(scope, name)
	}
	s := &delayStore
	s.flushMu.Lock()
	defer s.flushMu.Unlock()
	s.mu.Lock()
	pending := s.pending[:0]
	for _, sample := range s.pending {
		if !owned(sample.scope) {
			pending = append(pending, sample)
		}
	}
	s.pending = pending
	current := s.profile == scope
	s.mu.Unlock()
	if current {
		defer clearSmartPick()
	}
	db := openDelayDB(false)
	if db == nil {
		return
	}
	err := db.Update(func(tx *bbolt.Tx) error {
		var names [][]byte
		err := tx.ForEach(func(name []byte, _ *bbolt.Bucket) error {
			if owned(string(name)) {
				names = append(names, append([]byte(nil), name...))
			}
			return nil
		})
		if err != nil {
			return err
		}
		for _, name := range names {
			if err := tx.DeleteBucket(name); err != nil {
				return err
			}
		}
		return nil
	})
	if err != nil {
		log.Warnln("[DelayStore] clear scope failed: %v", err)
	}
}

func beginDelayReload() {
	flushDelayStore(true)
	markDelayGrace()
}

func setDelayScope(profilePath string) {
	s := &delayStore
	s.mu.Lock()
	s.profile = delayScopeOf(profilePath)
	s.scope = delayScopeWith(s.profile, s.network)
	s.graceUntil = time.Now().Add(delayStoreGrace)
	s.mu.Unlock()
}

func setDelayNetwork(network string) bool {
	s := &delayStore
	s.mu.Lock()
	defer s.mu.Unlock()
	s.network = network
	scope := delayScopeWith(s.profile, network)
	if scope == s.scope {
		return false
	}
	s.scope = scope
	return true
}

func markDelayGrace() {
	s := &delayStore
	s.mu.Lock()
	s.graceUntil = time.Now().Add(delayStoreGrace)
	s.mu.Unlock()
}

func recordDelaySample(url, name string, delay uint16, unified bool) {
	if isStaleDelay(delayKey{url: url, name: name}) {
		return
	}
	s := &delayStore
	s.mu.Lock()
	now := time.Now()
	if !s.enabled || s.scope == "" || now.Unix() < delayEpoch || (delay == 0 && now.Before(s.graceUntil)) || len(s.pending) >= delayStorePendingLimit {
		s.mu.Unlock()
		return
	}
	s.pending = append(s.pending, delaySample{
		scope:   s.scope,
		url:     url,
		name:    name,
		sec:     now.Unix(),
		delay:   delay,
		unified: unified,
	})
	count := len(s.pending)
	if s.timer == nil {
		s.timer = time.AfterFunc(delayStoreFlushInterval, func() { flushDelayStore(false) })
	}
	s.mu.Unlock()
	if count%delayStoreFlushLimit == 0 {
		go flushDelayStore(false)
	}
}

func recordFirstDelay(url, name string, elapsed time.Duration, delay uint16) {
	first := elapsed.Milliseconds() - int64(delay)
	if !adapter.UnifiedDelay.Load() || first <= int64(delay) {
		return
	}
	recordDelaySample(url, name, uint16(min(first, 0x7fff)), false)
}

func flushDelayStore(force bool) {
	s := &delayStore
	s.flushMu.Lock()
	defer s.flushMu.Unlock()
	flushDelayStoreLocked(force)
}

func flushDelayStoreLocked(force bool) {
	s := &delayStore
	now := time.Now()
	s.mu.Lock()
	if s.timer != nil {
		s.timer.Stop()
		s.timer = nil
	}
	samples := s.pending
	var keep []delaySample
	if !force {
		cut := now.Unix() - delayStoreHoldBack
		split := len(samples)
		for split > 0 && samples[split-1].sec > cut {
			split--
		}
		hold := now.Unix() - delayClusterHoldLimit
		for split > 0 && split < len(samples) && samples[split].sec-samples[split-1].sec <= delayClusterGap && samples[split-1].sec > hold {
			split--
		}
		keep = append(keep, samples[split:]...)
		samples = samples[:split]
	}
	s.pending = keep
	if len(keep) > 0 {
		interval := delayStoreFlushInterval
		if len(samples) == 0 && len(keep) >= delayStoreFlushLimit {
			interval = delayStoreHoldBack * time.Second
		}
		s.timer = time.AfterFunc(interval, func() { flushDelayStore(false) })
	}
	s.mu.Unlock()
	if len(samples) == 0 {
		return
	}
	if err := writeDelaySamples(filterDelayOutages(samples), now.Unix()); err != nil {
		log.Warnln("[DelayStore] write failed: %v", err)
	}
}

func closeDelayStore() {
	s := &delayStore
	s.flushMu.Lock()
	defer s.flushMu.Unlock()
	flushDelayStoreLocked(true)
	s.dbMu.Lock()
	defer s.dbMu.Unlock()
	if s.db != nil {
		_ = s.db.Close()
		s.db = nil
	}
}

func filterDelayOutages(samples []delaySample) []delaySample {
	result := make([]delaySample, 0, len(samples))
	start := 0
	for i := 1; i <= len(samples); i++ {
		if i < len(samples) && samples[i].sec-samples[i-1].sec <= delayClusterGap {
			continue
		}
		cluster := samples[start:i]
		start = i
		if !isDelayOutage(cluster) {
			result = append(result, cluster...)
		}
	}
	return result
}

func isDelayOutage(cluster []delaySample) bool {
	if len(cluster) < delayOutageMinNodes {
		return false
	}
	names := make(map[string]struct{}, len(cluster))
	for _, sample := range cluster {
		if sample.delay != 0 {
			return false
		}
		names[sample.name] = struct{}{}
	}
	return len(names) >= delayOutageMinNodes
}

func delayFingerprint(proxy constant.Proxy) uint64 {
	if proxy == nil {
		return 0
	}
	if _, _, ok := proxyGroupOf(proxy); ok {
		return 0
	}
	addr := proxy.Addr()
	if addr == "" {
		return 0
	}
	hash := fnv.New64a()
	_, _ = hash.Write([]byte(proxy.Type().String()))
	_, _ = hash.Write([]byte{0})
	_, _ = hash.Write([]byte(addr))
	if sum := hash.Sum64(); sum != 0 {
		return sum
	}
	return 1
}

func resolveDelayProxies(names map[string]struct{}) map[string]constant.Proxy {
	found := make(map[string]constant.Proxy, len(names))
	proxies := tunnel.Proxies()
	for name := range names {
		if proxy, ok := proxies[name]; ok {
			found[name] = proxy
		}
	}
	if len(found) == len(names) {
		return found
	}
	for _, provider := range tunnel.Providers() {
		for _, proxy := range provider.Proxies() {
			name := proxy.Name()
			if _, want := names[name]; !want {
				continue
			}
			if _, has := found[name]; !has {
				found[name] = proxy
			}
		}
	}
	return found
}

func delayStoreKey(url, name string) []byte {
	return []byte(url + "\x00" + name)
}

func decodeDelayValue(value []byte) (uint64, []delayBucket, []delayRaw) {
	if len(value) < delayHeaderSize || (len(value)-delayHeaderSize)%8 != 0 {
		return 0, nil, nil
	}
	body := value[delayHeaderSize:]
	count := int(binary.LittleEndian.Uint16(value[8:]))
	if count*8 > len(body) {
		return 0, nil, nil
	}
	buckets := make([]delayBucket, count)
	for i := range buckets {
		buckets[i] = delayBucket(binary.LittleEndian.Uint64(body[i*8:]))
	}
	raws := make([]delayRaw, len(body)/8-count)
	for i := range raws {
		raws[i] = delayRaw(binary.LittleEndian.Uint64(body[(count+i)*8:]))
	}
	return binary.LittleEndian.Uint64(value), buckets, raws
}

func storedDelayValue(bucket *bbolt.Bucket, url, name string, now int64) ([]delayBucket, []delayRaw) {
	if value := bucket.Get(delayStoreKey(url, name)); value != nil {
		_, buckets, raws := decodeDelayValue(value)
		return buckets, raws
	}
	var bestBuckets []delayBucket
	var bestRaws []delayRaw
	best := -1
	expire := now - delayRetention
	cursor := bucket.Cursor()
	for key, _ := cursor.First(); key != nil; {
		other, _, _ := strings.Cut(string(key), "\x00")
		if value := bucket.Get(delayStoreKey(other, name)); value != nil {
			_, buckets, raws := decodeDelayValue(value)
			ok := 0
			for _, item := range buckets {
				if item.start()+delayHourSpan > expire {
					ok += item.ok()
				}
			}
			for _, raw := range raws {
				if raw.sec() > expire && raw.delay() > 0 {
					ok++
				}
			}
			if ok > best {
				best, bestBuckets, bestRaws = ok, buckets, raws
			}
		}
		key, _ = cursor.Seek([]byte(other + "\x01"))
	}
	return bestBuckets, bestRaws
}

func encodeDelayValue(fingerprint uint64, buckets []delayBucket, raws []delayRaw) []byte {
	value := make([]byte, delayHeaderSize+(len(buckets)+len(raws))*8)
	binary.LittleEndian.PutUint64(value, fingerprint)
	binary.LittleEndian.PutUint16(value[8:], uint16(len(buckets)))
	offset := delayHeaderSize
	for _, bucket := range buckets {
		binary.LittleEndian.PutUint64(value[offset:], uint64(bucket))
		offset += 8
	}
	for _, raw := range raws {
		binary.LittleEndian.PutUint64(value[offset:], uint64(raw))
		offset += 8
	}
	return value
}

func sortDelayBuckets(buckets []delayBucket) {
	slices.SortStableFunc(buckets, func(a, b delayBucket) int {
		if a.hour() != b.hour() {
			return cmp.Compare(a.hour(), b.hour())
		}
		if a.unified() == b.unified() {
			return 0
		}
		if b.unified() {
			return -1
		}
		return 1
	})
}

func sortDelayRaws(raws []delayRaw) {
	slices.SortStableFunc(raws, func(a, b delayRaw) int {
		return cmp.Compare(a.sec(), b.sec())
	})
}

func summarizeDelayHour(hour int64, unified bool, raws []delayRaw) delayBucket {
	delays := make([]int, 0, len(raws))
	for _, raw := range raws {
		if delay := raw.delay(); delay > 0 {
			delays = append(delays, delay)
		}
	}
	median, p90, spikes := 0, 0, 0
	if n := len(delays); n > 0 {
		slices.Sort(delays)
		median = delays[(n-1)/2]
		p90 = delays[n-delayTopCount(n)]
	}
	if len(delays) >= 3 {
		limit := delaySpikeLimit(median)
		for _, delay := range delays {
			if delay > limit {
				spikes++
			}
		}
	}
	return newDelayBucket(hour, unified, len(raws), len(delays), spikes, median, p90)
}

func summarizeDelayRaws(raws []delayRaw) []delayBucket {
	type hourKey struct {
		hour    int64
		unified bool
	}
	groups := make(map[hourKey][]delayRaw)
	var order []hourKey
	for _, raw := range raws {
		key := hourKey{hour: delayHourOf(raw.sec()), unified: raw.unified()}
		if _, ok := groups[key]; !ok {
			order = append(order, key)
		}
		groups[key] = append(groups[key], raw)
	}
	buckets := make([]delayBucket, 0, len(order))
	for _, key := range order {
		buckets = append(buckets, summarizeDelayHour(key.hour, key.unified, groups[key]))
	}
	return buckets
}

func appendDelayRaws(buckets []delayBucket, raws []delayRaw, samples []delaySample, now int64) []delayRaw {
	expire := now - delayRetention
	summarized := int64(-1)
	tests := map[bool]int{}
	for _, bucket := range buckets {
		summarized = max(summarized, bucket.hour())
		if bucket.start()+delayHourSpan > expire {
			tests[bucket.unified()] += bucket.total()
		}
	}
	for _, raw := range raws {
		if raw.sec() > expire {
			tests[raw.unified()]++
		}
	}
	for _, sample := range samples {
		raw := newDelayRaw(sample.sec, sample.unified, int(sample.delay))
		if delayHourOf(raw.sec()) <= summarized {
			continue
		}
		window := int64(delayDedupWindow)
		if tests[raw.unified()] < delayMinScoreTests {
			window = delayQuickWindow
		}
		duplicate := false
		for i := len(raws) - 1; i >= 0; i-- {
			if raws[i].unified() == raw.unified() {
				duplicate = raw.sec()-raws[i].sec() < window
				break
			}
		}
		if !duplicate {
			raws = append(raws, raw)
			tests[raw.unified()]++
		}
	}
	return raws
}

func compactDelayValue(buckets []delayBucket, raws []delayRaw, now int64) ([]delayBucket, []delayRaw) {
	sortDelayRaws(raws)
	ready := delayHourOf(now - delayClusterHoldLimit)
	split := sort.Search(len(raws), func(i int) bool { return delayHourOf(raws[i].sec()) >= ready })
	buckets = append(buckets, summarizeDelayRaws(raws[:split])...)
	raws = raws[split:]
	sortDelayBuckets(buckets)
	expire := now - delayRetention
	buckets = slices.DeleteFunc(buckets, func(bucket delayBucket) bool { return bucket.start()+delayHourSpan <= expire })
	raws = slices.DeleteFunc(raws, func(raw delayRaw) bool { return raw.sec() <= expire })
	return buckets, raws
}

func openDelayDB(create bool) *bbolt.DB {
	s := &delayStore
	s.dbMu.Lock()
	defer s.dbMu.Unlock()
	if s.db != nil {
		return s.db
	}
	homeDir := constant.Path.HomeDir()
	if homeDir == "" {
		return nil
	}
	path := filepath.Join(homeDir, delayStoreFile)
	info, err := os.Lstat(path)
	if err == nil && !info.Mode().IsRegular() {
		return nil
	}
	if err != nil && !create {
		return nil
	}
	options := &bbolt.Options{Timeout: time.Second, NoStatistics: true, NoFreelistSync: true, FreelistType: bbolt.FreelistMapType}
	db, err := cachefile.OpenDB(path, 0o600, options)
	switch err {
	case bbolt.ErrInvalid, bbolt.ErrChecksum, bbolt.ErrVersionMismatch:
		if err = os.Remove(path); err == nil {
			if !create {
				return nil
			}
			db, err = cachefile.OpenDB(path, 0o600, options)
		}
	}
	if err == nil {
		if err = prepareDelayDB(db); err != nil {
			_ = db.Close()
		}
	}
	if err != nil {
		log.Warnln("[DelayStore] open failed: %v", err)
		return nil
	}
	s.db = db
	platform.SchedulePermissionSync()
	return db
}

func prepareDelayDB(db *bbolt.DB) error {
	return db.Update(func(tx *bbolt.Tx) error {
		if meta := tx.Bucket(delayMetaBucket); meta != nil && bytes.Equal(meta.Get(delayVersionKey), delayVersion) {
			return nil
		}
		var names [][]byte
		err := tx.ForEach(func(name []byte, _ *bbolt.Bucket) error {
			names = append(names, append([]byte(nil), name...))
			return nil
		})
		if err != nil {
			return err
		}
		for _, name := range names {
			if err := tx.DeleteBucket(name); err != nil {
				return err
			}
		}
		meta, err := tx.CreateBucket(delayMetaBucket)
		if err != nil {
			return err
		}
		return meta.Put(delayVersionKey, delayVersion)
	})
}

func writeDelaySamples(samples []delaySample, now int64) error {
	if len(samples) == 0 {
		return nil
	}
	type group struct {
		scope   string
		url     string
		name    string
		items   []delaySample
		buckets []delayBucket
		raws    []delayRaw
	}
	groups := map[string]*group{}
	order := make([]string, 0)
	names := map[string]struct{}{}
	for _, sample := range samples {
		id := sample.scope + "\x00" + sample.url + "\x00" + sample.name
		item := groups[id]
		if item == nil {
			item = &group{scope: sample.scope, url: sample.url, name: sample.name}
			groups[id] = item
			order = append(order, id)
		}
		item.items = append(item.items, sample)
		names[sample.name] = struct{}{}
	}
	proxies := resolveDelayProxies(names)
	db := openDelayDB(true)
	if db == nil {
		return nil
	}
	return db.Update(func(tx *bbolt.Tx) error {
		for _, item := range groups {
			if bucket := tx.Bucket([]byte(item.scope)); bucket != nil {
				item.buckets, item.raws = storedDelayValue(bucket, item.url, item.name, now)
			}
		}
		for _, id := range order {
			item := groups[id]
			fingerprint := delayFingerprint(proxies[item.name])
			if fingerprint == 0 {
				continue
			}
			bucket, err := tx.CreateBucketIfNotExists([]byte(item.scope))
			if err != nil {
				return err
			}
			key := delayStoreKey(item.url, item.name)
			raws := appendDelayRaws(item.buckets, item.raws, item.items, now)
			buckets, raws := compactDelayValue(item.buckets, raws, now)
			if len(buckets) == 0 && len(raws) == 0 {
				err = bucket.Delete(key)
			} else {
				err = bucket.Put(key, encodeDelayValue(fingerprint, buckets, raws))
			}
			if err != nil {
				return err
			}
		}
		return sweepDelayStore(tx, now)
	})
}

func delayValueNewest(value []byte) int64 {
	_, buckets, raws := decodeDelayValue(value)
	newest := int64(0)
	for _, bucket := range buckets {
		newest = max(newest, bucket.start()+delayHourSpan)
	}
	for _, raw := range raws {
		newest = max(newest, raw.sec())
	}
	return newest
}

func sweepDelayStore(tx *bbolt.Tx, now int64) error {
	meta, err := tx.CreateBucketIfNotExists(delayMetaBucket)
	if err != nil {
		return err
	}
	if last := meta.Get(delaySweepKey); len(last) == 8 && now-int64(binary.LittleEndian.Uint64(last)) < delaySweepInterval {
		return nil
	}
	expire := now - delayRetention
	var emptyBuckets [][]byte
	err = tx.ForEach(func(name []byte, bucket *bbolt.Bucket) error {
		if bytes.Equal(name, delayMetaBucket) {
			return nil
		}
		var expired [][]byte
		remaining := 0
		err := bucket.ForEach(func(key, value []byte) error {
			if delayValueNewest(value) <= expire {
				expired = append(expired, append([]byte(nil), key...))
				return nil
			}
			remaining++
			return nil
		})
		if err != nil {
			return err
		}
		for _, key := range expired {
			if err := bucket.Delete(key); err != nil {
				return err
			}
		}
		if remaining == 0 {
			emptyBuckets = append(emptyBuckets, append([]byte(nil), name...))
		}
		return nil
	})
	if err != nil {
		return err
	}
	for _, name := range emptyBuckets {
		if err := tx.DeleteBucket(name); err != nil {
			return err
		}
	}
	stamp := make([]byte, 8)
	binary.LittleEndian.PutUint64(stamp, uint64(now))
	return meta.Put(delaySweepKey, stamp)
}

type delaySeries struct {
	buckets []delayBucket
	current []delayRaw
	first   []delayBucket
}

func summarizeDelaySeries(buckets []delayBucket, raws []delayRaw, unified bool, now int64) delaySeries {
	var series delaySeries
	expire := now - delayRetention
	for _, bucket := range buckets {
		if bucket.unified() == unified && bucket.start()+delayHourSpan > expire {
			series.buckets = append(series.buckets, bucket)
		}
	}
	matched := make([]delayRaw, 0, len(raws))
	for _, raw := range raws {
		if raw.unified() == unified && raw.sec() > expire {
			matched = append(matched, raw)
		}
	}
	sortDelayRaws(matched)
	current := delayHourOf(now)
	for _, raw := range matched {
		if delayHourOf(raw.sec()) == current {
			series.current = append(series.current, raw)
		}
	}
	series.buckets = append(series.buckets, summarizeDelayRaws(matched)...)
	sortDelayBuckets(series.buckets)
	return series
}

func loadDelaySeries(url string, names []string, now int64) map[string]delaySeries {
	s := &delayStore
	s.flushMu.RLock()
	defer s.flushMu.RUnlock()
	s.mu.Lock()
	scope := s.scope
	var pending []delaySample
	if scope != "" && len(names) > 0 {
		pending = filterDelayOutages(s.pending)
	}
	s.mu.Unlock()
	result := make(map[string]delaySeries, len(names))
	if scope == "" || len(names) == 0 {
		return result
	}
	wanted := make(map[string]struct{}, len(names))
	for _, name := range names {
		wanted[name] = struct{}{}
	}
	recordable := make(map[string]struct{}, len(wanted))
	for name, proxy := range resolveDelayProxies(wanted) {
		if delayFingerprint(proxy) != 0 {
			recordable[name] = struct{}{}
		}
	}
	type storedValue struct {
		buckets []delayBucket
		raws    []delayRaw
	}
	stored := make(map[string]storedValue, len(recordable))
	if db := openDelayDB(false); db != nil {
		_ = db.View(func(tx *bbolt.Tx) error {
			bucket := tx.Bucket([]byte(scope))
			if bucket == nil {
				return nil
			}
			for name := range recordable {
				buckets, raws := storedDelayValue(bucket, url, name, now)
				stored[name] = storedValue{buckets: buckets, raws: raws}
			}
			return nil
		})
	}
	samples := make(map[string][]delaySample)
	for _, sample := range pending {
		if sample.scope != scope || sample.url != url {
			continue
		}
		if _, ok := recordable[sample.name]; ok {
			samples[sample.name] = append(samples[sample.name], sample)
		}
	}
	unified := adapter.UnifiedDelay.Load()
	for name := range recordable {
		value := stored[name]
		raws := appendDelayRaws(value.buckets, value.raws, samples[name], now)
		series := summarizeDelaySeries(value.buckets, raws, unified, now)
		if unified {
			series.first = summarizeDelaySeries(value.buckets, raws, false, now).buckets
		}
		if len(series.buckets) > 0 {
			result[name] = series
		}
	}
	return result
}

func delayChartPoints(series delaySeries, now int64) [][4]int64 {
	current := delayHourOf(now)
	points := make([][4]int64, 0, len(series.buckets)+len(series.current))
	for _, bucket := range series.buckets {
		if bucket.hour() >= current {
			continue
		}
		points = append(points, [4]int64{bucket.start(), int64(bucket.median()), int64(bucket.ok()), int64(bucket.total())})
	}
	for _, raw := range series.current {
		ok := int64(0)
		if raw.delay() > 0 {
			ok = 1
		}
		points = append(points, [4]int64{raw.sec(), int64(raw.delay()), ok, 1})
	}
	return points
}

type delayStats struct {
	Samples      int     `json:"samples"`
	Tests        int     `json:"tests"`
	Availability float64 `json:"availability"`
	Median       int     `json:"median"`
	Swing        int     `json:"swing"`
	SpikeRate    float64 `json:"spike-rate"`
	Score        int     `json:"score"`
	First        int     `json:"-"`
}

func clampUnit(value float64) float64 {
	return math.Max(0, math.Min(1, value))
}

type weighted struct {
	delay  int
	weight float64
}

func weightedQuantile(sorted []weighted, total, q float64) int {
	acc := 0.0
	for _, item := range sorted {
		acc += item.weight
		if acc >= total*q {
			return item.delay
		}
	}
	return sorted[len(sorted)-1].delay
}

func computeDelayStats(buckets []delayBucket) delayStats {
	stats := delayStats{Swing: -1, SpikeRate: -1, Score: -1}
	if len(buckets) == 0 {
		return stats
	}
	weights := make([]float64, len(buckets))
	newest := buckets[len(buckets)-1].hour()
	active := 0
	for i := len(buckets) - 1; i >= 0; i-- {
		hour := buckets[i].hour()
		if i < len(buckets)-1 && hour != buckets[i+1].hour() {
			active++
		}
		age := float64(active) + float64(newest-hour-int64(active))*delayIdleAgeRatio
		weights[i] = math.Pow(0.5, age*delayHourSpan/delayHalfLife)
	}
	points := make([]weighted, 0, 2*len(buckets))
	var okWeight, totalWeight float64
	alive := 0
	for i, bucket := range buckets {
		w := weights[i]
		stats.Tests += bucket.total()
		alive += bucket.ok()
		okWeight += w * float64(bucket.ok())
		totalWeight += w * float64(bucket.total())
		if ok := bucket.ok(); ok > 0 {
			top := delayTopCount(ok)
			points = append(points,
				weighted{delay: bucket.median(), weight: w * float64(ok-top)},
				weighted{delay: bucket.p90(), weight: w * float64(top)},
			)
		}
	}
	stats.Samples = len(buckets)
	if totalWeight > 0 {
		stats.Availability = okWeight / totalWeight
	}
	sort.Slice(points, func(i, j int) bool { return points[i].delay < points[j].delay })
	pointWeight := 0.0
	for _, point := range points {
		pointWeight += point.weight
	}
	if len(points) > 0 {
		stats.Median = weightedQuantile(points, pointWeight, 0.5)
	}
	if stats.Tests < delayMinScoreTests {
		return stats
	}
	if len(points) == 0 {
		stats.Score = shrinkDelayScore(0, stats.Tests)
		return stats
	}
	stats.Swing = weightedQuantile(points, pointWeight, 0.9) - stats.Median
	limit := delaySpikeLimit(stats.Median)
	var spikeWeight, aliveWeight float64
	for i, bucket := range buckets {
		ok := bucket.ok()
		spikes := 0
		switch {
		case bucket.median() > limit:
			spikes = ok
		case ok >= 3:
			spikes = bucket.spikes()
		case bucket.p90() > limit:
			spikes = 1
		}
		spikeWeight += weights[i] * float64(spikes)
		aliveWeight += weights[i] * float64(ok)
	}
	stats.SpikeRate = spikeWeight / aliveWeight
	median := float64(stats.Median)
	penalty := (clampUnit(float64(stats.Swing)/math.Max(median, delaySwingFloor)) +
		clampUnit(stats.SpikeRate/delaySpikeScale)) * math.Min(1, float64(alive)/delayConfidentTests)
	stats.Score = shrinkDelayScore(100*math.Pow(stats.Availability, delayAvailabilityPower)*(1-delayPenaltyWeight*penalty), stats.Tests)
	return stats
}

func seriesDelayStats(series delaySeries) delayStats {
	stats := computeDelayStats(series.buckets)
	if first := computeDelayStats(series.first); first.Tests >= delayMinScoreTests {
		stats.First = first.Median
	}
	return stats
}

func shrinkDelayScore(score float64, tests int) int {
	return int(math.Round((score*float64(tests) + delayShrinkPrior*delayShrinkTests) / float64(tests+delayShrinkTests)))
}

type delayRankTarget struct {
	Name  string `json:"name"`
	Proxy string `json:"proxy"`
	Url   string `json:"url"`
}

func delayRankTargets(members []delayRankTarget) []delayRankTarget {
	wanted := make(map[string]struct{}, len(members))
	for _, member := range members {
		wanted[member.Proxy] = struct{}{}
	}
	proxies := resolveDelayProxies(wanted)
	targets := make([]delayRankTarget, 0, len(members))
	for _, member := range members {
		if member.Name == "" || delayFingerprint(proxies[member.Proxy]) == 0 {
			continue
		}
		member.Url = delayTestURL(member.Url)
		targets = append(targets, member)
	}
	return targets
}

func loadDelayTargets(targets []delayRankTarget, now int64) map[string]delaySeries {
	byURL := make(map[string][]string)
	for _, target := range targets {
		byURL[target.Url] = append(byURL[target.Url], target.Proxy)
	}
	loaded := make(map[string]map[string]delaySeries, len(byURL))
	for url, names := range byURL {
		loaded[url] = loadDelaySeries(url, names, now)
	}
	result := make(map[string]delaySeries, len(targets))
	for _, target := range targets {
		result[target.Name] = loaded[target.Url][target.Proxy]
	}
	return result
}

func rankDelayTargets(targets []delayRankTarget, now int64) ([]delayRanked, []delayRanked) {
	loaded := loadDelayTargets(targets, now)
	items := make([]delayRanked, 0, len(targets))
	for _, target := range targets {
		items = append(items, delayRanked{name: target.Name, proxy: target.Proxy, stats: seriesDelayStats(loaded[target.Name])})
	}
	return items, rankDelayStats(items)
}

type delayRanked struct {
	name  string
	proxy string
	stats delayStats
}

func delayRankCost(stats delayStats) float64 {
	if stats.Score <= 0 || stats.Median <= 0 {
		return math.Inf(1)
	}
	score := float64(stats.Score) / 100
	latency := max(float64(stats.Median), float64(stats.First-delayFirstAllowance)/delayFirstRatio)
	return (latency + delayRankOffset) / (score * score)
}

func rankDelayStats(items []delayRanked) []delayRanked {
	ranked := slices.DeleteFunc(slices.Clone(items), func(item delayRanked) bool { return item.stats.Score < 0 })
	slices.SortStableFunc(ranked, func(a, b delayRanked) int {
		return cmp.Or(
			cmp.Compare(delayRankCost(a.stats), delayRankCost(b.stats)),
			cmp.Compare(b.stats.Score, a.stats.Score),
			cmp.Compare(b.stats.Availability, a.stats.Availability),
			cmp.Compare(a.stats.Median, b.stats.Median),
			strings.Compare(a.name, b.name),
		)
	})
	return ranked
}

type delayHistoryParams struct {
	Name    string            `json:"name"`
	Url     string            `json:"url"`
	Member  string            `json:"member"`
	Members []delayRankTarget `json:"members"`
}

type delayHistoryResult struct {
	Points    [][4]int64 `json:"points"`
	Stats     delayStats `json:"stats"`
	Rank      int        `json:"rank"`
	RankTotal int        `json:"rank-total"`
}

func handleGetDelayHistory(paramsString string) string {
	var params delayHistoryParams
	if err := json.Unmarshal([]byte(paramsString), &params); err != nil || params.Name == "" {
		return ""
	}
	url := delayTestURL(params.Url)
	now := time.Now().Unix()
	series := loadDelaySeries(url, []string{params.Name}, now)[params.Name]
	result := delayHistoryResult{
		Points: delayChartPoints(series, now),
		Stats:  computeDelayStats(series.buckets),
	}
	if params.Member != "" && result.Stats.Score >= 0 {
		_, ranked := rankDelayTargets(delayRankTargets(params.Members), now)
		result.RankTotal = len(ranked)
		for i, item := range ranked {
			if item.name == params.Member {
				result.Rank = i + 1
				break
			}
		}
	}
	data, err := json.Marshal(result)
	if err != nil {
		return ""
	}
	return string(data)
}

type delayRankingParams struct {
	Members []delayRankTarget `json:"members"`
}

type delayRankingItem struct {
	Name  string     `json:"name"`
	Proxy string     `json:"proxy"`
	Stats delayStats `json:"stats"`
}

func handleGetDelayRanking(paramsString string) string {
	var params delayRankingParams
	if err := json.Unmarshal([]byte(paramsString), &params); err != nil {
		return "[]"
	}
	items, ranked := rankDelayTargets(delayRankTargets(params.Members), time.Now().Unix())
	result := make([]delayRankingItem, 0, len(items))
	for _, item := range ranked {
		result = append(result, delayRankingItem{Name: item.name, Proxy: item.proxy, Stats: item.stats})
	}
	for _, item := range items {
		if item.stats.Score < 0 {
			result = append(result, delayRankingItem{Name: item.name, Proxy: item.proxy, Stats: item.stats})
		}
	}
	data, err := json.Marshal(result)
	if err != nil {
		return "[]"
	}
	return string(data)
}

type delayHistoryUsage struct {
	Size   int64 `json:"size"`
	Points int   `json:"points"`
}

func handleGetDelayHistoryUsage() string {
	s := &delayStore
	s.flushMu.RLock()
	defer s.flushMu.RUnlock()
	s.mu.Lock()
	profile := s.profile
	usage := delayHistoryUsage{}
	for _, sample := range s.pending {
		if profile != "" && delayScopeOwned(profile, sample.scope) {
			usage.Points++
		}
	}
	s.mu.Unlock()
	if homeDir := constant.Path.HomeDir(); homeDir != "" {
		if info, err := os.Lstat(filepath.Join(homeDir, delayStoreFile)); err == nil && info.Mode().IsRegular() {
			usage.Size = info.Size()
		}
	}
	if db := openDelayDB(false); db != nil && profile != "" {
		_ = db.View(func(tx *bbolt.Tx) error {
			return tx.ForEach(func(name []byte, bucket *bbolt.Bucket) error {
				if !delayScopeOwned(profile, string(name)) {
					return nil
				}
				return bucket.ForEach(func(_, value []byte) error {
					if len(value) >= delayHeaderSize {
						usage.Points += (len(value) - delayHeaderSize) / 8
					}
					return nil
				})
			})
		})
	}
	data, err := json.Marshal(usage)
	if err != nil {
		return ""
	}
	return string(data)
}
