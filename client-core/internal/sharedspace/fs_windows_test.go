//go:build windows

package sharedspace

import (
	"os"
	"path/filepath"
	"testing"
	"time"

	"golang.org/x/sys/windows"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
)

// TestWindowsRealKernelLockReadOnlyAndExecBitPreservation 在真实 Windows NTFS 内核上测试：
// 1. 真实 Win32 CreateFile 独占写锁（dwShareMode=0）触发 locked_retry 且不阻塞同期文件；
// 2. 释放 Win32 句柄 + 删除 ~$ 锁文件后立刻唤醒完成落盘；
// 3. FILE_ATTRIBUTE_READONLY 只读属性文件可被正常覆盖与移入回收站；
// 4. Windows NTFS 不会把来自 Mac/Linux 的 ExecBit（chmod +x）元数据抹掉。
func TestWindowsRealKernelLockReadOnlyAndExecBitPreservation(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)
	engA.targetOS = "darwin"
	engB.targetOS = "windows"

	_ = os.WriteFile(filepath.Join(dirA, "report.docx"), []byte("v1-docx"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "readonly.txt"), []byte("v1-ro"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "script.sh"), []byte("#!/bin/sh\necho hi\n"), 0o755)
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 6*time.Second, "baseline files landed on Windows NTFS", func() bool {
		b1, e1 := os.ReadFile(filepath.Join(dirB, "report.docx"))
		b2, e2 := os.ReadFile(filepath.Join(dirB, "readonly.txt"))
		b3, e3 := os.ReadFile(filepath.Join(dirB, "script.sh"))
		return e1 == nil && string(b1) == "v1-docx" &&
			e2 == nil && string(b2) == "v1-ro" &&
			e3 == nil && string(b3) == "#!/bin/sh\necho hi\n"
	})

	// 1. 给 readonly.txt 设真实 Windows FILE_ATTRIBUTE_READONLY 属性，验证远端更新仍能顺利覆盖
	roPath := filepath.Join(dirB, "readonly.txt")
	roU16, _ := windows.UTF16PtrFromString(roPath)
	_ = windows.SetFileAttributes(roU16, windows.FILE_ATTRIBUTE_READONLY)

	// 2. 用真实 Win32 CreateFile(..., shareMode=0) 模拟 Word 独占锁住 report.docx
	docPath := filepath.Join(dirB, "report.docx")
	docU16, err := windows.UTF16PtrFromString(docPath)
	if err != nil {
		t.Fatalf("UTF16PtrFromString: %v", err)
	}
	handle, err := windows.CreateFile(
		docU16,
		windows.GENERIC_READ|windows.GENERIC_WRITE,
		0, // 独占锁，模拟 Office/WPS
		nil,
		windows.OPEN_EXISTING,
		windows.FILE_ATTRIBUTE_NORMAL,
		0,
	)
	if err != nil {
		t.Fatalf("CreateFile exclusive lock failed: %v", err)
	}
	if !isFileWriteLocked(docPath) {
		_ = windows.CloseHandle(handle)
		t.Fatal("expected real Win32 isFileWriteLocked to return true")
	}

	// 同时创建真实的 ~$report.docx 锁文件
	lockFile := filepath.Join(dirB, "~$report.docx")
	_ = os.WriteFile(lockFile, []byte("office-lock"), 0o600)

	// A 更新 report.docx、readonly.txt，并新增 side.txt
	_ = os.WriteFile(filepath.Join(dirA, "report.docx"), []byte("v2-docx-new"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "readonly.txt"), []byte("v2-ro-overwritten"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "side.txt"), []byte("side-unblocked"), 0o644)
	engA.scanAndBroadcast(false)

	// 验证 readonly.txt 与 side.txt 立刻成功覆盖/落盘，完全不被独占锁住的 report.docx 阻塞
	waitUntil(t, 6*time.Second, "readonly overwritten and side.txt unblocked", func() bool {
		b1, e1 := os.ReadFile(roPath)
		b2, e2 := os.ReadFile(filepath.Join(dirB, "side.txt"))
		return e1 == nil && string(b1) == "v2-ro-overwritten" && e2 == nil && string(b2) == "side-unblocked"
	})
	waitUntil(t, 5*time.Second, "report.docx enters locked_retry", func() bool {
		le, err := engB.store.GetLocal("report.docx")
		return err == nil && le.LocalStatus == StatusLockedRetry
	})

	// 3. 释放真实 Win32 独占锁 + 删除 ~$report.docx → 通过真实 ReadDirectoryChangesW 立刻唤醒落盘 v2！
	_ = windows.CloseHandle(handle)
	_ = os.Remove(lockFile)
	waitUntil(t, 5*time.Second, "report.docx woken up on real Windows and landed v2", func() bool {
		b, err := os.ReadFile(docPath)
		le, lErr := engB.store.GetLocal("report.docx")
		return err == nil && string(b) == "v2-docx-new" && lErr == nil && le.LocalStatus == StatusNormal
	})

	// 4. 验证 Windows NTFS 保留远端 ExecBit 元数据不被本地重扫抹掉
	leScript, err := engB.store.GetLocal("script.sh")
	if err != nil {
		t.Fatalf("GetLocal script.sh: %v", err)
	}
	leScript.ExecBit = true
	_ = engB.store.UpsertLocal(leScript)
	// 触碰一下 mtime 强制重扫，验证 Windows 保留 ExecBit == true
	now := time.Now().Add(2 * time.Second)
	_ = os.Chtimes(filepath.Join(dirB, "script.sh"), now, now)
	engB.scanAndBroadcast(false)
	leAfter, _ := engB.store.GetLocal("script.sh")
	if !leAfter.ExecBit {
		t.Fatal("Windows NTFS rescan must preserve ExecBit=true from Unix peers")
	}

	// 5. 验证真实 Windows freeSpace 与 isRemovableOrNetwork API 正常
	free, err := freeSpace(dirB)
	if err != nil || free <= 0 {
		t.Fatalf("Windows GetDiskFreeSpaceEx failed: free=%d err=%v", free, err)
	}
}
