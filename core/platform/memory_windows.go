//go:build windows

package platform

import "golang.org/x/sys/windows"

var (
	kernel32DLL         = windows.NewLazySystemDLL("kernel32.dll")
	procEmptyWorkingSet = kernel32DLL.NewProc("K32EmptyWorkingSet")
)

func PurgeNativeMemory() {
	if err := procEmptyWorkingSet.Find(); err != nil {
		return
	}
	_, _, _ = procEmptyWorkingSet.Call(uintptr(windows.CurrentProcess()))
}
