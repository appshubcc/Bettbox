//go:build !windows && !(linux && !android) && !(android && cgo)

package platform

func PurgeNativeMemory() {}
