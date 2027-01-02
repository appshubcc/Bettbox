package main

import (
	"core/overlay"
	"core/platform"
	"core/profile"
	t "core/tun"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"maps"
	"net/netip"
	"os"
	"runtime"
	"runtime/debug"
	"slices"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/geodata"
	"github.com/metacubex/mihomo/component/mmdb"
	"github.com/metacubex/mihomo/component/profile/cachefile"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/hub/route"
	"github.com/metacubex/mihomo/listener"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/log"
	rp "github.com/metacubex/mihomo/rules/provider"
	"github.com/metacubex/mihomo/tunnel"
)

const healthCheckStartHold = 5 * time.Second

var (
	currentConfig    *config.Config
	currentTunInet6  []netip.Prefix
	currentRawConfig *config.RawConfig
	version          = 0
	isRunning        = false
	blockedMixedPort int
	runLock          sync.Mutex
	asyncDelaySlots  = make(chan struct{}, 50)
)

func getExternalProvidersRaw() map[string]cp.Provider {
	eps := make(map[string]cp.Provider)
	for n, p := range tunnel.Providers() {
		eps[n] = p
	}
	for n, p := range tunnel.RuleProviders() {
		eps[n] = p
	}
	return eps
}

func toExternalProvider(p cp.Provider) (*ExternalProvider, error) {
	switch p := p.(type) {
	case *provider.ProxySetProvider:
		return &ExternalProvider{
			Name:             p.Name(),
			Type:             p.Type().String(),
			VehicleType:      p.VehicleType().String(),
			Count:            p.Count(),
			UpdateAt:         p.UpdatedAt(),
			Path:             p.Vehicle().Path(),
			SubscriptionInfo: p.GetSubscriptionInfo(),
		}, nil
	case *provider.InlineProvider:
		return &ExternalProvider{
			Name:             p.Name(),
			Type:             p.Type().String(),
			VehicleType:      p.VehicleType().String(),
			Count:            p.Count(),
			UpdateAt:         time.Now(),
			Path:             "",
			SubscriptionInfo: nil,
		}, nil
	case *rp.RuleSetProvider:
		return &ExternalProvider{
			Name:        p.Name(),
			Type:        p.Type().String(),
			VehicleType: p.VehicleType().String(),
			Count:       p.Count(),
			UpdateAt:    p.UpdatedAt(),
			Path:        p.Vehicle().Path(),
		}, nil
	default:
		return nil, errors.New("not external provider")
	}
}

func sideUpdateExternalProvider(p cp.Provider, bytes []byte) error {
	switch p := p.(type) {
	case *provider.ProxySetProvider:
		_, _, err := p.SideUpdate(bytes)
		return err
	case *provider.InlineProvider:
		return nil
	case *rp.RuleSetProvider:
		_, _, err := p.SideUpdate(bytes)
		return err
	default:
		return errors.New("not external provider")
	}
}

func renewInboundListeners() {
	if currentConfig == nil || currentRawConfig == nil || len(currentConfig.Listeners) == 0 {
		return
	}
	listeners := make(map[string]constant.InboundListener, len(currentRawConfig.Listeners))
	for _, mapping := range currentRawConfig.Listeners {
		inbound, err := listener.ParseListener(mapping)
		if err != nil {
			log.Warnln("[APP] renew listener failed: %v", err)
			continue
		}
		listeners[inbound.Name()] = inbound
	}
	currentConfig.Listeners = listeners
}

func updateListeners() {
	if !isRunning {
		return
	}
	if currentConfig == nil {
		return
	}
	listeners := currentConfig.Listeners
	general := currentConfig.General
	listener.PatchInboundListeners(listeners, tunnel.Tunnel, true)
	listener.PatchTunnel(currentConfig.Tunnels, tunnel.Tunnel)
	listener.SetAllowLan(general.AllowLan)
	inbound.SetSkipAuthPrefixes(general.SkipAuthPrefixes)
	inbound.SetAllowedIPs(general.LanAllowedIPs)
	inbound.SetDisAllowedIPs(general.LanDisAllowedIPs)
	listener.SetBindAddress(general.BindAddress)
	listener.ReCreateHTTP(general.Port, tunnel.Tunnel)
	listener.ReCreateSocks(general.SocksPort, tunnel.Tunnel)
	listener.ReCreateRedir(general.RedirPort, tunnel.Tunnel)
	listener.ReCreateTProxy(general.TProxyPort, tunnel.Tunnel)
	listener.ReCreateMixed(general.MixedPort, tunnel.Tunnel)
	listener.ReCreateShadowSocks(general.ShadowSocksConfig, tunnel.Tunnel)
	listener.ReCreateVmess(general.VmessConfig, tunnel.Tunnel)
	listener.ReCreateTuic(general.TuicServer, tunnel.Tunnel)
	if runtime.GOOS != "android" {
		if general.Tun.Enable {
			t.SyncInet6(currentConfig, currentTunInet6)
		}
		listener.ReCreateTun(general.Tun, tunnel.Tunnel)
	}
}

