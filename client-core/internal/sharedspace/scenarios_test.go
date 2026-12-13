package sharedspace

import (
	"bytes"
	"context"
	"crypto/rand"
	"crypto/sha256"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"golang.org/x/text/unicode/norm"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

// 1. 批量删除熔断：「取消并恢复」从对端自动拉回缺失文件，以及「确认同步删除」把对端移入回收站
func TestCircuitBreakerCancelRestoresFromPeerAndConfirmDeletes(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, _ := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	for i := 0; i < 60; i++ {
		_ = os.WriteFile(filepath.Join(dirA, fmt.Sprintf("f-%02d.txt", i)), []byte(fmt.Sprintf("val-%d", i)), 0o644)
	}
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 12*time.Second, "B received all 60 files", func() bool {
		return engB.Status().GetTotalFiles() == 60
	})

	// 在 A 端一次性删掉 55 个文件（超过 50% 且 >= 50）→ 触发熔断
	for i := 0; i < 55; i++ {
		_ = os.Remove(filepath.Join(dirA, fmt.Sprintf("f-%02d.txt", i)))
	}
	engA.scanAndBroadcast(false)

	st := engA.Status()
	if !st.GetCircuitBreaker().GetTriggered() || st.GetState() != "paused_circuit_breaker" {
		t.Fatalf("expected circuit breaker triggered, got state=%s cb=%+v", st.GetState(), st.GetCircuitBreaker())
	}
	if engB.Status().GetTotalFiles() != 60 {
		t.Fatalf("B should remain untouched (60 files) while A circuit breaker is open, got %d", engB.Status().GetTotalFiles())
	}

	// 场景 1A：用户点「取消并恢复」(ConfirmCircuitBreaker(false)) → 解除熔断并自动从 B 拉回 55 个缺失文件
	stAfterCancel := engA.ConfirmCircuitBreaker(false)
	if stAfterCancel.GetCircuitBreaker().GetTriggered() {
		t.Fatal("expected circuit breaker cleared after cancel")
	}
	waitUntil(t, 15*time.Second, "A restored all 55 missing files from B after canceling circuit breaker", func() bool {
		if engA.Status().GetTotalFiles() != 60 {
			return false
		}
		for i := 0; i < 55; i++ {
			b, err := os.ReadFile(filepath.Join(dirA, fmt.Sprintf("f-%02d.txt", i)))
			if err != nil || string(b) != fmt.Sprintf("val-%d", i) {
				return false
			}
		}
		return true
	})

	// 场景 1B：模拟超过 30 秒杀软保护期后再次删掉 55 个文件触发熔断，这次用户点「确认同步删除」→ B 全部移入回收站
	for i := 0; i < 55; i++ {
		rel := fmt.Sprintf("f-%02d.txt", i)
		engA.deb.ClearAVGuard(rel)
		_ = os.Remove(filepath.Join(dirA, rel))
	}
	engA.scanAndBroadcast(false)
	if !engA.Status().GetCircuitBreaker().GetTriggered() {
		t.Fatal("expected second circuit breaker trigger")
	}
	engA.ConfirmCircuitBreaker(true)
	waitUntil(t, 35*time.Second, "B moved 55 confirmed-deleted files to trash and kept 5", func() bool {
		return engB.Status().GetTotalFiles() == 5 && engB.Status().GetTrashCount() >= 55
	})
}

