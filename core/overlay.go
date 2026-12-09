package main

import (
	"context"
	"encoding/json"
	"errors"
	"os"
	"path"
	"path/filepath"
	"strings"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
)

const (
	overlayDir      = "overlay"
	overlayProbeDir = ".overlay-probe"
	overlayTimeout  = 20 * time.Second
	overlayUnloaded = "unloaded"
)

var overlayTypes = map[string]bool{"tailscale": true, "zerotier": true, "easytier": true}

var errOverlayUnsupported = errors.New("overlay node is not supported by this build")

var autoOverlayIDs atomic.Pointer[[]string]

type overlayStatusParams struct {
	ID       string `json:"id"`
	Activate bool   `json:"activate"`
}

func isOverlayProxy(mapping map[string]any) bool {
	kind, _ := mapping["type"].(string)
	return overlayTypes[strings.ToLower(kind)]
}

func overlayStateDir(id string) (string, bool) {
	if id == "" || id == "." || strings.ContainsAny(id, `/\`) || !filepath.IsLocal(id) {
		return "", false
	}
	return path.Join(overlayDir, id), true
}

func probeOverlayProxy(mapping map[string]any) error {
	id := utils.NewUUIDV4().String()
	dir := path.Join(overlayProbeDir, id)
	defer func() { _ = os.RemoveAll(constant.Path.Resolve(dir)) }()
	probe := cloneMapping(mapping)
	probe["name"] = id
	probe["state-dir"] = dir
	proxy, err := adapter.ParseProxy(probe)
	if err != nil {
		return err
	}
	_ = proxy.Close()
	return nil
}

func overlayProxies(proxies map[string]constant.Proxy, providers map[string]provider.ProxyProvider) []constant.Proxy {
	var result []constant.Proxy
	seen := map[constant.ProxyAdapter]bool{}
	collect := func(proxy constant.Proxy) {
		adapter := proxy.Adapter()
		if outbound.OverlayStateDir(adapter) == "" || seen[adapter] {
			return
		}
		seen[adapter] = true
		result = append(result, proxy)
	}
	for _, proxy := range proxies {
		collect(proxy)
	}
	for _, pr := range providers {
		for _, proxy := range pr.Proxies() {
			collect(proxy)
		}
	}
	return result
}

func closeOverlays(proxies map[string]constant.Proxy, providers map[string]provider.ProxyProvider) {
	for _, proxy := range overlayProxies(proxies, providers) {
		_ = proxy.Adapter().Close()
	}
}

func resetOverlays(proxies map[string]constant.Proxy, providers map[string]provider.ProxyProvider) {
	for _, proxy := range overlayProxies(proxies, providers) {
		outbound.ResetOverlay(proxy.Adapter())
	}
}

func findOverlayProxy(id string) (constant.Proxy, bool) {
	stateDir, ok := overlayStateDir(id)
	if !ok {
		return nil, false
	}
	dir := constant.Path.Resolve(stateDir)
	for _, proxy := range tunnel.Proxies() {
		if outbound.OverlayStateDir(proxy.Adapter()) == dir {
			return proxy, true
		}
	}
	return nil, false
}

func storeAutoOverlays(patch *PatchParams) {
	var ids []string
	if patch != nil {
		for _, node := range patch.Nodes {
			if node.AutoConnect && isOverlayProxy(node.Proxy) {
				ids = append(ids, node.ID)
			}
		}
	}
	autoOverlayIDs.Store(&ids)
}

func activateAutoOverlays() {
	ids := autoOverlayIDs.Load()
	if ids == nil {
		return
	}
	for _, id := range *ids {
		proxy, ok := findOverlayProxy(id)
		if !ok {
			continue
		}
		go func() {
			ctx, cancel := context.WithTimeout(context.Background(), overlayTimeout)
			defer cancel()
			status, _ := outbound.ActivateOverlay(ctx, proxy.Adapter())
			log.Infoln("[APP] auto connect overlay %s: %s", proxy.Name(), status.State)
		}()
	}
}

func handleGetOverlayStatus(data string) string {
	status := outbound.OverlayStatus{State: overlayUnloaded}
	var params overlayStatusParams
	if err := json.Unmarshal([]byte(data), &params); err == nil {
		if proxy, ok := findOverlayProxy(params.ID); ok {
			ctx, cancel := context.WithTimeout(context.Background(), overlayTimeout)
			if params.Activate {
				status, _ = outbound.ActivateOverlay(ctx, proxy.Adapter())
			} else {
				status, _ = outbound.GetOverlayStatus(ctx, proxy.Adapter())
			}
			cancel()
		}
	}
	encoded, _ := json.Marshal(status)
	return string(encoded)
}

func handlePruneOverlay(data string) string {
	var ids []string
	if err := json.Unmarshal([]byte(data), &ids); err != nil {
		return err.Error()
	}
	keep := make(map[string]bool, len(ids))
	for _, id := range ids {
		keep[id] = true
	}
	root := constant.Path.Resolve(overlayDir)
	entries, err := os.ReadDir(root)
	if err != nil {
		if os.IsNotExist(err) {
			return ""
		}
		return err.Error()
	}
	used := map[string]bool{}
	for _, proxy := range overlayProxies(tunnel.Proxies(), tunnel.Providers()) {
		used[outbound.OverlayStateDir(proxy.Adapter())] = true
	}
	for _, entry := range entries {
		dir := filepath.Join(root, entry.Name())
		if keep[entry.Name()] || used[dir] {
			continue
		}
		if err := os.RemoveAll(dir); err != nil {
			log.Warnln("[APP] remove overlay state %s: %v", entry.Name(), err)
		}
	}
	return ""
}