func mixedPortReady() bool {
	return currentConfig == nil || currentConfig.General.MixedPort == 0 || listener.GetPorts().MixedPort != 0
}

func blockedPort() int {
	if mixedPortReady() {
		return 0
	}
	return currentConfig.General.MixedPort
}

func notifyMixedPort() {
	if !isRunning {
		return
	}
	port := blockedPort()
	if port == blockedMixedPort {
		return
	}
	blockedMixedPort = port
	sendMessage(Message{Type: MixedPortMessage, Data: port})
}

func syncRunningTunInet6() {
	runLock.Lock()
	defer runLock.Unlock()
	if !isRunning || currentConfig == nil || !currentConfig.General.Tun.Enable {
		return
	}
	if currentConfig.General.Interface == "" && !t.HasDefaultInterface() {
		return
	}
	if !t.SyncInet6(currentConfig, currentTunInet6) {
		return
	}
	if len(currentConfig.General.Tun.Inet6Address) > 0 {
		log.Infoln("[APP] Outbound IPv6 became available, recreating TUN")
	} else {
		log.Infoln("[APP] Outbound IPv6 became unavailable, recreating TUN")
	}
	listener.ReCreateTun(currentConfig.General.Tun, tunnel.Tunnel)
}

func checkTunForwarding() {
	runLock.Lock()
	active := isRunning && currentConfig != nil && currentConfig.General.Tun.Enable && currentConfig.General.Tun.AutoRoute
	var interfaceName string
	if active {
		interfaceName = currentConfig.General.Interface
	}
	runLock.Unlock()
	if name := t.CheckForwarding(active, interfaceName); name != "" {
		sendMessage(Message{Type: TunForwardingMessage, Data: name})
	}
}

func stopListeners() {
	listener.ReCreateHTTP(0, nil)
	listener.ReCreateSocks(0, nil)
	listener.ReCreateRedir(0, nil)
	listener.ReCreateTProxy(0, nil)
	listener.ReCreateMixed(0, nil)
	listener.ReCreateShadowSocks("", nil)
	listener.ReCreateVmess("", nil)
	listener.ReCreateTuic(LC.TuicServer{}, nil)
	listener.ReCreateTun(LC.Tun{}, nil)
	listener.PatchTunnel(nil, nil)
	listener.PatchInboundListeners(map[string]constant.InboundListener{}, nil, true)
}

func clearRestoredURLTestPicks() {
	mapping := cachefile.Cache().SelectedMap()
	for name, proxy := range tunnel.Proxies() {
		outbound, ok := proxy.(*adapter.Proxy)
		if !ok || outbound.Type() != constant.URLTest {
			continue
		}
		selector, ok := outbound.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			continue
		}
		if mapping != nil {
			if selected, exist := mapping[name]; exist && selected != "" {
				cachefile.Cache().SetSelected(name, "")
			}
		}
		selector.ForceSet("")
	}
}

func resolveSelected(proxies map[string]constant.Proxy, mapping map[string]string) map[string]string {
	resolved := maps.Clone(mapping)
	for name, selected := range mapping {
		_, group, ok := proxyGroupOf(proxies[name])
		if !ok || group.Type() != constant.Selector {
			continue
		}
		if slices.ContainsFunc(group.Providers(), func(provider cp.ProxyProvider) bool {
			return provider.VehicleType() != cp.Compatible
		}) {
			continue
		}
		if !slices.ContainsFunc(group.Proxies(), func(proxy constant.Proxy) bool {
			return proxy.Name() == selected
		}) {
			resolved[name] = group.Now()
		}
	}
	return resolved
}

func patchSelectGroup(proxies map[string]constant.Proxy, mapping map[string]string) {
	for name, proxy := range proxies {
		outbound, ok := proxy.(*adapter.Proxy)
		if !ok {
			continue
		}

		selector, ok := outbound.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			continue
		}

		selected, exist := mapping[name]
		if !exist {
			continue
		}

		selector.ForceSet(selected)
	}
}

