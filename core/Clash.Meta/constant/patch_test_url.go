package constant

import "sync/atomic"

var defaultTestURL atomic.Pointer[string]

func init() {
	SetDefaultTestURL("https://www.gstatic.com/generate_204")
}

func DefaultTestURL() string {
	return *defaultTestURL.Load()
}

func SetDefaultTestURL(url string) {
	defaultTestURL.Store(&url)
}
