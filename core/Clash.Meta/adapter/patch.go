package adapter

import "time"

type UrlTestCheck func(url string, name string, delay uint16, first time.Duration)

var UrlTestHook UrlTestCheck
