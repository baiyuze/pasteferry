//go:build !darwin && !windows

package sharedspace

import (
	"os"
	"strings"

	"golang.org/x/sys/unix"
)

func freeSpace(dir string) (int64, error) {
	var st unix.Statfs_t
	if err := unix.Statfs(dir, &st); err != nil {
		return 0, err
	}
	return int64(st.Bavail) * int64(st.Bsize), nil
}

func isRemovableOrNetwork(dir string) bool {
	return strings.HasPrefix(dir, "/media/") || strings.HasPrefix(dir, "/mnt/") || strings.HasPrefix(dir, "/run/media/")
}

func isCloudPlaceholder(string, os.FileInfo) bool { return false }

func retryFileOp(fn func() error) error { return fn() }

func clearReadOnlyIfNeeded(string) {}

func isFileWriteLocked(string) bool { return false }

func raiseNofileLimit() {}
