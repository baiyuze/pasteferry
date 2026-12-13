//go:build darwin

package sharedspace

import (
	"os"
	"strings"
	"syscall"

	"golang.org/x/sys/unix"
)

const sfDataless = 0x40000000 // macOS SF_DATALESS（iCloud 纯云端占位符）

func freeSpace(dir string) (int64, error) {
	var st unix.Statfs_t
	if err := unix.Statfs(dir, &st); err != nil {
		return 0, err
	}
	return int64(st.Bavail) * int64(st.Bsize), nil
}

func isRemovableOrNetwork(dir string) bool {
	var st unix.Statfs_t
	if err := unix.Statfs(dir, &st); err != nil {
		return false
	}
	if st.Flags&unix.MNT_LOCAL == 0 {
		return true
	}
	return strings.HasPrefix(dir, "/Volumes/")
}

func isCloudPlaceholder(p string, info os.FileInfo) bool {
	if strings.HasSuffix(strings.ToLower(p), ".icloud") {
		return true
	}
	if info == nil {
		return false
	}
	if st, ok := info.Sys().(*syscall.Stat_t); ok {
		return st.Flags&sfDataless != 0
	}
	return false
}

func retryFileOp(fn func() error) error { return fn() }

func clearReadOnlyIfNeeded(string) {}

func isFileWriteLocked(string) bool { return false }

func raiseNofileLimit() {
	var lim syscall.Rlimit
	if err := syscall.Getrlimit(syscall.RLIMIT_NOFILE, &lim); err != nil {
		return
	}
	const want = 16384
	if lim.Cur < want {
		lim.Cur = want
		if lim.Max < want {
			lim.Max = want
		}
		_ = syscall.Setrlimit(syscall.RLIMIT_NOFILE, &lim)
	}
}
