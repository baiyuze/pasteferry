//go:build windows

package sharedspace

import (
	"errors"
	"os"
	"path/filepath"
	"strings"
	"syscall"
	"time"
	"unsafe"

	"golang.org/x/sys/windows"
)

const (
	errSharingViolation syscall.Errno = 32
	errLockViolation    syscall.Errno = 33
	errAccessDenied     syscall.Errno = 5

	fileAttrOffline            = 0x00001000
	fileAttrRecallOnOpen       = 0x00040000
	fileAttrRecallOnDataAccess = 0x00400000
)

func freeSpace(dir string) (int64, error) {
	p, err := windows.UTF16PtrFromString(dir)
	if err != nil {
		return 0, err
	}
	var avail, total, free uint64
	if err := windows.GetDiskFreeSpaceEx(p, &avail, &total, &free); err != nil {
		return 0, err
	}
	return int64(avail), nil
}

func isRemovableOrNetwork(dir string) bool {
	vol := filepath.VolumeName(dir)
	if vol == "" {
		return strings.HasPrefix(dir, `\\`)
	}
	root := vol + `\`
	p, err := windows.UTF16PtrFromString(root)
	if err != nil {
		return false
	}
	dt := windows.GetDriveType(p)
	return dt == windows.DRIVE_REMOVABLE || dt == windows.DRIVE_REMOTE
}

func isCloudPlaceholder(p string, _ os.FileInfo) bool {
	u16, err := windows.UTF16PtrFromString(p)
	if err != nil {
		return false
	}
	attrs, err := windows.GetFileAttributes(u16)
	if err != nil || attrs == windows.INVALID_FILE_ATTRIBUTES {
		return false
	}
	return attrs&(fileAttrOffline|fileAttrRecallOnOpen|fileAttrRecallOnDataAccess) != 0
}

func isTransientShareErr(err error) bool {
	var errno syscall.Errno
	if !errors.As(err, &errno) {
		return false
	}
	return errno == errSharingViolation || errno == errLockViolation || errno == errAccessDenied
}

// retryFileOp 对 Windows 杀软短暂扫描锁做指数退避重试（100ms → 300ms → 800ms → 2s）。
func retryFileOp(fn func() error) error {
	delays := []time.Duration{100 * time.Millisecond, 300 * time.Millisecond, 800 * time.Millisecond, 2 * time.Second}
	err := fn()
	for i := 0; err != nil && i < len(delays) && isTransientShareErr(err); i++ {
		time.Sleep(delays[i])
		err = fn()
	}
	return err
}

func clearReadOnlyIfNeeded(p string) {
	u16, err := windows.UTF16PtrFromString(p)
	if err != nil {
		return
	}
	attrs, err := windows.GetFileAttributes(u16)
	if err != nil || attrs == windows.INVALID_FILE_ATTRIBUTES {
		return
	}
	if attrs&windows.FILE_ATTRIBUTE_READONLY != 0 {
		_ = windows.SetFileAttributes(u16, attrs&^windows.FILE_ATTRIBUTE_READONLY)
	}
}

// isFileWriteLocked 探测文件是否被 Office/WPS 等进程独占写锁占用。
func isFileWriteLocked(p string) bool {
	u16, err := windows.UTF16PtrFromString(p)
	if err != nil {
		return false
	}
	h, err := windows.CreateFile(
		u16,
		windows.GENERIC_READ|windows.GENERIC_WRITE,
		0, // 不共享写，有写锁即失败
		nil,
		windows.OPEN_EXISTING,
		windows.FILE_ATTRIBUTE_NORMAL,
		0,
	)
	if err != nil {
		var errno syscall.Errno
		if errors.As(err, &errno) && (errno == errSharingViolation || errno == errLockViolation) {
			return true
		}
		return false
	}
	_ = windows.CloseHandle(h)
	_ = unsafe.Sizeof(0)
	return false
}

func raiseNofileLimit() {}
