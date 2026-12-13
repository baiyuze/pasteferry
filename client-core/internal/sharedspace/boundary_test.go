package sharedspace

import (
	"bytes"
	"crypto/rand"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

// 1. 三端原本文件夹就各自有大量内容（独有文件 + 同名同内容 + 同名不同内容 + 子目录合并）
// 开启同步后双向并集零丢失，同名同内容无多余冲突，同名不同内容两份全保留，合并完成后后续删除正常同步。
func TestPreExistingNonEmptyFoldersUnionMergeAndPostMergeDelete(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)
	engC, dirC := h.addNode("devC", "LinuxC", config.SharedSpaceModeRealtime)

	// 预先在三端目录里塞满原有文件（模拟真实用户已有文件夹直接开启共享空间）
	_ = os.MkdirAll(filepath.Join(dirA, "shared-dir"), 0o755)
	_ = os.MkdirAll(filepath.Join(dirB, "shared-dir"), 0o755)
	for i := 0; i < 15; i++ {
		_ = os.WriteFile(filepath.Join(dirA, fmt.Sprintf("a-%02d.txt", i)), []byte(fmt.Sprintf("A-%d", i)), 0o644)
		_ = os.WriteFile(filepath.Join(dirB, fmt.Sprintf("b-%02d.txt", i)), []byte(fmt.Sprintf("B-%d", i)), 0o644)
	}
	for i := 0; i < 10; i++ {
		_ = os.WriteFile(filepath.Join(dirC, fmt.Sprintf("c-%02d.txt", i)), []byte(fmt.Sprintf("C-%d", i)), 0o644)
	}
	_ = os.WriteFile(filepath.Join(dirA, "shared-dir/a-sub.txt"), []byte("sub-A"), 0o644)
	_ = os.WriteFile(filepath.Join(dirB, "shared-dir/b-sub.txt"), []byte("sub-B"), 0o644)

	// 三端都有 same.txt 且内容完全一致 → 绝不能生成冲突副本
	for _, d := range []string{dirA, dirB, dirC} {
		_ = os.WriteFile(filepath.Join(d, "same.txt"), []byte("IDENTICAL-CONTENT"), 0o644)
	}
	// A 与 B 都有 diff.txt 但内容不同 → 必须两份全保留（原件 + conflict 副本）
	_ = os.WriteFile(filepath.Join(dirA, "diff.txt"), []byte("PREEXISTING-FROM-A"), 0o644)
	_ = os.WriteFile(filepath.Join(dirB, "diff.txt"), []byte("PREEXISTING-FROM-B"), 0o644)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()
	engC.Start()
	defer engC.Close()

	// 验证全部 42 个独有/子目录文件 + same.txt 在三端全部汇聚
	waitUntil(t, 12*time.Second, "all pre-existing files union-merged across 3 nodes", func() bool {
		for _, d := range []string{dirA, dirB, dirC} {
			for i := 0; i < 15; i++ {
				if _, err := os.Stat(filepath.Join(d, fmt.Sprintf("a-%02d.txt", i))); err != nil {
					return false
				}
				if _, err := os.Stat(filepath.Join(d, fmt.Sprintf("b-%02d.txt", i))); err != nil {
					return false
				}
			}
			for i := 0; i < 10; i++ {
				if _, err := os.Stat(filepath.Join(d, fmt.Sprintf("c-%02d.txt", i))); err != nil {
					return false
				}
			}
			if _, err := os.Stat(filepath.Join(d, "shared-dir/a-sub.txt")); err != nil {
				return false
			}
			if _, err := os.Stat(filepath.Join(d, "shared-dir/b-sub.txt")); err != nil {
				return false
			}
		}
		return true
	})

	// 验证 same.txt 在任何一端都没有产生冲突副本
	for _, d := range []string{dirA, dirB, dirC} {
		entries, _ := os.ReadDir(d)
		for _, e := range entries {
			if strings.HasPrefix(e.Name(), "same.conflict-") {
				t.Fatalf("identical pre-existing file created unwanted conflict copy: %s", e.Name())
			}
		}
	}

	// 验证 diff.txt 两份原有内容在 A、B、C 三端都完整保留，绝未覆盖丢数据
	hasBothDiff := func(dir string) bool {
		entries, _ := os.ReadDir(dir)
		var gotA, gotB bool
		for _, e := range entries {
			if e.IsDir() || !strings.HasPrefix(e.Name(), "diff") {
				continue
			}
			b, _ := os.ReadFile(filepath.Join(dir, e.Name()))
			if string(b) == "PREEXISTING-FROM-A" {
				gotA = true
			}
			if string(b) == "PREEXISTING-FROM-B" {
				gotB = true
			}
		}
		return gotA && gotB
	}
	waitUntil(t, 20*time.Second, "diff.txt preserves both pre-existing versions on all 3 nodes", func() bool {
		return hasBothDiff(dirA) && hasBothDiff(dirB) && hasBothDiff(dirC)
	})

	// 首次合并完成后，删除 a-00.txt 必须正常同步到 B 和 C（进回收站），不能误复活
	if err := engA.DeleteEntry("a-00.txt"); err != nil {
		t.Fatalf("DeleteEntry a-00.txt: %v", err)
	}
	waitUntil(t, 6*time.Second, "post-merge delete propagates to B and C", func() bool {
		_, eB := os.Stat(filepath.Join(dirB, "a-00.txt"))
		_, eC := os.Stat(filepath.Join(dirC, "a-00.txt"))
		return os.IsNotExist(eB) && os.IsNotExist(eC)
	})
}