// 2. 大文件首次下载中途断网真断点续传 + 启动/定时孤儿临时文件清理
func TestLargeFileBreakpointResumeAndOrphanTempCleanup(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	// 准备 2 MiB 随机二进制文件
	payload := make([]byte, 2<<20)
	_, _ = rand.Read(payload)
	_ = os.WriteFile(filepath.Join(dirA, "big.bin"), payload, 0o644)

	// 场景 2A：真实流传输中途断网（在写出 ~700 KiB 后强行切断管道），验证自动保留 .pasteferry-part 并从断点续传剩余字节
	var droppedOnce atomic.Bool
	origDial := engA.opts.DialLAN
	engA.opts.DialLAN = func(ctx context.Context, targetID, addr, label string) (io.WriteCloser, error) {
		wc, err := origDial(ctx, targetID, addr, label)
		if err != nil {
			return nil, err
		}
		if droppedOnce.CompareAndSwap(false, true) {
			return &dropAfterBytesWriteCloser{WriteCloser: wc, limit: 700 << 10}, nil
		}
		return wc, nil
	}

	engA.Start()
	defer engA.Close()
	waitUntil(t, 5*time.Second, "A indexed big.bin", func() bool {
		return engA.Status().GetTotalFiles() == 1
	})
	leA, err := engA.store.GetLocal("big.bin")
	if err != nil {
		t.Fatalf("get local big.bin: %v", err)
	}
	stagingDirB := filepath.Join(engB.opts.DataDir, "shared-staging")
	keySum := sha256.Sum256([]byte(fmt.Sprintf("%s:%x", "big.bin", leA.SHA256)))
	partPath := filepath.Join(stagingDirB, fmt.Sprintf("%x.pasteferry-part", keySum[:12]))

	engB.Start()
	defer engB.Close()

	// 等待首次中途断流并确认 .pasteferry-part 已被保留且带有已写入字节
	waitUntil(t, 8*time.Second, "first pull dropped mid-stream and kept .pasteferry-part", func() bool {
		fi, sErr := os.Stat(partPath)
		return droppedOnce.Load() && sErr == nil && fi.Size() > 100<<10 && fi.Size() < int64(len(payload))
	})
	savedPartInfo, _ := os.Stat(partPath)

	// 重置流量计数并触发续传：只应发送剩余字节（远小于 2 MiB）
	h.dataBytesSent.Store(0)
	engB.reconcileAllPeers(false)

	waitUntil(t, 12*time.Second, "B finished breakpoint-resumed big.bin", func() bool {
		b, rErr := os.ReadFile(filepath.Join(dirB, "big.bin"))
		return rErr == nil && bytes.Equal(b, payload)
	})
	sent := h.dataBytesSent.Load()
	maxExpected := int64(len(payload)) - savedPartInfo.Size() + (256 << 10)
	if sent > maxExpected {
		t.Fatalf("expected breakpoint resume from %d bytes to send <= %d bytes, got %d bytes", savedPartInfo.Size(), maxExpected, sent)
	}
	if _, statErr := os.Stat(partPath); !os.IsNotExist(statErr) {
		t.Fatalf("expected .pasteferry-part removed after successful landing, err=%v", statErr)
	}

	// 测试孤儿临时文件清理：超过 24h 的 .pasteferry-part 和超过 1h 的 .pasteferry-tmp-* 被清理，新鲜的断点文件保留
	oldPart := filepath.Join(stagingDirB, "expired.pasteferry-part")
	freshPart := filepath.Join(stagingDirB, "fresh.pasteferry-part")
	oldTmp := filepath.Join(dirB, TempFilePrefix+"stale")
	_ = os.WriteFile(oldPart, []byte("old"), 0o600)
	_ = os.WriteFile(freshPart, []byte("fresh"), 0o600)
	_ = os.WriteFile(oldTmp, []byte("tmp"), 0o600)
	oldTime := time.Now().Add(-30 * time.Hour)
	_ = os.Chtimes(oldPart, oldTime, oldTime)
	_ = os.Chtimes(oldTmp, oldTime, oldTime)

	engB.cleanupOrphanTempFiles()
	if _, err := os.Stat(oldPart); !os.IsNotExist(err) {
		t.Fatal("expected >24h orphan .pasteferry-part to be removed")
	}
	if _, err := os.Stat(oldTmp); !os.IsNotExist(err) {
		t.Fatal("expected >1h orphan .pasteferry-tmp-* to be removed")
	}
	if _, err := os.Stat(freshPart); err != nil {
		t.Fatalf("expected fresh .pasteferry-part to be preserved for resume, err=%v", err)
	}
}

