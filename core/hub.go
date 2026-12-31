package main

import (
	"bytes"
	"context"
	"core/overlay"
	"core/platform"
	"core/profile"
	"core/state"
	"core/toolbox"
	t "core/tun"
	"encoding/json"
	"fmt"
	"net"
	"os"
	"runtime"
	"runtime/debug"
	"runtime/metrics"
	"slices"
	"sort"
	"strconv"
	"strings"
	"time"

	"sync"
	"sync/atomic"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	adapterProvider "github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/common/observable"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/common/yaml"
	"github.com/metacubex/mihomo/component/age"
	"github.com/metacubex/mihomo/component/geodata"
	"github.com/metacubex/mihomo/component/iface"
	"github.com/metacubex/mihomo/component/mmdb"
	"github.com/metacubex/mihomo/component/profile/cachefile"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/hub/route"
	"github.com/metacubex/mihomo/log"
	mihomoNtp "github.com/metacubex/mihomo/ntp/ntp"
	rulesProvider "github.com/metacubex/mihomo/rules/provider"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

var (
	isInit              = false
	externalProviders   = map[string]cp.Provider{}
	logSubscriber       observable.Subscription[log.Event]
	requestHistoryLock  sync.RWMutex
	requestHistory      []*statistic.TrackerInfo
	isStreamingRequests atomic.Bool
	logHistoryLock      sync.RWMutex
	logHistory          []logEntry
	isStreamingLogs     atomic.Bool
)

func init() {
	toolbox.Setup(toolbox.Host{
		Notify: func(kind string, data any) {
			sendMessage(Message{Type: MessageType(kind), Data: data})
		},
		State: func() (bool, *config.Config, *config.RawConfig) {
			runLock.Lock()
			defer runLock.Unlock()
			return isRunning, currentConfig, currentRawConfig
		},
		AgeLock: &profile.AgeMutex,
	})
	profile.ValidateSetup = func(params *profile.SetupParams) string {
		return handleValidateConfig(&profile.ValidateConfigParams{Setup: params})
	}
}

func handleInitClash(paramsString string) bool {
	var params = InitParams{}
	err := json.Unmarshal([]byte(paramsString), &params)
	if err != nil {
		return false
	}
	version = params.Version
	if !isInit {
		if !platform.IsAllowedHomeDir(params.HomeDir) {
			return false
		}
		constant.SetHomeDir(params.HomeDir)
		toolbox.InitTrafficStats(params.HomeDir)
		toolbox.InitKvStore(params.HomeDir)
		isInit = true
		ensureLogSubscriber()
		platform.InitPermissionGuard(params.HomeDir)
		t.StartNetworkMonitor(func() {
			log.Infoln("[APP] Default interface changed, resetting connections")
			handleResetConnections()
		}, func() {
			syncRunningTunInet6()
			checkTunForwarding()
		})
	}
	return isInit
}

func handleStartListener() bool {
	runLock.Lock()
	defer runLock.Unlock()
	isRunning = true
	adapterProvider.HoldHealthChecks(healthCheckStartHold)
	updateListeners()
	resolver.ResetConnection()
	overlay.ActivateAuto()
	blockedMixedPort = blockedPort()
	return blockedMixedPort == 0
}

func handleStopListener() bool {
	runLock.Lock()
	defer runLock.Unlock()
	isRunning = false
	stopListeners()
	closeConnections()
	renewInboundListeners()
	overlay.ResetAll(tunnel.Proxies(), tunnel.Providers())
	toolbox.FlushTrafficStats()
	flushDelayStore(true)
	return true
}

func handleGetIsInit() bool {
	return isInit
}

var forceGcMu sync.Mutex

func freeCoreMemory(purge bool) {
	tryUnloadGeoData()
	runtime.GC()
	debug.FreeOSMemory()
	if purge {
		platform.PurgeNativeMemory()
	}
}

func handleForceGc(forceFreeOSMemory, purge bool) bool {
	forceGcMu.Lock()
	defer forceGcMu.Unlock()
	log.Infoln("[APP] Request force GC, forceFreeOSMemory=%t, purge=%t", forceFreeOSMemory, purge)
	if forceFreeOSMemory {
		freeCoreMemory(purge)
	} else {
		tryUnloadGeoData()
		runtime.GC()
	}
	return true
}

func handleShutdown() bool {
	toolbox.FlushTrafficStats()
	toolbox.FlushKvStore()
	closeDelayStore()
	stopListeners()
	executor.Shutdown()
	tryUnloadGeoData()
	handleClearRequests()
	handleClearLogs()
	isStreamingRequests.Store(false)
	isStreamingLogs.Store(false)
	if logSubscriber != nil {
		log.UnSubscribe(logSubscriber)
		logSubscriber = nil
	}
	debug.FreeOSMemory()
	isInit = false
	return true
}

func handleValidateConfig(params *profile.ValidateConfigParams) string {
	if params.Setup != nil {
		prepared, err := prepareSetup(params.Setup)
		if err != nil {
			return err.Error()
		}
		if constant.DefaultTestURL() == params.Setup.TestURL && len(overlay.Proxies(prepared.cfg.Proxies, prepared.cfg.Providers)) == 0 {
			storePreparedSetup(prepared)
			return ""
		}
		overlay.CloseAll(prepared.cfg.Proxies, prepared.cfg.Providers)
		return ""
	}
	return profile.ValidateContent([]byte(params.Data), params.AgeSecretKey)
}

func handleDecryptAgeConfig(params *DecryptAgeConfigParams) string {
	profile.AgeMutex.Lock()
	defer profile.AgeMutex.Unlock()

	decrypted, err := age.DecryptBytes([]byte(params.Data), params.AgeSecretKey)
	if err != nil {
		return ""
	}
	return string(decrypted)
}

type proxiesPayload struct {
	Names  []string       `json:"names"`
	Types  []string       `json:"types"`
	Groups []groupPayload `json:"groups"`
}

type groupPayload struct {
	Name    string  `json:"name"`
	Type    string  `json:"type"`
	Now     *string `json:"now,omitempty"`
	TestUrl *string `json:"testUrl,omitempty"`
	Hidden  bool    `json:"hidden"`
	Icon    string  `json:"icon"`
	All     []int   `json:"all"`
}

type groupShape struct {
	testUrl *string
	hasNow  bool
}

var (
	groupShapeLock sync.Mutex
	groupShapes    = map[*adapter.Proxy]groupShape{}
)

func resetGroupShapes() {
	groupShapeLock.Lock()
	groupShapes = map[*adapter.Proxy]groupShape{}
	groupShapeLock.Unlock()
}

func groupShapeOf(outbound *adapter.Proxy) (groupShape, error) {
	groupShapeLock.Lock()
	defer groupShapeLock.Unlock()
	if shape, exist := groupShapes[outbound]; exist {
		return shape, nil
	}
	inner, err := outbound.ProxyAdapter.MarshalJSON()
	if err != nil {
		return groupShape{}, err
	}
	fields := struct {
		TestUrl *string `json:"testUrl"`
		Now     *string `json:"now"`
	}{}
	if err := json.Unmarshal(inner, &fields); err != nil {
		return groupShape{}, err
	}
	shape := groupShape{testUrl: fields.TestUrl, hasNow: fields.Now != nil}
	groupShapes[outbound] = shape
	return shape, nil
}

func proxyGroupOf(proxy constant.Proxy) (*adapter.Proxy, outboundgroup.ProxyGroup, bool) {
	outbound, ok := proxy.(*adapter.Proxy)
	if !ok {
		return nil, nil, false
	}
	group, ok := outbound.ProxyAdapter.(outboundgroup.ProxyGroup)
	return outbound, group, ok
}

func orderedGroupNames(proxies map[string]constant.Proxy) []string {
	seen := map[string]bool{}
	names := make([]string, 0)
	add := func(name string) {
		if seen[name] || profile.IsFrontGroup(name) {
			return
		}
		if _, _, ok := proxyGroupOf(proxies[name]); !ok {
			return
		}
		seen[name] = true
		names = append(names, name)
	}
	if _, global, ok := proxyGroupOf(proxies["GLOBAL"]); ok {
		add("GLOBAL")
		for _, member := range global.Proxies() {
			add(member.Name())
		}
	}
	rest := make([]string, 0)
	for name, proxy := range proxies {
		if seen[name] || profile.IsFrontGroup(name) {
			continue
		}
		if _, _, ok := proxyGroupOf(proxy); ok {
			rest = append(rest, name)
		}
	}
	sort.Strings(rest)
	return append(names, rest...)
}

func marshalProxies(proxies map[string]constant.Proxy) ([]byte, error) {
	return marshalProxiesAt(proxies, currentGroupsChangeSeq())
}

func marshalProxiesAt(proxies map[string]constant.Proxy, seq uint64) ([]byte, error) {
	groupNames := orderedGroupNames(proxies)
	payload := proxiesPayload{
		Names:  make([]string, 0, len(proxies)),
		Types:  make([]string, 0, len(proxies)),
		Groups: make([]groupPayload, 0, len(groupNames)),
	}
	indexes := make(map[string]int, len(proxies))
	indexOf := func(member constant.Proxy) int {
		name := member.Name()
		if index, exist := indexes[name]; exist {
			return index
		}
		if top, exist := proxies[name]; exist {
			member = top
		}
		index := len(payload.Names)
		indexes[name] = index
		payload.Names = append(payload.Names, name)
		payload.Types = append(payload.Types, member.Type().String())
		return index
	}
	nows := make(map[string]string, len(groupNames))
	for _, name := range groupNames {
		outbound, group, _ := proxyGroupOf(proxies[name])
		shape, err := groupShapeOf(outbound)
		if err != nil {
			return nil, err
		}
		members := group.Proxies()
		item := groupPayload{
			Name:    outbound.Name(),
			Type:    outbound.Type().String(),
			TestUrl: shape.testUrl,
			Hidden:  group.Hidden(),
			Icon:    group.Icon(),
			All:     make([]int, 0, len(members)),
		}
		if shape.hasNow {
			now := group.Now()
			item.Now = &now
			nows[name] = now
		}
		for _, member := range members {
			if !profile.IsFrontGroup(member.Name()) {
				item.All = append(item.All, indexOf(member))
			}
		}
		payload.Groups = append(payload.Groups, item)
	}
	data, err := json.Marshal(payload)
	if err != nil {
		return nil, err
	}
	rememberGroupNowsAt(nows, seq, true)
	return data, nil
}

func handleGetProxies() string {
	runLock.Lock()
	defer runLock.Unlock()
	if !isInit {
		return ""
	}
	seq := currentGroupsChangeSeq()
	bytes, err := marshalProxiesAt(tunnel.Proxies(), seq)
	if err != nil {
		log.Errorln("[APP] marshal proxies error: %v", err)
		return ""
	}
	return string(bytes)
}

func handleChangeProxy(data string, fn func(string string)) {
	if !isInit {
		fn("core not initialized")
		return
	}
	runLock.Lock()
	go func() {
		defer runLock.Unlock()
		var params = &ChangeProxyParams{}
		err := json.Unmarshal([]byte(data), params)
		if err != nil {
			fn(err.Error())
			return
		}
		groupName := *params.GroupName
		proxyName := *params.ProxyName
		group, ok := tunnel.Proxies()[groupName]
		if !ok {
			fn("Not found group")
			return
		}
		adapterProxy := group.(*adapter.Proxy)
		selector, ok := adapterProxy.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			fn("Group is not selectable")
			return
		}
		if proxyName == "" {
			selector.ForceSet(proxyName)
		} else {
			err = selector.Set(proxyName)
		}
		if err != nil {
			fn(err.Error())
			return
		}
		noteSmartGroup(groupName)

		fn("")
	}()
}