// 2. 切换目录到另一个非空目录且存在同名异内容文件（旧目录曾对该文件做过多次修改，版本计数更高）：
// 验证 ver_floor 抬升 + Union Merge 防覆写保护，绝不静默覆盖新目录里的珍贵文件！
func TestSwitchDirToNonEmptyFolderWithHigherPeerVersionPreservesBoth(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	_ = os.WriteFile(filepath.Join(dirA, "doc.txt"), []byte("v1"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "keep-from-A.txt"), []byte("keep-A"), 0o644)
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 6*time.Second, "baseline synced", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "doc.txt"))
		return err == nil && string(b) == "v1"
	})

	// B 连续修改 doc.txt 3 次，把版本向量推高到 {devA:1, devB:3} 并同步到 A
	for i := 2; i <= 4; i++ {
		want := fmt.Sprintf("v%d-from-old-B", i)
		p := filepath.Join(dirB, "doc.txt")
		_ = os.WriteFile(p, []byte(want), 0o644)
		mt := time.Now().Add(time.Duration(i) * time.Second)
		_ = os.Chtimes(p, mt, mt)
		engB.scanAndBroadcast(false)
		waitUntil(t, 5*time.Second, "A gets "+want, func() bool {
			b, err := os.ReadFile(filepath.Join(dirA, "doc.txt"))
			return err == nil && string(b) == want
		})
	}

	// 现在 B 切换到一个**本来就有内容**的新目录，里面也有同名但完全不同的 doc.txt！
	newDirB := filepath.Join(t.TempDir(), "NewPreExistingB")
	_ = os.MkdirAll(newDirB, 0o755)
	_ = os.WriteFile(filepath.Join(newDirB, "doc.txt"), []byte("PRECIOUS-IN-NEW-DIR"), 0o644)
	_ = os.WriteFile(filepath.Join(newDirB, "only-in-new.txt"), []byte("new-only"), 0o644)

	if _, err := engB.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{Dir: &newDirB}); err != nil {
		t.Fatalf("switch dir failed: %v", err)
	}

	// 验证：
	// 1) only-in-new.txt 同步到 A，keep-from-A.txt 同步到 newDirB；
	// 2) doc.txt 两份不同内容（v4-from-old-B 与 PRECIOUS-IN-NEW-DIR）在两端全部保留，绝不丢数据！
	waitUntil(t, 8*time.Second, "switch dir synced unique files both ways", func() bool {
		b1, e1 := os.ReadFile(filepath.Join(dirA, "only-in-new.txt"))
		b2, e2 := os.ReadFile(filepath.Join(newDirB, "keep-from-A.txt"))
		return e1 == nil && string(b1) == "new-only" && e2 == nil && string(b2) == "keep-A"
	})

	hasBoth := func(dir string) bool {
		entries, _ := os.ReadDir(dir)
		var gotOld, gotNew bool
		for _, e := range entries {
			if e.IsDir() || !strings.HasPrefix(e.Name(), "doc") {
				continue
			}
			b, _ := os.ReadFile(filepath.Join(dir, e.Name()))
			if string(b) == "v4-from-old-B" {
				gotOld = true
			}
			if string(b) == "PRECIOUS-IN-NEW-DIR" {
				gotNew = true
			}
		}
		return gotOld && gotNew
	}
	waitUntil(t, 8*time.Second, "both doc.txt contents preserved on B", func() bool { return hasBoth(newDirB) })
	waitUntil(t, 8*time.Second, "both doc.txt contents preserved on A", func() bool { return hasBoth(dirA) })

	// 旧目录原文件必须完好无损
	if b, err := os.ReadFile(filepath.Join(dirB, "doc.txt")); err != nil || string(b) != "v4-from-old-B" {
		t.Fatalf("old dirB must never be modified on dir switch, got %q err=%v", string(b), err)
	}
}