// 3. 冲突三种人工处置动作（keep_conflict / keep_original / keep_both）含同大小覆盖与双端同步收敛
func TestResolveConflictAllActions(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	// 制造相同字节长度的初始并发冲突
	_ = os.WriteFile(filepath.Join(dirA, "spec.txt"), []byte("CONTENT-FROM-AAAA!"), 0o644)
	_ = os.WriteFile(filepath.Join(dirB, "spec.txt"), []byte("CONTENT-FROM-BBBB!"), 0o644)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	deadline := time.Now().Add(15 * time.Second)
	for {
		stA := engA.Status()
		stB := engB.Status()
		ok := stA.GetActiveTransfers() == 0 && stB.GetActiveTransfers() == 0 &&
			stA.GetPendingRemoteCount() == 0 && stB.GetPendingRemoteCount() == 0 &&
			stA.GetTotalFiles() >= 2 && stB.GetTotalFiles() >= 2 &&
			(stA.GetConflictCount() > 0 || stB.GetConflictCount() > 0)
		if ok {
			var confPath string
			if stA.GetConflictCount() > 0 {
				confPath = stA.GetConflicts()[0].GetConflictPath()
			} else {
				confPath = stB.GetConflicts()[0].GetConflictPath()
			}
			_, eA := os.Stat(filepath.Join(dirA, filepath.FromSlash(confPath)))
			_, eB := os.Stat(filepath.Join(dirB, filepath.FromSlash(confPath)))
			if eA == nil && eB == nil {
				break
			}
		}
		if time.Now().After(deadline) {
			t.Fatalf("timeout: A(files=%d act=%d pend=%d conf=%d) B(files=%d act=%d pend=%d conf=%d)",
				stA.GetTotalFiles(), stA.GetActiveTransfers(), stA.GetPendingRemoteCount(), stA.GetConflictCount(),
				stB.GetTotalFiles(), stB.GetActiveTransfers(), stB.GetPendingRemoteCount(), stB.GetConflictCount())
		}
		time.Sleep(25 * time.Millisecond)
	}

	// 在持有冲突横幅的一端执行 keep_conflict：用冲突副本内容覆盖原件、原件进回收站、冲突副本删除并同步到双端
	resolver := engA
	resolverDir := dirA
	if engA.Status().GetConflictCount() == 0 {
		resolver = engB
		resolverDir = dirB
	}
	conf := resolver.Status().GetConflicts()[0]
	wantBytes, err := os.ReadFile(filepath.Join(resolverDir, filepath.FromSlash(conf.GetConflictPath())))
	if err != nil {
		t.Fatalf("read conflict copy: %v", err)
	}
	if err := resolver.ResolveConflict(conf.GetId(), "keep_conflict"); err != nil {
		t.Fatalf("ResolveConflict keep_conflict failed: %v", err)
	}

	waitUntil(t, 10*time.Second, "both A and B converged to conflict copy content and removed conflict copy", func() bool {
		bA, errA := os.ReadFile(filepath.Join(dirA, "spec.txt"))
		bB, errB := os.ReadFile(filepath.Join(dirB, "spec.txt"))
		_, cErrA := os.Stat(filepath.Join(dirA, filepath.FromSlash(conf.GetConflictPath())))
		_, cErrB := os.Stat(filepath.Join(dirB, filepath.FromSlash(conf.GetConflictPath())))
		return errA == nil && errB == nil && bytes.Equal(bA, wantBytes) && bytes.Equal(bB, wantBytes) &&
			os.IsNotExist(cErrA) && os.IsNotExist(cErrB)
	})
	if resolver.Status().GetTrashCount() == 0 {
		t.Fatal("expected replaced original moved to resolver trash on keep_conflict")
	}

	// 测试 keep_both（仅清横幅，保留两份）与 keep_original（删除冲突副本，保留原件）
	// 制造一个新冲突
	h.setLink("devA", "devB", false, false, false)
	_ = os.WriteFile(filepath.Join(dirA, "doc2.txt"), []byte("DOC2-A"), 0o644)
	_ = os.WriteFile(filepath.Join(dirB, "doc2.txt"), []byte("DOC2-B"), 0o644)
	engA.scanAndBroadcast(false)
	engB.scanAndBroadcast(false)
	h.setLink("devA", "devB", true, false, false)
	engA.PeerReady("devB")
	engB.PeerReady("devA")
	waitUntil(t, 10*time.Second, "doc2 conflict recorded and landed on both", func() bool {
		stA := engA.Status()
		stB := engB.Status()
		if stA.GetActiveTransfers() != 0 || stB.GetActiveTransfers() != 0 {
			return false
		}
		var doc2Conf string
		for _, c := range append(stA.GetConflicts(), stB.GetConflicts()...) {
			if c.GetRelPath() == "doc2.txt" {
				doc2Conf = c.GetConflictPath()
				break
			}
		}
		if doc2Conf == "" {
			return false
		}
		_, eA := os.Stat(filepath.Join(dirA, filepath.FromSlash(doc2Conf)))
		_, eB := os.Stat(filepath.Join(dirB, filepath.FromSlash(doc2Conf)))
		return eA == nil && eB == nil
	})
	var doc2Owner *Engine
	var cA *pb.SharedSpaceConflict
	for _, c := range engA.Status().GetConflicts() {
		if c.GetRelPath() == "doc2.txt" {
			doc2Owner = engA
			cA = c
			break
		}
	}
	if cA == nil {
		for _, c := range engB.Status().GetConflicts() {
			if c.GetRelPath() == "doc2.txt" {
				doc2Owner = engB
				cA = c
				break
			}
		}
	}
	if err := doc2Owner.ResolveConflict(cA.GetId(), "keep_original"); err != nil {
		t.Fatalf("keep_original failed: %v", err)
	}
	waitUntil(t, 10*time.Second, "keep_original removed conflict copy on A and B", func() bool {
		_, errA := os.Stat(filepath.Join(dirA, filepath.FromSlash(cA.GetConflictPath())))
		_, errB := os.Stat(filepath.Join(dirB, filepath.FromSlash(cA.GetConflictPath())))
		return os.IsNotExist(errA) && os.IsNotExist(errB)
	})
	// 清除双方剩余冲突横幅
	for _, eng := range []*Engine{engA, engB} {
		for _, cb := range eng.Status().GetConflicts() {
			if err := eng.ResolveConflict(cb.GetId(), "keep_both"); err != nil {
				t.Fatalf("keep_both failed: %v", err)
			}
		}
		if eng.Status().GetConflictCount() != 0 {
			t.Fatalf("expected 0 conflicts after keep_both, got %d", eng.Status().GetConflictCount())
		}
	}
}

// 4. 跨平台 Unicode NFD/NFC 组合字符（café / がっこう / 한글）与超长嵌套路径（>260 字符）
func TestUnicodeNFDNFCAndDeepLongPath(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	// 故意用 NFD 形式写入磁盘（模拟 macOS APFS/HFS+ 或 Linux 上的 NFD 文件名）
	nfdNames := []string{
		norm.NFD.String("café-报告.txt"),
		norm.NFD.String("がっこう_テスト.txt"),
		norm.NFD.String("한글문서.txt"),
	}
	for i, name := range nfdNames {
		if err := os.WriteFile(filepath.Join(dirA, name), []byte(fmt.Sprintf("unicode-%d", i)), 0o644); err != nil {
			t.Fatalf("write NFD %q: %v", name, err)
		}
	}

	// 同时构造总路径长度超过 260 字符（Windows MAX_PATH 边界）的深层嵌套文件
	deepRel := strings.Join([]string{
		"deep_level_01_aaaaaaaaaaaaaaaaaaaa",
		"deep_level_02_bbbbbbbbbbbbbbbbbbbb",
		"deep_level_03_cccccccccccccccccccc",
		"deep_level_04_dddddddddddddddddddd",
		"deep_level_05_eeeeeeeeeeeeeeeeeeee",
		"deep_level_06_ffffffffffffffffffff",
		"deep_level_07_gggggggggggggggggggg",
		"deep_level_08_hhhhhhhhhhhhhhhhhhhh",
		"final_long_path_payload.txt",
	}, "/")
	deepAbsA := filepath.Join(dirA, filepath.FromSlash(deepRel))
	if err := os.MkdirAll(filepath.Dir(deepAbsA), 0o755); err != nil {
		t.Fatalf("mkdir deep path (%d chars): %v", len(deepAbsA), err)
	}
	if err := os.WriteFile(deepAbsA, []byte("deep-ok"), 0o644); err != nil {
		t.Fatalf("write deep file (%d chars): %v", len(deepAbsA), err)
	}

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 10*time.Second, "B received all NFD/NFC unicode files and >260-char deep path", func() bool {
		for i, name := range nfdNames {
			nfc := norm.NFC.String(name)
			abs, _, err := ResolveDiskPath(dirB, nfc)
			if err != nil {
				return false
			}
			b, rErr := os.ReadFile(abs)
			if rErr != nil || string(b) != fmt.Sprintf("unicode-%d", i) {
				return false
			}
		}
		bDeep, err := os.ReadFile(filepath.Join(dirB, filepath.FromSlash(deepRel)))
		return err == nil && string(bDeep) == "deep-ok"
	})
	if engB.Status().GetConflictCount() != 0 {
		t.Fatalf("unexpected false conflict on Unicode NFD/NFC files: %+v", engB.Status().GetConflicts())
	}
}