func getTrafficNow() (int64, int64) {
	return statistic.DefaultManager.NowTraffic(state.CurrentState.OnlyStatisticsProxy)
}

func handleGetTraffic() string {
	up, down := getTrafficNow()
	traffic := map[string]int64{
		"up":   up,
		"down": down,
	}
	data, err := json.Marshal(traffic)
	if err != nil {
		fmt.Println("Error:", err)
		return ""
	}
	return string(data)
}

func handleGetTotalTraffic() string {
	up, down := statistic.DefaultManager.TotalTraffic(state.CurrentState.OnlyStatisticsProxy)
	traffic := map[string]int64{
		"up":   up,
		"down": down,
	}
	data, err := json.Marshal(traffic)
	if err != nil {
		fmt.Println("Error:", err)
		return ""
	}
	return string(data)
}

type trafficPair struct {
	Up   int64 `json:"up"`
	Down int64 `json:"down"`
}

type trafficSnapshot struct {
	Now   trafficPair `json:"now"`
	Total trafficPair `json:"total"`
}

func handleGetTrafficSnapshot() string {
	onlyProxy := state.CurrentState.OnlyStatisticsProxy
	var snapshot trafficSnapshot
	snapshot.Total.Up, snapshot.Total.Down = statistic.DefaultManager.TotalTraffic(onlyProxy)
	snapshot.Now.Up, snapshot.Now.Down = statistic.DefaultManager.NowTraffic(onlyProxy)
	data, err := json.Marshal(snapshot)
	if err != nil {
		return ""
	}
	return string(data)
}

