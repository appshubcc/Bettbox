package outboundgroup

import (
	"math"
	"time"

	C "github.com/metacubex/mihomo/constant"
)

const unmeasuredPickHold = time.Second

func (u *URLTest) forgetUnmeasuredPick() {
	u.fastSingle.ForgetAfter(unmeasuredPickHold, func(pick C.Proxy) bool {
		return pick.LastDelayForTestUrl(u.testUrl) == math.MaxUint16
	})
}

func (u *URLTest) keepDeadFastNode(proxies []C.Proxy, fastNode C.Proxy, fast C.Proxy) C.Proxy {
	if fastNode == nil || fast.AliveForTestUrl(u.testUrl) {
		return nil
	}
	name := fastNode.Name()
	for _, proxy := range proxies {
		if proxy.Name() == name {
			return proxy
		}
	}
	return nil
}

var SmartPick func(group, url string, proxies []C.Proxy, current C.Proxy) C.Proxy

func (u *URLTest) smartPick(proxies []C.Proxy, fastNode C.Proxy) C.Proxy {
	if SmartPick == nil {
		return nil
	}
	return SmartPick(u.Name(), u.testUrl, proxies, fastNode)
}

func (u *URLTest) ResetPick() {
	u.fastSingle.Reset()
}