// 5. 离线双向混合增删改重命名 + 删目录 vs 目录内新建文件 + 文件/目录同名切换并发冲突
func TestOfflineMixedMutationsDirDeleteVsChildCreateAndFileDirSwitch(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	// 初始公共数据集
	_ = os.MkdirAll(filepath.Join(dirA, "proj"), 0o755)
	_ = os.WriteFile(filepath.Join(dirA, "f-01.txt"), []byte("v1-01"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "f-02.txt"), []byte("v1-02"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "f-03.txt"), []byte("v1-03"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "f-04.txt"), []byte("v1-04"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "f-05.txt"), []byte("v1-05"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "overlap.txt"), []byte("v1-overlap"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "proj/old.txt"), []byte("old-in-proj"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "notes"), []byte("notes-file-v1"), 0o644)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 8*time.Second, "initial 8 files synced to B", func() bool {
		return engB.Status().GetTotalFiles() == 8
	})

	// 模拟离线（超过 30 秒杀软防误删保护期后的正常用户离线操作）：断开 A <-> B
	h.setLink("devA", "devB", false, false, false)
	engA.deb.ClearEchoPrefix("f-02.txt")
	engA.deb.ClearEchoPrefix("proj")
	engB.deb.ClearEchoPrefix("f-05.txt")

	// A 端离线混合变更
	_ = os.WriteFile(filepath.Join(dirA, "a-new.txt"), []byte("a-new"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "f-01.txt"), []byte("v2-01-from-A"), 0o644)
	_ = os.Remove(filepath.Join(dirA, "f-02.txt"))
	_ = os.Rename(filepath.Join(dirA, "f-03.txt"), filepath.Join(dirA, "f-03-renamed.txt"))
	_ = os.WriteFile(filepath.Join(dirA, "overlap.txt"), []byte("A-OFFLINE-EDIT"), 0o644)
	// A 端删掉整个 proj/ 目录
	_ = os.RemoveAll(filepath.Join(dirA, "proj"))
	// A 端把文件 notes 改成目录 notes/a.txt
	_ = os.Remove(filepath.Join(dirA, "notes"))
	_ = os.MkdirAll(filepath.Join(dirA, "notes"), 0o755)
	_ = os.WriteFile(filepath.Join(dirA, "notes/a.txt"), []byte("inside-notes-dir"), 0o644)

	// B 端离线混合变更
	_ = os.WriteFile(filepath.Join(dirB, "b-new.txt"), []byte("b-new"), 0o644)
	_ = os.WriteFile(filepath.Join(dirB, "f-04.txt"), []byte("v2-04-from-B"), 0o644)
	_ = os.Remove(filepath.Join(dirB, "f-05.txt"))
	_ = os.WriteFile(filepath.Join(dirB, "overlap.txt"), []byte("B-OFFLINE-EDIT"), 0o644)
	// B 端在被 A 删掉的 proj/ 目录内新建 proj/brand-new.txt
	_ = os.WriteFile(filepath.Join(dirB, "proj/brand-new.txt"), []byte("survived-child"), 0o644)
	// B 端修改了原文件 notes
	_ = os.WriteFile(filepath.Join(dirB, "notes"), []byte("NOTES-FILE-EDITED-BY-B"), 0o644)

	engA.scanAndBroadcast(false)
	engB.scanAndBroadcast(false)

	// 重新上线重连
	h.setLink("devA", "devB", true, false, false)
	engA.PeerReady("devB")
	engB.PeerReady("devA")

	var lastDiag string
	deadline := time.Now().Add(12 * time.Second)
	for {
		lastDiag = ""
		for idx, d := range []string{dirA, dirB} {
			tag := "A"
			if idx == 1 {
				tag = "B"
			}
			if b, err := os.ReadFile(filepath.Join(d, "a-new.txt")); err != nil || string(b) != "a-new" {
				lastDiag = fmt.Sprintf("%s missing a-new: %v", tag, err)
				break
			}
			if b, err := os.ReadFile(filepath.Join(d, "b-new.txt")); err != nil || string(b) != "b-new" {
				lastDiag = fmt.Sprintf("%s missing b-new: %v", tag, err)
				break
			}
			if b, err := os.ReadFile(filepath.Join(d, "f-01.txt")); err != nil || string(b) != "v2-01-from-A" {
				lastDiag = fmt.Sprintf("%s bad f-01: %q %v", tag, string(b), err)
				break
			}
			if b, err := os.ReadFile(filepath.Join(d, "f-04.txt")); err != nil || string(b) != "v2-04-from-B" {
				lastDiag = fmt.Sprintf("%s bad f-04: %q %v", tag, string(b), err)
				break
			}
			if _, err := os.Stat(filepath.Join(d, "f-02.txt")); !os.IsNotExist(err) {
				lastDiag = fmt.Sprintf("%s still has f-02", tag)
				break
			}
			if _, err := os.Stat(filepath.Join(d, "f-05.txt")); !os.IsNotExist(err) {
				lastDiag = fmt.Sprintf("%s still has f-05", tag)
				break
			}
			if b, err := os.ReadFile(filepath.Join(d, "f-03-renamed.txt")); err != nil || string(b) != "v1-03" {
				lastDiag = fmt.Sprintf("%s missing f-03-renamed: %v", tag, err)
				break
			}
			if b, err := os.ReadFile(filepath.Join(d, "proj/brand-new.txt")); err != nil || string(b) != "survived-child" {
				lastDiag = fmt.Sprintf("%s missing proj/brand-new.txt: %v", tag, err)
				break
			}
			if _, err := os.Stat(filepath.Join(d, "proj/old.txt")); !os.IsNotExist(err) {
				lastDiag = fmt.Sprintf("%s still has proj/old.txt", tag)
				break
			}
			if b, err := os.ReadFile(filepath.Join(d, "notes/a.txt")); err != nil || string(b) != "inside-notes-dir" {
				lastDiag = fmt.Sprintf("%s missing notes/a.txt: %v", tag, err)
				break
			}
			overlaps := map[string]bool{}
			notesConfFound := false
			entries, _ := os.ReadDir(d)
			for _, e := range entries {
				if strings.HasPrefix(e.Name(), "overlap") && !e.IsDir() {
					if raw, err := os.ReadFile(filepath.Join(d, e.Name())); err == nil {
						overlaps[string(raw)] = true
					}
				}
				if strings.HasPrefix(e.Name(), "notes.conflict-") && !e.IsDir() {
					if raw, err := os.ReadFile(filepath.Join(d, e.Name())); err == nil && string(raw) == "NOTES-FILE-EDITED-BY-B" {
						notesConfFound = true
					}
				}
			}
			if !overlaps["A-OFFLINE-EDIT"] || !overlaps["B-OFFLINE-EDIT"] || !notesConfFound {
				var names []string
				for _, e := range entries {
					names = append(names, e.Name())
				}
				lastDiag = fmt.Sprintf("%s overlaps=%v notesConf=%v entries=%v", tag, overlaps, notesConfFound, names)
				break
			}
		}
		if lastDiag == "" {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("timeout waiting for offline mixed convergence: %s", lastDiag)
		}
		time.Sleep(30 * time.Millisecond)
	}
}