func handleResetTraffic() {
	statistic.DefaultManager.ResetStatistic()
}

func testProxyDelay(ctx context.Context, name, testUrl string, timeout int64) Delay {
	testUrl = delayTestURL(testUrl)
	delay := Delay{Name: name, Url: testUrl, Value: -1}
	proxy, _ := toolbox.FindProxy(name)
	if proxy == nil {
		return delay
	}
	expectedStatus, err := utils.NewUnsignedRanges[uint16]("")
	if err != nil {
		return delay
	}
	ctx, cancel := context.WithTimeout(ctx, time.Millisecond*time.Duration(timeout))
	defer cancel()
	value, err := proxy.URLTest(ctx, testUrl, expectedStatus)
	if err == nil && value != 0 {
		delay.Value = int32(value)
	}
	return delay
}

func handleAsyncTestDelay(paramsString string, fn func(string)) {
	go func() {
		asyncDelaySlots <- struct{}{}
		defer func() { <-asyncDelaySlots }()
		var params = &TestDelayParams{}
		if err := json.Unmarshal([]byte(paramsString), params); err != nil {
			fn("")
			return
		}
		testUrl := delayTestURL(params.TestUrl)
		ctx, batch := startDelayBatch([]delayTarget{{Name: params.ProxyName, Url: testUrl}})
		delay := testProxyDelay(ctx, params.ProxyName, testUrl, params.Timeout)
		finishDelayBatch(batch)
		data, _ := json.Marshal(delay)
		fn(string(data))
	}()
}