// 3. 批量加 320 个文件（跨多页 Manifest 分页 >250 + 串行合并对账）+ 批量修改/删除 + 整目录重命名零流量秒传
func TestBatch320FilesMultiPageManifestAndDirRenameZeroByteReuse(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()
	time.Sleep(150 * time.Millisecond)

	// 一次性批量写入 320 个文件（8 个子目录 × 40 个文件，超过单页 250 条上限）
	for g := 0; g < 8; g++ {
		sub := filepath.Join(dirA, fmt.Sprintf("batch/g%d", g))
		_ = os.MkdirAll(sub, 0o755)
		for i := 0; i < 40; i++ {
			payload := fmt.Sprintf("group=%d index=%02d payload=%s", g, i, strings.Repeat("x", 128))
			_ = os.WriteFile(filepath.Join(sub, fmt.Sprintf("f-%02d.txt", i)), []byte(payload), 0o644)
		}
	}
	engA.scanAndBroadcast(false)

	waitUntil(t, 20*time.Second, "all 320 files synced across multi-page manifest", func() bool {
		return engB.Status().GetTotalFiles() == 320
	})
	waitUntil(t, 6*time.Second, "root hash matches after 320-file batch", func() bool {
		hA, _, _ := engA.store.ComputeRootHash()
		hB, _, _ := engB.store.ComputeRootHash()
		return bytes.Equal(hA, hB)
	})

	// 批量增量修改 40 个文件 + 批量删除 20 个文件（未触及 50/50% 熔断阈值）
	for i := 0; i < 40; i++ {
		_ = os.WriteFile(filepath.Join(dirA, fmt.Sprintf("batch/g1/f-%02d.txt", i)), []byte(fmt.Sprintf("updated-g1-%02d", i)), 0o644)
	}
	for i := 0; i < 20; i++ {
		_ = os.Remove(filepath.Join(dirA, fmt.Sprintf("batch/g2/f-%02d.txt", i)))
	}
	engA.scanAndBroadcast(false)

	waitUntil(t, 12*time.Second, "batch 40 edits + 20 deletes converged on B", func() bool {
		stB := engB.Status()
		if stB.GetTotalFiles() != 300 || stB.GetActiveTransfers() != 0 || stB.GetPendingRemoteCount() != 0 {
			return false
		}
		b, err := os.ReadFile(filepath.Join(dirB, "batch/g1/f-39.txt"))
		_, delErr := os.Stat(filepath.Join(dirB, "batch/g2/f-19.txt"))
		return err == nil && string(b) == "updated-g1-39" && os.IsNotExist(delErr)
	})

	// 整目录重命名：batch/g0（含 40 个文件）→ renamed-g0，期望对端 0 字节数据通道流量全部复用！
	h.dataBytesSent.Store(0)
	if err := os.Rename(filepath.Join(dirA, "batch/g0"), filepath.Join(dirA, "renamed-g0")); err != nil {
		t.Fatalf("rename dir failed: %v", err)
	}
	// 模拟真实操作系统内核事件（FSEvents / ReadDirectoryChangesW / inotify）：整目录重命名只派发旧/新目录事件，不逐条发内部子文件事件
	engA.handleDebouncedPath("batch/g0", false)
	engA.handleDebouncedPath("renamed-g0", false)

	waitUntil(t, 12*time.Second, "renamed directory 40 files landed on B", func() bool {
		for i := 0; i < 40; i++ {
			if _, err := os.Stat(filepath.Join(dirB, fmt.Sprintf("renamed-g0/f-%02d.txt", i))); err != nil {
				return false
			}
		}
		return true
	})
	if sent := h.dataBytesSent.Load(); sent != 0 {
		t.Fatalf("expected 0 data bytes on 40-file directory rename reuse, got %d", sent)
	}
}

