//go:build !(darwin || linux) || android

package platform

import "os"

func IsAllowedHomeDir(homeDir string) bool {
	return homeDir != ""
}

func OpenInputFile(path string) (*os.File, error) {
	return os.Open(path)
}

func OpenOutputFile(path string) (*os.File, error) {
	return os.OpenFile(path, os.O_WRONLY|os.O_CREATE|os.O_TRUNC, 0o600)
}

func InitPermissionGuard(homeDir string) {}

func SchedulePermissionSync() {}