func handleCloseConnections() bool {
	runLock.Lock()
	defer runLock.Unlock()
	closeConnections()
	return true
}

func closeConnections() {
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		_ = c.Close()
		return true
	})
}

func resetConnections() {
	closeConnections()
	closeIdleOutbounds(tunnel.Proxies(), tunnel.Providers())
	resolver.ResetConnection()
}

func resolvesThrough(name, target string) bool {
	seen := map[string]bool{}
	for name != "" && !seen[name] {
		if name == target {
			return true
		}
		seen[name] = true
		proxy, ok := toolbox.FindProxy(name)
		if !ok {
			return false
		}
		if _, group, ok := proxyGroupOf(proxy); ok {
			name = group.Now()
			continue
		}
		name = proxy.ProxyInfo().DialerProxy
	}
	return false
}

func dialerSupportsUDP(name string) bool {
	seen := map[string]bool{}
	for name != "" && !seen[name] {
		seen[name] = true
		proxy, ok := toolbox.FindProxy(name)
		if !ok {
			return true
		}
		if _, group, ok := proxyGroupOf(proxy); ok {
			name = group.Now()
			continue
		}
		if !proxy.SupportUDP() {
			return false
		}
		name = proxy.ProxyInfo().DialerProxy
	}
	return true
}

func handleCheckDialerUDP(name string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	return dialerSupportsUDP(name)
}

func dialerDependents(groupName string) []string {
	seen := map[string]bool{}
	names := make([]string, 0)
	visit := func(proxy constant.Proxy) {
		name := proxy.Name()
		if seen[name] {
			return
		}
		seen[name] = true
		if _, _, ok := proxyGroupOf(proxy); ok {
			return
		}
		if dialer := proxy.ProxyInfo().DialerProxy; dialer != "" && resolvesThrough(dialer, groupName) {
			names = append(names, name)
		}
	}
	for _, proxy := range tunnel.Proxies() {
		visit(proxy)
	}
	for _, provider := range tunnel.Providers() {
		for _, proxy := range provider.Proxies() {
			visit(proxy)
		}
	}
	slices.Sort(names)
	return names
}

func handleCloseGroupConnections(groupName string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	targets := append(dialerDependents(groupName), groupName)
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		if slices.ContainsFunc(c.Info().Chain, func(name string) bool { return slices.Contains(targets, name) }) {
			_ = c.Close()
		}
		return true
	})
	return true
}

func handleResetConnections() bool {
	runLock.Lock()
	defer runLock.Unlock()
	resetConnections()
	return true
}

func handleCloseConnection(connectionId string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	c := statistic.DefaultManager.Get(connectionId)
	if c == nil {
		return false
	}
	_ = c.Close()
	return true
}

func handleGetExternalProviders() string {
	runLock.Lock()
	defer runLock.Unlock()
	if !isInit {
		return "[]"
	}
	externalProviders = getExternalProvidersRaw()
	eps := make([]ExternalProvider, 0)
	for _, p := range externalProviders {
		externalProvider, err := toExternalProvider(p)
		if err != nil {
			continue
		}
		eps = append(eps, *externalProvider)
	}
	slices.SortFunc(eps, func(a, b ExternalProvider) int {
		return strings.Compare(a.Name, b.Name)
	})
	data, err := json.Marshal(eps)
	if err != nil {
		return ""
	}
	return string(data)
}