// 4. 各种增量开发生命周期：0字节空文件 → 120KB写入 → 8KB尾部增量 → 截断变短 → 同长度原地改写 → 截断回0字节 → 连续重命名链
func TestIncrementalDevLifecycleZeroByteTruncateRewriteAndRenameChain(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()
	time.Sleep(150 * time.Millisecond)

	pA := filepath.Join(dirA, "dev.txt")
	pB := filepath.Join(dirB, "dev.txt")

	// Step 1: 0 字节空文件
	_ = os.WriteFile(pA, nil, 0o644)
	engA.scanAndBroadcast(false)
	waitUntil(t, 5*time.Second, "0-byte empty file synced", func() bool {
		fi, err := os.Stat(pB)
		return err == nil && fi.Size() == 0
	})

	// Step 2: 写入 120 KB 随机内容
	v2 := make([]byte, 120<<10)
	_, _ = rand.Read(v2)
	_ = os.WriteFile(pA, v2, 0o644)
	engA.scanAndBroadcast(false)
	waitUntil(t, 6*time.Second, "120KB payload synced", func() bool {
		b, err := os.ReadFile(pB)
		return err == nil && bytes.Equal(b, v2)
	})

	// Step 3: 尾部追加 8 KB → 走尾部增量（传输字节 << 120 KB）
	h.dataBytesSent.Store(0)
	tail := make([]byte, 8<<10)
	_, _ = rand.Read(tail)
	v3 := append(append([]byte(nil), v2...), tail...)
	_ = os.WriteFile(pA, v3, 0o644)
	engA.scanAndBroadcast(false)
	waitUntil(t, 6*time.Second, "8KB tail append synced", func() bool {
		b, err := os.ReadFile(pB)
		return err == nil && bytes.Equal(b, v3)
	})
	if sent := h.dataBytesSent.Load(); sent > 25<<10 {
		t.Fatalf("expected incremental tail transfer (<25KB), got %d bytes", sent)
	}

	// Step 4: 截断变短到 12 字节
	_ = os.WriteFile(pA, []byte("shrunk-short"), 0o644)
	engA.scanAndBroadcast(false)
	waitUntil(t, 5*time.Second, "truncated 12-byte file synced", func() bool {
		b, err := os.ReadFile(pB)
		return err == nil && string(b) == "shrunk-short"
	})

	// Step 5: 同长度原地改写（依然 12 字节，内容不同）
	time.Sleep(20 * time.Millisecond)
	_ = os.WriteFile(pA, []byte("SHRUNK-SHORT"), 0o644)
	_ = os.Chtimes(pA, time.Now().Add(time.Second), time.Now().Add(time.Second))
	engA.scanAndBroadcast(false)
	waitUntil(t, 5*time.Second, "same-size in-place rewrite synced", func() bool {
		b, err := os.ReadFile(pB)
		return err == nil && string(b) == "SHRUNK-SHORT"
	})

	// Step 6: 截断回 0 字节
	_ = os.WriteFile(pA, nil, 0o644)
	engA.scanAndBroadcast(false)
	waitUntil(t, 5*time.Second, "truncated back to 0 bytes synced", func() bool {
		fi, err := os.Stat(pB)
		return err == nil && fi.Size() == 0
	})

	// Step 7: 写入内容 + 连续重命名链（dev.txt → dev2.txt → dev3.txt）+ 原名放回新内容
	_ = os.WriteFile(pA, []byte("chain-final-content"), 0o644)
	engA.scanAndBroadcast(false)
	waitUntil(t, 5*time.Second, "chain content synced", func() bool {
		b, err := os.ReadFile(pB)
		return err == nil && string(b) == "chain-final-content"
	})
	_ = os.Rename(pA, filepath.Join(dirA, "dev2.txt"))
	_ = os.Rename(filepath.Join(dirA, "dev2.txt"), filepath.Join(dirA, "dev3.txt"))
	_ = os.WriteFile(pA, []byte("reborn-dev-content"), 0o644)
	engA.scanAndBroadcast(false)
	waitUntil(t, 6*time.Second, "rename chain + reborn dev.txt synced", func() bool {
		b1, e1 := os.ReadFile(filepath.Join(dirB, "dev3.txt"))
		b2, e2 := os.ReadFile(pB)
		return e1 == nil && string(b1) == "chain-final-content" &&
			e2 == nil && string(b2) == "reborn-dev-content"
	})
}