// 6. 回收站全链路：整目录还原并同步回对端 + 原位被占自动编号还原 + FIFO 容量淘汰 + 到期 GC
func TestTrashRestoreWholeDirOccupiedNameFIFOAndExpiryGC(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	_ = os.MkdirAll(filepath.Join(dirA, "album/sub"), 0o755)
	for i := 0; i < 4; i++ {
		_ = os.WriteFile(filepath.Join(dirA, fmt.Sprintf("album/p-%d.jpg", i)), []byte(fmt.Sprintf("img-%d", i)), 0o644)
	}
	_ = os.WriteFile(filepath.Join(dirA, "album/sub/cover.jpg"), []byte("cover"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "report.txt"), []byte("OLD-REPORT"), 0o644)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 8*time.Second, "B received album(5 files) + report.txt", func() bool {
		return engB.Status().GetTotalFiles() == 6
	})

	// 1) A 删除整个 album/ 目录 → B 将整目录移入回收站
	if err := engA.DeleteEntry("album"); err != nil {
		t.Fatalf("DeleteEntry album: %v", err)
	}
	waitUntil(t, 8*time.Second, "B moved album to trash", func() bool {
		tr, _ := engB.ListTrash()
		for _, it := range tr.GetItems() {
			if it.GetRelPath() == "album" && it.GetIsDir() {
				return true
			}
		}
		return false
	})

	// 在 B 端从回收站还原整个 album/ → 5 个文件应全部复活并重新同步回 A！
	trB, _ := engB.ListTrash()
	var albumTrashID string
	for _, it := range trB.GetItems() {
		if it.GetRelPath() == "album" {
			albumTrashID = it.GetId()
			break
		}
	}
	if err := engB.RestoreTrash(albumTrashID); err != nil {
		t.Fatalf("RestoreTrash album: %v", err)
	}
	waitUntil(t, 10*time.Second, "restored album (5 files) synced back to A", func() bool {
		for i := 0; i < 4; i++ {
			if b, err := os.ReadFile(filepath.Join(dirA, fmt.Sprintf("album/p-%d.jpg", i))); err != nil || string(b) != fmt.Sprintf("img-%d", i) {
				return false
			}
		}
		b, err := os.ReadFile(filepath.Join(dirA, "album/sub/cover.jpg"))
		return err == nil && string(b) == "cover"
	})

	// 2) 删除 report.txt → 同位置放新 report.txt → 从回收站还原旧 report.txt → 自动生成 report (还原 1).txt 并同步到 A
	if err := engB.DeleteEntry("report.txt"); err != nil {
		t.Fatalf("DeleteEntry report.txt: %v", err)
	}
	_ = os.WriteFile(filepath.Join(dirB, "report.txt"), []byte("NEW-REPORT"), 0o644)
	engB.scanAndBroadcast(false)
	trB2, _ := engB.ListTrash()
	var repTrashID string
	for _, it := range trB2.GetItems() {
		if it.GetRelPath() == "report.txt" {
			repTrashID = it.GetId()
			break
		}
	}
	if err := engB.RestoreTrash(repTrashID); err != nil {
		t.Fatalf("RestoreTrash report.txt: %v", err)
	}
	waitUntil(t, 8*time.Second, "occupied restore created report (还原 1).txt on both B and A", func() bool {
		b1, err1 := os.ReadFile(filepath.Join(dirA, "report.txt"))
		b2, err2 := os.ReadFile(filepath.Join(dirA, "report (还原 1).txt"))
		return err1 == nil && string(b1) == "NEW-REPORT" && err2 == nil && string(b2) == "OLD-REPORT"
	})

	// 3) 测试回收站 FIFO 容量淘汰与到期 GC
	tm := engB.trash
	f1 := filepath.Join(t.TempDir(), "fifo1.bin")
	f2 := filepath.Join(t.TempDir(), "fifo2.bin")
	f3 := filepath.Join(t.TempDir(), "exp.bin")
	_ = os.WriteFile(f1, bytes.Repeat([]byte("1"), 600), 0o644)
	_ = os.WriteFile(f2, bytes.Repeat([]byte("2"), 600), 0o644)
	_ = os.WriteFile(f3, bytes.Repeat([]byte("3"), 200), 0o644)
	_ = tm.Empty()
	it1, err := tm.MoveToTrash(f1, "fifo1.bin", nil, "devB", "WinB", 7, 10000)
	if err != nil {
		t.Fatal(err)
	}
	time.Sleep(1100 * time.Millisecond) // 确保 DeletedAt 有先后区分
	it2, err := tm.MoveToTrash(f2, "fifo2.bin", nil, "devB", "WinB", 7, 900) // maxBytes=900 应淘汰最旧的 fifo1.bin
	if err != nil {
		t.Fatal(err)
	}
	if _, err := engB.store.GetTrash(it1.ID); err == nil {
		t.Fatal("expected oldest trash item fifo1.bin evicted by FIFO maxBytes")
	}
	if _, err := engB.store.GetTrash(it2.ID); err != nil {
		t.Fatalf("expected newest trash item fifo2.bin kept, err=%v", err)
	}
	it3, err := tm.MoveToTrash(f3, "exp.bin", nil, "devB", "WinB", 1, 10000)
	if err != nil {
		t.Fatal(err)
	}
	// 传入 2 天后的时间戳触发到期 GC
	tm.GC(time.Now().Add(48*time.Hour).Unix(), 10000)
	if _, err := engB.store.GetTrash(it3.ID); err == nil {
		t.Fatal("expected expired trash item removed by GC")
	}
}