func handleGetExternalProvider(externalProviderName string) string {
	runLock.Lock()
	defer runLock.Unlock()
	externalProvider, exist := externalProviders[externalProviderName]
	if !exist {
		return ""
	}
	e, err := toExternalProvider(externalProvider)
	if err != nil {
		return ""
	}
	data, err := json.Marshal(e)
	if err != nil {
		return ""
	}
	return string(data)
}

func handleUpdateGeoData(geoType string, geoName string, fn func(value string)) {
	go func() {
		path := constant.Path.Resolve(geoName)
		switch geoType {
		case "MMDB":
			err := updateMMDBWithPath(path)
			if err != nil {
				fn(err.Error())
				return
			}
		case "ASN":
			err := updateASNWithPath(path)
			if err != nil {
				fn(err.Error())
				return
			}
		case "GeoSite":
			err := updateGeoSiteWithPath(path)
			if err != nil {
				fn(err.Error())
				return
			}
			geodata.ClearGeoSiteCache()
		}
		fn("")
	}()
}

func handleUpdateExternalProvider(providerName string, fn func(value string)) {
	go func() {
		externalProvider, exist := externalProviders[providerName]
		if !exist {
			fn("external provider is not exist")
			return
		}
		err := externalProvider.Update()
		if err != nil {
			fn(err.Error())
			return
		}
		fn("")
	}()
}

func handleSideLoadExternalProvider(providerName string, data []byte, fn func(value string)) {
	go func() {
		runLock.Lock()
		defer runLock.Unlock()
		externalProvider, exist := externalProviders[providerName]
		if !exist {
			fn("external provider is not exist")
			return
		}
		err := sideUpdateExternalProvider(externalProvider, data)
		if err != nil {
			fn(err.Error())
			return
		}
		fn("")
	}()
}

func handleParseExternalProviderContent(providerName string, fn func(value string)) {
	go func() {
		runLock.Lock()
		p, exist := getExternalProvidersRaw()[providerName]
		rawConfig := currentRawConfig
		runLock.Unlock()

		if !exist {
			fn("external provider does not exist")
			return
		}

		if p.VehicleType() == cp.Inline {
			buf, err := marshalInlineProviderContent(rawConfig, providerName)
			if err != nil {
				fn(err.Error())
				return
			}
			fn(string(buf))
			return
		}

		ep, err := toExternalProvider(p)
		if err != nil || ep.Path == "" {
			fn("provider path is empty")
			return
		}

		buf, err := os.ReadFile(ep.Path)
		if err != nil {
			fn(fmt.Sprintf("read file error: %v", err))
			return
		}

		if rp, ok := p.(cp.RuleProvider); ok {
			var out bytes.Buffer
			if err := rulesProvider.ConvertToMrs(buf, rp.Behavior(), cp.MrsRule, &out); err == nil {
				fn(out.String())
				return
			}
		}

		fn(string(buf))
	}()
}

func marshalInlineProviderContent(rawConfig *config.RawConfig, providerName string) ([]byte, error) {
	if rawConfig == nil {
		return nil, fmt.Errorf("provider content is empty")
	}

	rawProvider, exist := rawConfig.ProxyProvider[providerName]
	if !exist {
		return nil, fmt.Errorf("provider content is empty")
	}
	payload, exist := rawProvider["payload"]
	if !exist {
		return nil, fmt.Errorf("provider content is empty")
	}

	return yaml.Marshal(map[string]any{"proxies": payload})
}

const maxLogHistory = 1024

type logEntry struct {
	log.Event
	Time int64 `json:"time"`
}

func recordLogHistory(entry logEntry) {
	logHistoryLock.Lock()
	defer logHistoryLock.Unlock()
	if len(logHistory) >= maxLogHistory {
		logHistory[0] = logEntry{}
		logHistory = logHistory[1:]
	}
	logHistory = append(logHistory, entry)
}

const tunErrorPrefix = "Start TUN listening error: "