// 5. 各种配置与边界：单文件大小上限、总文件数上限、排除设备再重新加入、同步模式热切换
func TestLimitsExcludedPeersAndModeHotSwitchBoundaries(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	// 调小上限用于边界测试：单文件最大 64 KiB，总文件数最大 10 个
	h.mu.Lock()
	cA := h.cfgs["devA"]
	cA.SharedSpaceMaxFileBytes = 64 << 10
	cA.SharedSpaceMaxFiles = 10
	h.cfgs["devA"] = cA
	h.mu.Unlock()

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()
	time.Sleep(150 * time.Millisecond)

	// 5a. 超单文件上限（100 KiB > 64 KiB）标 skipped_too_large 且不同步，普通小文件正常同步
	_ = os.WriteFile(filepath.Join(dirA, "huge.bin"), bytes.Repeat([]byte("H"), 100<<10), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "tiny.txt"), []byte("tiny-ok"), 0o644)
	engA.scanAndBroadcast(false)

	waitUntil(t, 5*time.Second, "tiny.txt synced while huge.bin skipped", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "tiny.txt"))
		return err == nil && string(b) == "tiny-ok"
	})
	if _, err := os.Stat(filepath.Join(dirB, "huge.bin")); !os.IsNotExist(err) {
		t.Fatal("oversized huge.bin must not sync to peer")
	}
	if le, err := engA.store.GetLocal("huge.bin"); err != nil || le.LocalStatus != StatusSkippedTooLarge {
		t.Fatalf("expected huge.bin status=%s, got %+v err=%v", StatusSkippedTooLarge, le, err)
	}
	_ = os.Remove(filepath.Join(dirA, "huge.bin"))
	engA.scanAndBroadcast(false)

	// 5b. 超过总文件数上限（15 > 10）→ 触发 file_limit_reached 告警，删回上限内自动恢复
	for i := 0; i < 14; i++ {
		_ = os.WriteFile(filepath.Join(dirA, fmt.Sprintf("lim-%02d.txt", i)), []byte("x"), 0o644)
	}
	engA.scanAndBroadcast(false)
	if got := engA.Status().GetErrorCode(); got != "file_limit_reached" {
		t.Fatalf("expected file_limit_reached when >10 files, got %q", got)
	}
	for i := 0; i < 12; i++ {
		_ = os.Remove(filepath.Join(dirA, fmt.Sprintf("lim-%02d.txt", i)))
	}
	engA.scanAndBroadcast(false)
	if got := engA.Status().GetErrorCode(); got != "" {
		t.Fatalf("expected file_limit_reached cleared after deleting back below limit, got %q", got)
	}

	// 5c. 排除设备 B → A 新增文件 B 不接收 → 取消排除 B → B 自动补齐
	if _, err := engA.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{
		SetExcludedPeers: true,
		ExcludedPeers:    []string{"devB"},
	}); err != nil {
		t.Fatalf("exclude devB failed: %v", err)
	}
	_ = os.WriteFile(filepath.Join(dirA, "while-excluded.txt"), []byte("secret-while-off"), 0o644)
	engA.scanAndBroadcast(false)
	time.Sleep(250 * time.Millisecond)
	if _, err := os.Stat(filepath.Join(dirB, "while-excluded.txt")); !os.IsNotExist(err) {
		t.Fatal("excluded peer B must not receive while-excluded.txt")
	}

	// 取消排除 B → 自动重新握手补齐
	if _, err := engA.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{
		SetExcludedPeers: true,
		ExcludedPeers:    nil,
	}); err != nil {
		t.Fatalf("re-include devB failed: %v", err)
	}
	waitUntil(t, 6*time.Second, "re-included peer B receives missed file", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "while-excluded.txt"))
		return err == nil && string(b) == "secret-while-off"
	})

	// 5d. 同步模式热切换：realtime → manual（攒 5 个待同步）→ 点同步 + 切回 realtime
	manual := config.SharedSpaceModeManual
	if _, err := engB.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{SyncMode: &manual}); err != nil {
		t.Fatalf("switch B to manual: %v", err)
	}
	for i := 0; i < 5; i++ {
		_ = os.WriteFile(filepath.Join(dirA, fmt.Sprintf("m-%d.txt", i)), []byte("manual-queued"), 0o644)
	}
	engA.scanAndBroadcast(false)
	waitUntil(t, 5*time.Second, "B sees 5 pending remote entries in manual mode", func() bool {
		return engB.Status().GetPendingRemoteCount() >= 5
	})
	if _, err := os.Stat(filepath.Join(dirB, "m-0.txt")); !os.IsNotExist(err) {
		t.Fatal("manual mode B must not pull files automatically")
	}

	realtime := config.SharedSpaceModeRealtime
	if _, err := engB.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{SyncMode: &realtime}); err != nil {
		t.Fatalf("switch B back to realtime: %v", err)
	}
	waitUntil(t, 6*time.Second, "switching B back to realtime reconciles all 5 queued files", func() bool {
		for i := 0; i < 5; i++ {
			if _, err := os.Stat(filepath.Join(dirB, fmt.Sprintf("m-%d.txt", i))); err != nil {
				return false
			}
		}
		return true
	})
}