func updateConfig(params *UpdateParams) {
	runLock.Lock()
	defer runLock.Unlock()
	if currentConfig == nil {
		log.Infoln("[APP] updateConfig called before setupConfig")
		return
	}
	general := currentConfig.General
	wasDebug := general.LogLevel == log.DEBUG
	if params.MixedPort != nil {
		general.MixedPort = *params.MixedPort
	}
	if params.AllowLan != nil {
		general.AllowLan = *params.AllowLan
	}
	if params.Sniffing != nil {
		general.Sniffing = *params.Sniffing
		tunnel.SetSniffing(general.Sniffing)
	}
	if params.FindProcessMode != nil {
		general.FindProcessMode = *params.FindProcessMode
		tunnel.SetFindProcessMode(general.FindProcessMode)
	}
	if params.TCPConcurrent != nil {
		general.TCPConcurrent = *params.TCPConcurrent
		dialer.SetTcpConcurrent(general.TCPConcurrent)
	}
	if params.Interface != nil {
		general.Interface = *params.Interface
		dialer.DefaultInterface.Store(general.Interface)
	}
	if params.UnifiedDelay != nil {
		changed := general.UnifiedDelay != *params.UnifiedDelay
		general.UnifiedDelay = *params.UnifiedDelay
		adapter.UnifiedDelay.Store(general.UnifiedDelay)
		if changed {
			scheduleSmartPick()
		}
	}
	if params.Mode != nil {
		general.Mode = *params.Mode
		tunnel.SetMode(general.Mode)
	}
	if params.LogLevel != nil {
		general.LogLevel = *params.LogLevel
		log.SetLevel(general.LogLevel)
	}
	if params.IPv6 != nil {
		general.IPv6 = *params.IPv6
		resolver.DisableIPv6 = !general.IPv6
	}
	if params.ExternalController != nil {
		currentConfig.Controller.ExternalController = *params.ExternalController
	}

	isDebug := general.LogLevel == log.DEBUG
	needRecreateServer := params.ExternalController != nil ||
		(params.LogLevel != nil && isDebug != wasDebug)

	if needRecreateServer {
		route.ReCreateServer(&route.Config{
			Addr:           currentConfig.Controller.ExternalController,
			TLSAddr:        currentConfig.Controller.ExternalControllerTLS,
			UnixAddr:       currentConfig.Controller.ExternalControllerUnix,
			PipeAddr:       currentConfig.Controller.ExternalControllerPipe,
			Secret:         currentConfig.Controller.Secret,
			Certificate:    currentConfig.TLS.Certificate,
			PrivateKey:     currentConfig.TLS.PrivateKey,
			ClientAuthType: currentConfig.TLS.ClientAuthType,
			ClientAuthCert: currentConfig.TLS.ClientAuthCert,
			EchKey:         currentConfig.TLS.EchKey,
			DohServer:      currentConfig.Controller.ExternalDohServer,
			IsDebug:        isDebug,
			Cors: route.Cors{
				AllowOrigins:        currentConfig.Controller.Cors.AllowOrigins,
				AllowPrivateNetwork: currentConfig.Controller.Cors.AllowPrivateNetwork,
			},
		})
	}

	if params.Tun != nil {
		general.Tun.Enable = params.Tun.Enable
		general.Tun.AutoRoute = *params.Tun.AutoRoute
		if params.Tun.AutoRedirect != nil {
			general.Tun.AutoRedirect = *params.Tun.AutoRedirect
		}
		general.Tun.Device = *params.Tun.Device
		general.Tun.RouteAddress = *params.Tun.RouteAddress
		if params.Tun.RouteExcludeAddress != nil {
			general.Tun.RouteExcludeAddress = *params.Tun.RouteExcludeAddress
		}
		if params.Tun.StrictRoute != nil {
			general.Tun.StrictRoute = *params.Tun.StrictRoute
		}
		if params.Tun.DNSMode != nil {
			general.Tun.DNSMode = *params.Tun.DNSMode
		}
		general.Tun.DNSHijack = *params.Tun.DNSHijack
		general.Tun.Stack = *params.Tun.Stack
		general.Tun.DisableICMPForwarding = *params.Tun.DisableICMPForwarding
		t.RouteFakeIP(currentConfig)
	}

	updateListeners()
	notifyMixedPort()
}

var geoDataLock sync.Mutex