func ensureLogSubscriber() {
	if logSubscriber != nil {
		return
	}
	logSubscriber = log.Subscribe()
	pending := make(chan logEntry, 256)
	go func() {
		for entry := range pending {
			sendMessage(Message{Type: LogMessage, Data: entry})
		}
	}()
	go func() {
		defer close(pending)
		for logData := range logSubscriber {
			if reason, ok := strings.CutPrefix(logData.Payload, tunErrorPrefix); ok {
				go sendMessage(Message{Type: TunFailedMessage, Data: reason})
			}
			if logData.LogLevel < log.Level() {
				continue
			}
			entry := logEntry{Event: logData, Time: time.Now().UnixMilli()}
			recordLogHistory(entry)
			if !isStreamingLogs.Load() {
				if logData.LogLevel != log.ERROR || !isPushForeground() {
					continue
				}
			}
			select {
			case pending <- entry:
			default:
			}
		}
	}()
}

func handleStartLog() {
	ensureLogSubscriber()
	isStreamingLogs.Store(true)
}

func handleStopLog() {
	isStreamingLogs.Store(false)
}

func handleGetLogs() string {
	logHistoryLock.RLock()
	defer logHistoryLock.RUnlock()
	if len(logHistory) == 0 {
		return "[]"
	}
	data, err := json.Marshal(logHistory)
	if err != nil {
		return "[]"
	}
	return string(data)
}

func handleClearLogs() bool {
	logHistoryLock.Lock()
	defer logHistoryLock.Unlock()
	logHistory = nil
	return true
}

func handleGetCountryCode(ip string, fn func(value string)) {
	go func() {
		runLock.Lock()
		defer runLock.Unlock()
		codes := mmdb.LookupCode(net.ParseIP(ip))
		if len(codes) == 0 {
			fn("")
			return
		}
		fn(codes[0])
	}()
}

func handleGetMemory(fn func(value string)) {
	go func() {
		samples := []metrics.Sample{
			{Name: "/memory/classes/heap/objects:bytes"},
			{Name: "/memory/classes/heap/unused:bytes"},
			{Name: "/memory/classes/heap/free:bytes"},
			{Name: "/memory/classes/heap/stacks:bytes"},
		}
		metrics.Read(samples)
		var mem uint64
		for _, sample := range samples {
			if sample.Value.Kind() == metrics.KindUint64 {
				mem += sample.Value.Uint64()
			}
		}
		fn(strconv.FormatUint(mem, 10))
	}()
}

type interfaceInfo struct {
	Name      string   `json:"name"`
	Addresses []string `json:"addresses"`
}

func handleGetInterfaces() string {
	iface.FlushCache()
	ifaces, err := iface.Interfaces()
	if err != nil {
		return "[]"
	}
	tunDevice := ""
	if currentConfig != nil {
		tunDevice = currentConfig.General.Tun.Device
	}
	result := make([]interfaceInfo, 0, len(ifaces))
	for name, item := range ifaces {
		if name == tunDevice ||
			item.Flags&net.FlagUp == 0 ||
			item.Flags&(net.FlagLoopback|net.FlagPointToPoint) != 0 {
			continue
		}
		addresses := make([]string, 0, len(item.Addresses))
		for _, prefix := range item.Addresses {
			if addr := prefix.Addr(); addr.IsGlobalUnicast() || addr.IsPrivate() {
				addresses = append(addresses, addr.String())
			}
		}
		if len(addresses) == 0 {
			continue
		}
		result = append(result, interfaceInfo{Name: name, Addresses: addresses})
	}
	sort.Slice(result, func(i, j int) bool { return result[i].Name < result[j].Name })
	data, err := json.Marshal(result)
	if err != nil {
		return "[]"
	}
	return string(data)
}