// 7. 单边开关启停、中转升级直连自动续拉、传输中途改源文件(source_changed)、批量导入冲突策略与 >5MB 热日志暂缓
func TestToggleSwitchRelayUpgradeSourceChangedImportPoliciesAndLargeHotLog(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	_ = os.WriteFile(filepath.Join(dirA, "base.txt"), []byte("v1"), 0o644)
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 6*time.Second, "base.txt synced", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "base.txt"))
		return err == nil && string(b) == "v1"
	})

	// 1) 单边关闭 B 开关 → A 做增删改 → 再打开 B 开关，验证 B 完整追平且不冲掉 A 的变更
	enabledFalse := false
	if _, err := engB.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{Enabled: &enabledFalse}); err != nil {
		t.Fatalf("disable B: %v", err)
	}
	_ = os.WriteFile(filepath.Join(dirA, "base.txt"), []byte("v2-while-B-off"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "added-while-off.txt"), []byte("hello"), 0o644)
	engA.scanAndBroadcast(false)

	enabledTrue := true
	if _, err := engB.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{Enabled: &enabledTrue}); err != nil {
		t.Fatalf("re-enable B: %v", err)
	}
	waitUntil(t, 8*time.Second, "B caught up cleanly after re-enabling switch", func() bool {
		b1, e1 := os.ReadFile(filepath.Join(dirB, "base.txt"))
		b2, e2 := os.ReadFile(filepath.Join(dirB, "added-while-off.txt"))
		return e1 == nil && string(b1) == "v2-while-B-off" && e2 == nil && string(b2) == "hello"
	})

	// 1B) 排除 B 设备 → A 修改新增 → 重新勾选恢复 B 设备，验证 B 完整对齐
	if _, err := engA.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{SetExcludedPeers: true, ExcludedPeers: []string{"devB"}}); err != nil {
		t.Fatalf("exclude B: %v", err)
	}
	_ = os.WriteFile(filepath.Join(dirA, "while-excluded.txt"), []byte("after-reinclude"), 0o644)
	engA.scanAndBroadcast(false)
	time.Sleep(150 * time.Millisecond)
	if _, err := os.Stat(filepath.Join(dirB, "while-excluded.txt")); !os.IsNotExist(err) {
		t.Fatal("excluded peer B should not receive while-excluded.txt")
	}
	if _, err := engA.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{SetExcludedPeers: true, ExcludedPeers: nil}); err != nil {
		t.Fatalf("re-include B: %v", err)
	}
	waitUntil(t, 8*time.Second, "re-included peer B received while-excluded.txt", func() bool {
		b, e := os.ReadFile(filepath.Join(dirB, "while-excluded.txt"))
		return e == nil && string(b) == "after-reinclude"
	})

	// 2) 官方中转下 >5MB 大文件先挂起 paused_relay，切换回直连后自动拉完（无需手工点击）
	h.setLink("devA", "devB", true, true, true)
	big6M := bytes.Repeat([]byte("R"), 6<<20)
	_ = os.WriteFile(filepath.Join(dirA, "big-6m.bin"), big6M, 0o644)
	engA.scanAndBroadcast(false)
	waitUntil(t, 8*time.Second, "6MB paused on official relay", func() bool {
		return engB.Status().GetState() == "paused_relay"
	})
	h.setLink("devA", "devB", true, false, false)
	engB.PeerReady("devA")
	engB.reconcileAllPeers(false)
	waitUntil(t, 12*time.Second, "6MB auto-resumed and landed once switched back to direct", func() bool {
		fi, err := os.Stat(filepath.Join(dirB, "big-6m.bin"))
		return err == nil && fi.Size() == int64(len(big6M))
	})

	// 3) 批量导入冲突策略：ask → 报 ConflictNames 不覆写；keep_both → 自动生成 (1)；overwrite → 覆盖并同步
	extDir := t.TempDir()
	extFile := filepath.Join(extDir, "base.txt")
	_ = os.WriteFile(extFile, []byte("IMPORTED-CONTENT"), 0o644)
	respAsk, err := engA.ImportPaths([]string{extFile}, "", "ask")
	if err != nil || len(respAsk.GetConflictNames()) != 1 || respAsk.GetImportedCount() != 0 {
		t.Fatalf("expected ask to report 1 conflict and 0 imported, got %+v err=%v", respAsk, err)
	}
	respBoth, err := engA.ImportPaths([]string{extFile}, "", "keep_both")
	if err != nil || respBoth.GetImportedCount() != 1 {
		t.Fatalf("keep_both failed: %+v err=%v", respBoth, err)
	}
	waitUntil(t, 6*time.Second, "keep_both created base (1).txt and synced to B", func() bool {
		b, e := os.ReadFile(filepath.Join(dirB, "base (1).txt"))
		return e == nil && string(b) == "IMPORTED-CONTENT"
	})
	respOver, err := engA.ImportPaths([]string{extFile}, "", "overwrite")
	if err != nil || respOver.GetImportedCount() != 1 {
		t.Fatalf("overwrite failed: %+v err=%v", respOver, err)
	}
	waitUntil(t, 6*time.Second, "overwrite replaced base.txt and synced to B", func() bool {
		b, e := os.ReadFile(filepath.Join(dirB, "base.txt"))
		return e == nil && string(b) == "IMPORTED-CONTENT"
	})

	// 4) >5MB 热日志持续写入态暂缓：fromHotSnapshot=true 时不拉起同步，停写退出热态后同步终态
	hotLog := filepath.Join(dirA, "huge.log")
	hotData := bytes.Repeat([]byte("L"), 5<<20+4096)
	_ = os.WriteFile(hotLog, hotData, 0o644)
	engA.handleDebouncedPath("huge.log", true) // 热态快照回调应因 >5MiB 直接暂缓
	time.Sleep(150 * time.Millisecond)
	if _, err := os.Stat(filepath.Join(dirB, "huge.log")); !os.IsNotExist(err) {
		t.Fatal("expected >5MiB hot-writing file to be deferred during hot snapshot")
	}
	engA.handleDebouncedPath("huge.log", false) // 停写终态回调应正常同步
	waitUntil(t, 12*time.Second, "deferred >5MiB log synced once quiet", func() bool {
		fi, err := os.Stat(filepath.Join(dirB, "huge.log"))
		return err == nil && fi.Size() == int64(len(hotData))
	})

	// 5) 传输中途源文件被修改（source_changed）：流读中途篡改源文件 → 触发取消重拉并最终收敛到新版本
	var midMutated atomic.Bool
	srcPath := filepath.Join(dirA, "changing.bin")
	v1Data := bytes.Repeat([]byte("X"), 512<<10)
	v2Data := bytes.Repeat([]byte("Y"), 520<<10)
	_ = os.WriteFile(srcPath, v1Data, 0o644)
	// 用 hook 包装 devA 的 DialLAN，在写出第一个 chunk 后把 changing.bin 改成 v2Data
	origDial := engA.opts.DialLAN
	engA.opts.DialLAN = func(ctx context.Context, peerID, addr, label string) (io.WriteCloser, error) {
		wc, err := origDial(ctx, peerID, addr, label)
		if err != nil {
			return wc, err
		}
		if midMutated.CompareAndSwap(false, true) {
			return &mutateOnWriteCloser{
				WriteCloser: wc,
				onFirstWrite: func() {
					_ = os.WriteFile(srcPath, v2Data, 0o644)
					_ = os.Chtimes(srcPath, time.Now().Add(2*time.Second), time.Now().Add(2*time.Second))
					go engA.scanAndBroadcast(false)
				},
			}, nil
		}
		return wc, nil
	}
	engA.scanAndBroadcast(false)
	waitUntil(t, 12*time.Second, "changing.bin recovered from mid-stream source_changed and converged to v2Data", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "changing.bin"))
		return err == nil && bytes.Equal(b, v2Data)
	})
}

