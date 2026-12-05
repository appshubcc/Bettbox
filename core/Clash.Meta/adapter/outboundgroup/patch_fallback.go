package outboundgroup

import C "github.com/metacubex/mihomo/constant"

func firstAliveProxy(proxies []C.Proxy, testUrl string) C.Proxy {
	for _, proxy := range proxies {
		if proxy.AliveForTestUrl(testUrl) {
			return proxy
		}
	}
	return nil
}