func checkActiveGeoUsage() (hasMMDB, hasSite, hasASN bool) {
	for _, r := range tunnel.Rules() {
		if r == nil {
			continue
		}
		switch r.RuleType() {
		case constant.GEOIP, constant.SrcGEOIP:
			hasMMDB = true
		case constant.GEOSITE:
			hasSite = true
		case constant.IPASN, constant.SrcIPASN:
			hasASN = true
		case constant.AND, constant.OR, constant.NOT, constant.SubRules:
			payload := strings.ToUpper(r.Payload())
			if strings.Contains(payload, "(GEOIP,") || strings.Contains(payload, "(SRCGEOIP,") {
				hasMMDB = true
			}
			if strings.Contains(payload, "(GEOSITE,") {
				hasSite = true
			}
			if strings.Contains(payload, "(IPASN,") || strings.Contains(payload, "(SRCIPASN,") {
				hasASN = true
			}
		}
		if hasMMDB && hasSite && hasASN {
			return
		}
	}

	if currentRawConfig != nil {
		if !hasSite && currentRawConfig.DNS.Enable && currentRawConfig.DNS.NameServerPolicy != nil {
			for pair := currentRawConfig.DNS.NameServerPolicy.Oldest(); pair != nil; pair = pair.Next() {
				if strings.HasPrefix(strings.ToLower(pair.Key), "geosite:") {
					hasSite = true
					break
				}
			}
		}
		if !hasMMDB && currentRawConfig.DNS.Enable && len(currentRawConfig.DNS.Fallback) > 0 && currentRawConfig.DNS.FallbackFilter.GeoIP {
			hasMMDB = true
		}
		if !hasSite && currentRawConfig.DNS.Enable && len(currentRawConfig.DNS.Fallback) > 0 && len(currentRawConfig.DNS.FallbackFilter.GeoSite) > 0 {
			hasSite = true
		}
		if !hasSite && currentRawConfig.Sniffer.Enable {
			for _, d := range currentRawConfig.Sniffer.ForceDomain {
				if strings.HasPrefix(strings.ToLower(d), "geosite:") {
					hasSite = true
					break
				}
			}
			if !hasSite {
				for _, d := range currentRawConfig.Sniffer.SkipDomain {
					if strings.HasPrefix(strings.ToLower(d), "geosite:") {
						hasSite = true
						break
					}
				}
			}
		}
	}
	return
}

func tryUnloadGeoData() {
	geoDataLock.Lock()
	defer geoDataLock.Unlock()
	hasMMDB, _, hasASN := checkActiveGeoUsage()

	if !hasMMDB && geodata.GeoIpEnable() {
		if _, err := os.Stat(constant.Path.MMDB()); err == nil {
			_ = mmdb.ReplaceIP(nil)
		}
	}

	if !hasASN && geodata.ASNEnable() {
		if _, err := os.Stat(constant.Path.ASN()); err == nil {
			_ = mmdb.ReplaceASN(nil)
		}
	}
}

func residentRawConfig(raw *config.RawConfig) *config.RawConfig {
	if raw == nil {
		return nil
	}
	resident := *raw
	resident.Proxy = nil
	resident.ProxyGroup = nil
	return &resident
}

type preparedSetup struct {
	key      string
	rawCfg   *config.RawConfig
	cfg      *config.Config
	global   string
	tunInet6 []netip.Prefix
	expire   time.Time
	reused   bool
}

var (
	preparedSetupLock  sync.Mutex
	lastPreparedSetup  *preparedSetup
	preparedSetupTimer *time.Timer
	preparedSetupLimit = 10 * time.Second
)

func storePreparedSetup(prepared *preparedSetup) {
	if prepared.key == "" {
		return
	}
	prepared.expire = time.Now().Add(preparedSetupLimit)
	preparedSetupLock.Lock()
	defer preparedSetupLock.Unlock()
	lastPreparedSetup = prepared
	if preparedSetupTimer != nil {
		preparedSetupTimer.Stop()
	}
	preparedSetupTimer = time.AfterFunc(preparedSetupLimit, func() {
		preparedSetupLock.Lock()
		matched := lastPreparedSetup == prepared
		if matched {
			lastPreparedSetup = nil
		}
		preparedSetupLock.Unlock()
		if matched {
			tryUnloadGeoData()
			debug.FreeOSMemory()
		}
	})
}

func takePreparedSetup(key string) *preparedSetup {
	preparedSetupLock.Lock()
	defer preparedSetupLock.Unlock()
	prepared := lastPreparedSetup
	lastPreparedSetup = nil
	if prepared == nil || prepared.key != key || time.Now().After(prepared.expire) {
		return nil
	}
	prepared.reused = true
	return prepared
}

func setupKey(params *profile.SetupParams, profileData []byte) string {
	patch, err := json.Marshal(params.Patch)
	if err != nil {
		return ""
	}
	hash := sha256.New()
	hash.Write(profileData)
	hash.Write([]byte{0})
	hash.Write(patch)
	hash.Write([]byte{0})
	hash.Write([]byte(params.AgeSecretKey))
	hash.Write([]byte{0})
	hash.Write([]byte(params.TestURL))
	return hex.EncodeToString(hash.Sum(nil))
}