type dropAfterBytesWriteCloser struct {
	io.WriteCloser
	written int64
	limit   int64
}

func (d *dropAfterBytesWriteCloser) Write(p []byte) (int, error) {
	if d.written >= d.limit {
		_ = d.WriteCloser.Close()
		return 0, io.ErrClosedPipe
	}
	n, err := d.WriteCloser.Write(p)
	d.written += int64(n)
	if d.written >= d.limit {
		_ = d.WriteCloser.Close()
		return n, io.ErrClosedPipe
	}
	return n, err
}

type mutateOnWriteCloser struct {
	io.WriteCloser
	once         atomic.Bool
	onFirstWrite func()
}

func (m *mutateOnWriteCloser) Write(p []byte) (int, error) {
	if m.once.CompareAndSwap(false, true) && m.onFirstWrite != nil {
		m.onFirstWrite()
	}
	return m.WriteCloser.Write(p)
}

// 8. 补充测试：外置盘/共享目录拔出(paused_root)期间对端有更新，目录恢复后自动重新同步（不漏对端变更）
func TestRootUnplugRecoveryPullsPeerChanges(t *testing.T) {
	if runtime.GOOS == "windows" {
		// Windows 上 Rename 被 watcher 持有的根目录会报占用，这里先测根目录标记文件消失/恢复即可跨平台通用
	}
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	_ = os.WriteFile(filepath.Join(dirA, "init.txt"), []byte("ok"), 0o644)
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 6*time.Second, "init.txt synced", func() bool {
		_, err := os.Stat(filepath.Join(dirB, "init.txt"))
		return err == nil
	})

	// 模拟 B 端共享盘拔出（移除 .pasteferry-space-id 标记）
	marker := filepath.Join(dirB, SpaceIDFile)
	markerRaw, _ := os.ReadFile(marker)
	_ = os.Remove(marker)
	engB.checkRootAndRetries()
	if engB.Status().GetState() != "paused_root" {
		t.Fatalf("expected paused_root on B, got %s", engB.Status().GetState())
	}

	// 拔出期间 A 端写入新文件
	_ = os.WriteFile(filepath.Join(dirA, "while-unplugged.txt"), []byte("from-A"), 0o644)
	engA.scanAndBroadcast(false)
	time.Sleep(150 * time.Millisecond)

	// 恢复挂载（放回标记文件）→ checkRootAndRetries 应自动恢复并拉回 while-unplugged.txt
	_ = os.WriteFile(marker, markerRaw, 0o600)
	engB.checkRootAndRetries()
	waitUntil(t, 8*time.Second, "B auto-recovered from paused_root and pulled while-unplugged.txt", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "while-unplugged.txt"))
		return err == nil && string(b) == "from-A" && engB.Status().GetState() != "paused_root"
	})

	// 回归验证：在接收端 B 删除原本由 A 创建的文件后，两端 ListEntries 均不得残留「待同步」幽灵条目！
	if err := engB.DeleteEntry("while-unplugged.txt"); err != nil {
		t.Fatalf("DeleteEntry on B: %v", err)
	}
	waitUntil(t, 6*time.Second, "A deleted while-unplugged.txt from B delete", func() bool {
		_, err := os.Stat(filepath.Join(dirA, "while-unplugged.txt"))
		return os.IsNotExist(err)
	})
	for label, eng := range map[string]*Engine{"A": engA, "B": engB} {
		list, err := eng.ListEntries("", "")
		if err != nil {
			t.Fatalf("ListEntries %s: %v", label, err)
		}
		for _, item := range list.GetEntries() {
			if item.GetRelPath() == "while-unplugged.txt" {
				t.Fatalf("deleted file still shown as ghost entry on %s: status=%s localExists=%v", label, item.GetSyncStatus(), item.GetLocalExists())
			}
		}
	}
}