func handleGetCoreStatus(fn func(value string)) {
	go func() {
		var m runtime.MemStats
		runtime.ReadMemStats(&m)
		var retainedIdle uint64
		if m.HeapIdle > m.HeapReleased {
			retainedIdle = m.HeapIdle - m.HeapReleased
		}
		inUse := m.HeapInuse + m.StackInuse
		physical := inUse + retainedIdle

		var proxyGroupsCount int
		proxyNames := make(map[string]struct{})
		for _, p := range tunnel.Proxies() {
			if p == nil {
				continue
			}
			if _, ok := p.Adapter().(outboundgroup.ProxyGroup); ok {
				proxyGroupsCount++
				continue
			}
			switch p.Type() {
			case constant.Direct, constant.Reject, constant.RejectDrop, constant.Compatible, constant.Pass, constant.PassRule, constant.Rematch, constant.Dns:
				continue
			default:
				proxyNames[p.Name()] = struct{}{}
			}
		}

		for name, pr := range tunnel.Providers() {
			if pr == nil || name == "default" || pr.VehicleType() == cp.Compatible {
				continue
			}
			for _, p := range pr.Proxies() {
				if p != nil {
					proxyNames[p.Name()] = struct{}{}
				}
			}
		}

		var ruleProvidersCount int
		var proxyProvidersCount int
		if currentRawConfig != nil {
			ruleProvidersCount = len(currentRawConfig.RuleProvider)
			proxyProvidersCount = len(currentRawConfig.ProxyProvider)
		} else {
			for name, pr := range tunnel.Providers() {
				if pr == nil || name == "default" || pr.VehicleType() == cp.Compatible {
					continue
				}
				proxyProvidersCount++
			}
			ruleProvidersCount = len(tunnel.RuleProviders())
		}

		hasMMDB, hasSite, hasASN := checkActiveGeoUsage()

		var geodatas []string
		if hasMMDB {
			geodatas = append(geodatas, "MMDB")
		}
		if hasSite {
			geodatas = append(geodatas, "Site")
		}
		if hasASN {
			geodatas = append(geodatas, "ASN")
		}

		geodataUse := "None"
		if len(geodatas) > 0 {
			geodataUse = strings.Join(geodatas, ", ")
		}

		status := map[string]any{
			"physical":        physical,
			"in-use":          inUse,
			"reclaimable":     retainedIdle,
			"goroutines":      runtime.NumGoroutine(),
			"heap-objects":    m.HeapObjects,
			"last-gc":         m.LastGC / 1000000,
			"rules":           len(tunnel.Rules()),
			"proxies":         len(proxyNames),
			"proxy-groups":    proxyGroupsCount,
			"rule-providers":  ruleProvidersCount,
			"proxy-providers": proxyProvidersCount,
			"geodata-use":     geodataUse,
		}
		bytes, _ := json.Marshal(status)
		fn(string(bytes))
	}()
}

func handleGetMode() string {
	if !isInit {
		return ""
	}
	return tunnel.Mode().String()
}

var setStateMu sync.Mutex

func handleSetState(params string) {
	setStateMu.Lock()
	defer setStateMu.Unlock()
	_ = json.Unmarshal([]byte(params), state.CurrentState)
	tunnel.SetBlockQUIC(
		state.CurrentState.VpnProps.DisableQuic,
		state.CurrentState.VpnProps.DisableQuicBypassDirect,
	)
	toolbox.ConfigureTrafficStats(
		state.CurrentState.TrafficStats,
		state.CurrentState.CurrentProfileName,
	)
	configureDelayStore(state.CurrentState.DelayHistory)
	configureSmartNetwork(state.CurrentState.SmartNetwork, state.CurrentState.NetworkKey)
	configureSmartSensitivity(state.CurrentState.SmartSensitivity)
	configureSmartPick(state.CurrentState.SmartPick)
}

func handleFlushFakeIP() bool {
	if !isInit {
		return false
	}
	err := resolver.FlushFakeIP()
	if err != nil {
		log.Errorln("[APP] Flush FakeIP error: %v", err)
		return false
	}
	log.Infoln("[APP] FakeIP pool flushed")
	return true
}

func handleFlushDnsCache() {
	resolver.ClearCache()
	log.Infoln("[APP] DNS cache flushed")
}

func handleCrash() {
	panic("handle invoke crash")
}

func handleUpdateConfig(bytes []byte) string {
	var params = &UpdateParams{}
	err := json.Unmarshal(bytes, params)
	if err != nil {
		return err.Error()
	}
	updateConfig(params)
	return ""
}

func handleSetupConfig(bytes []byte) *SetupResult {
	var params = profile.DefaultSetupParams()
	err := profile.UnmarshalJSON(bytes, params)
	if err != nil {
		log.Errorln("unmarshalRawConfig error %v", err)
		return &SetupResult{Message: err.Error()}
	}
	global, err := setupConfig(params)
	if err != nil {
		return &SetupResult{Message: err.Error()}
	}
	suspendModeLock.Lock()
	switch currentSuspendMode {
	case 1:
		clearSuspendedHealthChecks()
		clearSuspendedWireGuard()
		enterSuspend()
	case 2:
		clearSuspendedHealthChecks()
		enterDozeSuspend()
	}
	suspendModeLock.Unlock()
	return &SetupResult{Global: global}
}

var (
	currentSuspendMode = 0
	suspendModeLock    sync.Mutex
)

