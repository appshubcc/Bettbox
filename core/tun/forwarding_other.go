//go:build !windows

package tun

func CheckForwarding(bool, string) string { return "" }