// TestScenario_MultiPeerStaleRemoteTombstoneHidden 验证多设备场景下：
// 即使本机尚未拉取过某文件（无 local_entries），只要任意对端已同步更新版本的删除墓碑，
// 另一对端残留的旧版非删除快照在 ListEntries、PendingRemoteCount 和 ForceDownload 中都必须被过滤。
func TestScenario_MultiPeerStaleRemoteTombstoneHidden(t *testing.T) {
	h := newAdvHarness(t)
	eng, _ := h.addNode("dev-B", "MacB", config.SharedSpaceModeManual)
	eng.Start()
	defer eng.Close()

	// dev-C 仍持有旧版本（deleted=false, {dev-A:1}），dev-A 已删除并推进到 {dev-A:2}
	if err := eng.store.UpsertRemote(&RemoteEntry{
		PeerID:    "dev-C",
		RelPath:   "ghost.tar.gz",
		ParentDir: "",
		Kind:      "file",
		Size:      1024,
		Version:   VersionVector{"dev-A": 1},
		Deleted:   false,
	}); err != nil {
		t.Fatalf("UpsertRemote dev-C: %v", err)
	}
	if err := eng.store.UpsertRemote(&RemoteEntry{
		PeerID:    "dev-A",
		RelPath:   "ghost.tar.gz",
		ParentDir: "",
		Kind:      "file",
		Size:      1024,
		Version:   VersionVector{"dev-A": 2},
		Deleted:   true,
	}); err != nil {
		t.Fatalf("UpsertRemote dev-A: %v", err)
	}

	resp, err := eng.ListEntries("", "")
	if err != nil {
		t.Fatalf("ListEntries: %v", err)
	}
	if len(resp.GetEntries()) != 0 {
		t.Fatalf("expected 0 ghost entries, got %d (%v)", len(resp.GetEntries()), resp.GetEntries()[0].GetRelPath())
	}
	if got := eng.Status().GetPendingRemoteCount(); got != 0 {
		t.Fatalf("expected PendingRemoteCount=0, got %d", got)
	}
	if err := eng.ForceDownload("ghost.tar.gz", true); err != ErrNotFound {
		t.Fatalf("expected ForceDownload to return ErrNotFound for tombstone-dominated entry, got %v", err)
	}
}