func enterSuspend() {
	markDelayGrace()
	go flushDelayStore(true)
	tunnel.OnSuspend()
	pauseHealthChecks()
	pauseWireGuard()

	mihomoNtp.ReCreateNTPService("", 0, "", nil, false)

	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		_ = c.Close()
		return true
	})
	overlay.ResetAll(tunnel.Proxies(), tunnel.Providers())
	closeIdleOutbounds(tunnel.Proxies(), tunnel.Providers())
	cachefile.FlushPendingFakeIP()

	freeCoreMemory(true)
}

func enterDozeSuspend() {
	markDelayGrace()
	go flushDelayStore(true)
	pauseHealthChecks()
	closeIdleOutbounds(tunnel.Proxies(), tunnel.Providers())
	cachefile.FlushPendingFakeIP()
	toolbox.SuspendTrafficStats(true)
	freeCoreMemory(true)
}

func handleSuspend(mode int) bool {
	if !isInit {
		return false
	}
	suspendModeLock.Lock()
	defer suspendModeLock.Unlock()

	switch mode {
	case 1:
		if currentSuspendMode == 1 {
			return true
		}
		log.Infoln("[APP] Suspend mode enabled")
		enterSuspend()
		currentSuspendMode = 1

	case 2:
		if currentSuspendMode == 1 || currentSuspendMode == 2 {
			return true
		}
		log.Infoln("[APP] Doze suspend mode enabled")
		enterDozeSuspend()
		currentSuspendMode = 2

	case 0:
		if currentSuspendMode == 0 {
			return true
		}
		log.Infoln("[APP] Resume from suspend")
		markDelayGrace()
		prevMode := currentSuspendMode
		currentSuspendMode = 0
		toolbox.SuspendTrafficStats(false)

		if prevMode == 1 {
			tunnel.OnRunning()
			resumeHealthChecks()
			resumeWireGuard()
			overlay.ActivateAuto()

			runLock.Lock()
			cfg := currentConfig
			runLock.Unlock()
			if cfg != nil && cfg.NTP != nil && cfg.NTP.Enable {
				c := cfg.NTP
				mihomoNtp.ReCreateNTPService(
					net.JoinHostPort(c.Server, strconv.Itoa(c.Port)),
					time.Duration(c.Interval),
					c.DialerProxy,
					tunnel.Tunnel,
					c.WriteToSystem,
				)
			}
		} else if prevMode == 2 {
			resumeHealthChecks()
		}

	default:
		return false
	}
	return true
}

func init() {
	route.SetEmbedMode(true)
	adapter.UrlTestHook = func(url string, name string, delay uint16, first time.Duration) {
		value := int32(-1)
		if delay != 0 {
			value = int32(delay)
		}
		pushDelay(Delay{Url: url, Name: name, Value: value})
		recordDelaySample(url, name, delay, adapter.UnifiedDelay.Load())
		recordFirstDelay(url, name, delay, first)
		noteSmartSample(url)
	}
	route.SwitchProxiesCallback = func(group string, _ string) {
		notifyGroupsChanged(true)
		noteSmartGroup(group)
	}
	route.StateChangedCallback = func() {
		notifyGroupsChanged(true)
	}
	adapterProvider.OnProxiesUpdated = func(string) {
		notifyGroupsChanged(false)
		scheduleSmartPick()
	}
	statistic.DefaultRequestNotify = func(c statistic.Tracker) {
		info := c.Info()
		toolbox.ObserveSpeedTestTracker(info)
		toolbox.ObserveTrafficTracker(info)
		recordRequestHistory(info)
		if !isStreamingRequests.Load() {
			return
		}
		sendRequestMessage(info)
	}
}

const maxRequestHistory = 1024

func recordRequestHistory(info *statistic.TrackerInfo) {
	requestHistoryLock.Lock()
	defer requestHistoryLock.Unlock()
	if len(requestHistory) >= maxRequestHistory {
		requestHistory[0] = nil
		requestHistory = requestHistory[1:]
	}
	requestHistory = append(requestHistory, info)
}

func handleGetRequests() string {
	requestHistoryLock.RLock()
	defer requestHistoryLock.RUnlock()
	if len(requestHistory) == 0 {
		return "[]"
	}
	data, err := json.Marshal(requestHistory)
	if err != nil {
		return "[]"
	}
	return string(data)
}

func handleStartTrackRequests() bool {
	isStreamingRequests.Store(true)
	return true
}

func handleStopTrackRequests() bool {
	isStreamingRequests.Store(false)
	return true
}

func handleClearRequests() bool {
	requestHistoryLock.Lock()
	defer requestHistoryLock.Unlock()
	requestHistory = nil
	return true
}
