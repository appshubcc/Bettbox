package main

import (
	"context"
	"encoding/json"
	"os"
	"path"
	"path/filepath"
	"strings"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

const (
	overlayDir      = "overlay"
	overlayProbeDir = ".overlay-probe"
	overlayTimeout  = 20 * time.Second
	overlayUnloaded = "unloaded"
)

var overlayTypes = map[string]bool{"tailscale": true, "zerotier": true, "easytier": true}

type overlayStatusParams struct {
	ID       string `json:"id"`
	Activate bool   `json:"activate"`
}

func isOverlayProxy(mapping map[string]any) bool {
	kind, _ := mapping["type"].(string)
	return overlayTypes[strings.ToLower(kind)]
}

func overlayStateDir(id string) string {
	return path.Join(overlayDir, id)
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

func findOverlayProxy(id string) (constant.Proxy, bool) {
	if id == "" {
		return nil, false
	}
	dir := constant.Path.Resolve(overlayStateDir(id))
	for _, proxy := range tunnel.Proxies() {
		if outbound.OverlayStateDir(proxy.Adapter()) == dir {
			return proxy, true
		}
	}
	return nil, false
}

func handleGetOverlayStatus(data string) string {
	status := outbound.OverlayStatus{State: overlayUnloaded}
	var params overlayStatusParams
	if err := json.Unmarshal([]byte(data), &params); err == nil {
		if proxy, ok := findOverlayProxy(params.ID); ok {
			ctx, cancel := context.WithTimeout(context.Background(), overlayTimeout)
			status, _ = outbound.GetOverlayStatus(ctx, proxy.Adapter(), params.Activate)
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
	for _, proxy := range tunnel.Proxies() {
		if dir := outbound.OverlayStateDir(proxy.Adapter()); dir != "" {
			used[dir] = true
		}
	}
	for _, entry := range entries {
		dir := filepath.Join(root, entry.Name())
		if keep[entry.Name()] || used[dir] {
			continue
		}
		_ = os.RemoveAll(dir)
	}
	return ""
}