func loadSetupConfig(params *profile.SetupParams) (*config.RawConfig, string, string, error) {
	if params.ScriptedConfig != "" {
		rawCfg, global, err := profile.LoadPatched(params)
		return rawCfg, global, "", err
	}
	if params.ProfilePath == "" {
		return nil, "", "", errors.New("profile path is empty")
	}
	buf, err := platform.ReadFile(params.ProfilePath)
	if err != nil {
		return nil, "", "", err
	}
	key := setupKey(params, buf)
	rawCfg, err := profile.Parse(buf, params.AgeSecretKey)
	if err != nil || params.Patch == nil {
		return rawCfg, "", key, err
	}
	global, err := profile.ApplyPatch(rawCfg, params.Patch)
	return rawCfg, global, key, err
}

func prepareSetup(params *profile.SetupParams) (*preparedSetup, error) {
	if params.ScriptedConfig == "" && params.ProfilePath != "" {
		buf, err := platform.ReadFile(params.ProfilePath)
		if err != nil {
			return nil, err
		}
		if prepared := takePreparedSetup(setupKey(params, buf)); prepared != nil {
			return prepared, nil
		}
	} else {
		takePreparedSetup("")
	}
	rawCfg, global, key, err := loadSetupConfig(params)
	if err != nil {
		return nil, err
	}

	tunInet6 := t.PrepareRawIPv6(rawCfg)
	utils.ClearRegexpCache()
	cfg, err := config.ParseRawConfig(rawCfg)
	if err != nil {
		return nil, err
	}
	t.RouteFakeIP(cfg)
	return &preparedSetup{key: key, rawCfg: rawCfg, cfg: cfg, global: global, tunInet6: tunInet6}, nil
}

func setupConfig(params *profile.SetupParams) (global string, err error) {
	runLock.Lock()
	defer runLock.Unlock()
	defer func() {
		if r := recover(); r != nil {
			log.Errorln("[APP] setupConfig panic: %v", r)
			err = fmt.Errorf("panic: %v", r)
		}
	}()
	cancelDelayBatches()
	beginDelayReload()

	constant.SetDefaultTestURL(params.TestURL)

	prepareStart := time.Now()
	prepared, err := prepareSetup(params)
	if err != nil {
		return "", err
	}
	profile.PreloadBundledRuleSets(prepared.rawCfg)
	applyStart := time.Now()
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	overlay.CloseAll(oldProxies, oldProviders)
	currentConfig = prepared.cfg
	geoDataLock.Lock()
	currentRawConfig = residentRawConfig(prepared.rawCfg)
	geoDataLock.Unlock()
	currentTunInet6 = prepared.tunInet6
	rememberGroupNows(nil)
	invalidateSmartPick()
	if !isRunning {
		provider.HoldHealthChecks(healthCheckStartHold)
	}
	selectedMap := params.SelectedMap
	if prepared.global != "" {
		selectedMap = make(map[string]string, len(params.SelectedMap)+1)
		maps.Copy(selectedMap, params.SelectedMap)
		selectedMap["GLOBAL"] = prepared.global
	}
	selectedMap = resolveSelected(currentConfig.Proxies, selectedMap)
	patchSelectGroup(currentConfig.Proxies, selectedMap)
	hub.ApplyConfig(currentConfig)
	clearRestoredURLTestPicks()
	closeIdleOutbounds(oldProxies, oldProviders)
	closeStaleWireGuards(oldProxies, oldProviders)
	resetGroupShapes()
	resetDelayState()
	setDelayScope(params.ProfilePath)
	patchSelectGroup(currentConfig.Proxies, selectedMap)
	go rebuildSmartPick()
	updateListeners()
	notifyMixedPort()
	var autoOverlays []string
	if params.Patch != nil {
		for _, node := range params.Patch.Nodes {
			if node.AutoConnect && overlay.IsProxy(node.Proxy) {
				autoOverlays = append(autoOverlays, node.ID)
			}
		}
	}
	overlay.StoreAuto(autoOverlays)
	if isRunning {
		overlay.ActivateAuto()
	}
	tryUnloadGeoData()
	debug.FreeOSMemory()
	platform.SchedulePermissionSync()
	log.Infoln(
		"[APP] setup config: prepare %s (reused: %t), apply %s",
		applyStart.Sub(prepareStart).Round(time.Millisecond),
		prepared.reused,
		time.Since(applyStart).Round(time.Millisecond),
	)
	return prepared.global, nil
}
