package sharedspace

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

func TestPathNormAndIgnore(t *testing.T) {
	if got, err := NormalizeRelPath("a/b/../c.txt"); err != nil || got != "a/c.txt" {
		t.Fatalf("unexpected normalize result: %q %v", got, err)
	}
	for _, bad := range []string{"", "../etc/passwd", "/abs/path", `a\b`, "C:/win", "a\x00b"} {
		if _, err := NormalizeRelPath(bad); err == nil {
			t.Fatalf("expected error for %q", bad)
		}
	}
	if ok, _ := ValidateWindowsPath("a/b:c.txt"); ok {
		t.Fatal("expected colon to fail windows validation")
	}
	if ok, _ := ValidateWindowsPath("dir/CON.txt"); ok {
		t.Fatal("expected CON.txt to fail windows validation")
	}
	if ok, _ := ValidateWindowsPath("docs/报告-2026.docx"); !ok {
		t.Fatal("expected normal path to pass windows validation")
	}

	if !ShouldIgnore(".DS_Store", false) || !ShouldIgnore("sub/node_modules/a.js", false) ||
		!ShouldIgnore("~$report.docx", false) || !ShouldIgnore("app.db.wal", false) ||
		!ShouldIgnore(".git/HEAD", false) {
		t.Fatal("expected built-in ignore rules to match")
	}
	if ShouldIgnore("logs/app.log", false) {
		t.Fatal("*.log should not be silently ignored; it uses hot-writing cooldown")
	}
}

func TestVersionVectorCompare(t *testing.T) {
	a := VersionVector{"mac": 1}
	b := VersionVector{"mac": 2}
	if CompareVersions(a, b) != VersionLess {
		t.Fatal("expected a < b")
	}
	c := VersionVector{"mac": 2, "win": 1}
	if CompareVersions(c, b) != VersionGreater {
		t.Fatal("expected c > b")
	}
	d := VersionVector{"mac": 3}
	if CompareVersions(c, d) != VersionConcurrent {
		t.Fatal("expected c and d concurrent")
	}
	m := MergeVersions(c, d)
	if m["mac"] != 3 || m["win"] != 1 {
		t.Fatalf("unexpected merged version: %v", m)
	}
}

// ── 内存双节点仿真（零真实网络，直接测试协议、双表、回收站、冲突与熔断）──

type simHarness struct {
	t      *testing.T
	mu     sync.Mutex
	nodes  map[string]*Engine
	cfgs   map[string]*config.Config
	pipes  map[string]chan io.ReadCloser
	bytesX map[string]int64
}

func newSimHarness(t *testing.T) *simHarness {
	return &simHarness{
		t:      t,
		nodes:  make(map[string]*Engine),
		cfgs:   make(map[string]*config.Config),
		pipes:  make(map[string]chan io.ReadCloser),
		bytesX: make(map[string]int64),
	}
}

func (h *simHarness) addNode(id, name, mode string) (*Engine, string) {
	h.t.Helper()
	dataDir := h.t.TempDir()
	spaceDir := filepath.Join(h.t.TempDir(), "Shared-"+name)
	_ = os.MkdirAll(spaceDir, 0o755)
	cfg := config.Default()
	cfg.DeviceID = id
	cfg.DeviceName = name
	cfg.SharedSpaceEnabled = true
	cfg.SharedSpaceDir = spaceDir
	cfg.SharedSpaceSyncMode = mode
	h.cfgs[id] = &cfg

	eng, err := New(Options{
		DeviceID: id,
		DataDir:  dataDir,
		LoadConfig: func() config.Config {
			h.mu.Lock()
			defer h.mu.Unlock()
			return *h.cfgs[id]
		},
		SaveConfig: func(c config.Config) error {
			h.mu.Lock()
			defer h.mu.Unlock()
			cp := c
			h.cfgs[id] = &cp
			return nil
		},
		Send: func(targetID string, msg *pb.PeerMessage) error {
			h.mu.Lock()
			target := h.nodes[targetID]
			h.mu.Unlock()
			if target != nil {
				go target.HandleMessage(id, msg)
			}
			return nil
		},
		ListenLAN: func(peerID string) (string, func(context.Context) (io.ReadCloser, string, error), bool) {
			addr := id + ":" + newRandomID()
			ch := make(chan io.ReadCloser, 1)
			labelCh := make(chan string, 1)
			h.mu.Lock()
			h.pipes[addr] = ch
			h.pipes[addr+":label"] = nil
			h.mu.Unlock()
			return addr, func(ctx context.Context) (io.ReadCloser, string, error) {
				select {
				case rc := <-ch:
					lbl := <-labelCh
					return rc, lbl, nil
				case <-ctx.Done():
					return nil, "", ctx.Err()
				}
			}, true
		},
		DialLAN: func(ctx context.Context, targetID, addr, label string) (io.WriteCloser, error) {
			pr, pw := io.Pipe()
			h.mu.Lock()
			target := h.nodes[targetID]
			h.mu.Unlock()
			if target == nil {
				_ = pr.Close()
				_ = pw.Close()
				return nil, fmt.Errorf("missing target")
			}
			go target.deliverPullStream(id, label, pr)
			return &countingWriteCloser{wc: pw, onBytes: func(n int64) {
				h.mu.Lock()
				h.bytesX[id] += n
				h.mu.Unlock()
			}}, nil
		},
		Peer: func(peerID string) PeerInfo {
			h.mu.Lock()
			defer h.mu.Unlock()
			c := h.cfgs[peerID]
			if c == nil {
				return PeerInfo{ID: peerID}
			}
			return PeerInfo{
				ID:        peerID,
				Name:      c.DeviceName,
				Platform:  "darwin",
				Online:    true,
				Connected: true,
				Supported: true,
				Enabled:   c.SharedSpaceEnabled,
			}
		},
		PairedPeers: func() []PeerInfo {
			h.mu.Lock()
			defer h.mu.Unlock()
			var list []PeerInfo
			for pid, c := range h.cfgs {
				if pid == id {
					continue
				}
				list = append(list, PeerInfo{
					ID:        pid,
					Name:      c.DeviceName,
					Platform:  "darwin",
					Online:    true,
					Connected: true,
					Supported: true,
					Enabled:   c.SharedSpaceEnabled,
				})
			}
			return list
		},
	})
	if err != nil {
		h.t.Fatalf("New engine failed: %v", err)
	}
	eng.deb.debounceWindow = 60 * time.Millisecond
	eng.deb.stabilityDelay = 20 * time.Millisecond
	eng.deb.avGuard = 200 * time.Millisecond
	h.mu.Lock()
	h.nodes[id] = eng
	h.mu.Unlock()
	return eng, spaceDir
}

type countingWriteCloser struct {
	wc      io.WriteCloser
	onBytes func(int64)
}

func (c *countingWriteCloser) Write(p []byte) (int, error) {
	n, err := c.wc.Write(p)
	if n > 0 && c.onBytes != nil {
		c.onBytes(int64(n))
	}
	return n, err
}

func (c *countingWriteCloser) Close() error { return c.wc.Close() }

func waitUntil(t *testing.T, timeout time.Duration, desc string, cond func() bool) {
	t.Helper()
	deadline := time.Now().Add(timeout)
	for time.Now().Before(deadline) {
		if cond() {
			return
		}
		time.Sleep(40 * time.Millisecond)
	}
	t.Fatalf("timeout waiting for: %s", desc)
}

func TestTwoNodeSyncDeleteTrashRestoreAndUnionMerge(t *testing.T) {
	h := newSimHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	// 在开启前，A 已有 preA.txt，B 为空：验证首次连接做 Union Merge 绝不删 A 的文件
	if err := os.WriteFile(filepath.Join(dirA, "preA.txt"), []byte("hello from A"), 0o644); err != nil {
		t.Fatal(err)
	}
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 6*time.Second, "preA.txt synced to B", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "preA.txt"))
		return err == nil && string(b) == "hello from A"
	})

	// A 主动删除 preA.txt → B 同步删除并自动移入专属回收站
	if err := engA.DeleteEntry("preA.txt"); err != nil {
		t.Fatal(err)
	}
	waitUntil(t, 6*time.Second, "preA.txt moved to B trash", func() bool {
		_, statErr := os.Stat(filepath.Join(dirB, "preA.txt"))
		trash, _ := engB.ListTrash()
		return os.IsNotExist(statErr) && len(trash.GetItems()) >= 1
	})

	// 从 B 的回收站一键还原 → 重新同步回 A
	trash, _ := engB.ListTrash()
	if err := engB.RestoreTrash(trash.GetItems()[0].GetId()); err != nil {
		t.Fatal(err)
	}
	waitUntil(t, 6*time.Second, "preA.txt restored back to A", func() bool {
		b, err := os.ReadFile(filepath.Join(dirA, "preA.txt"))
		return err == nil && string(b) == "hello from A"
	})
}

func TestConcurrentConflictPreservesBoth(t *testing.T) {
	h := newSimHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeManual)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeManual)

	if err := os.WriteFile(filepath.Join(dirA, "doc.txt"), []byte("v1"), 0o644); err != nil {
		t.Fatal(err)
	}
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	// 先手动同步一次让两边都拿到 v1
	engA.runExplicitSync()
	time.Sleep(150 * time.Millisecond)
	engB.runExplicitSync()
	waitUntil(t, 5*time.Second, "B received v1", func() bool {
		if engB.Status().GetTotalFiles() != 1 || engB.Status().GetActiveTransfers() != 0 {
			return false
		}
		b, err := os.ReadFile(filepath.Join(dirB, "doc.txt"))
		return err == nil && string(b) == "v1"
	})

	// 模拟离线/手动间隔内两边同时改 doc.txt
	_ = os.WriteFile(filepath.Join(dirA, "doc.txt"), []byte("edit by A"), 0o644)
	_ = os.WriteFile(filepath.Join(dirB, "doc.txt"), []byte("edit by B"), 0o644)
	engA.scanAndBroadcast(false)
	engB.scanAndBroadcast(false)
	time.Sleep(150 * time.Millisecond)
	engA.reconcileAllPeers(false)
	engB.reconcileAllPeers(false)

	deadline := time.Now().Add(5 * time.Second)
	for {
		hasBoth := func(dir string) bool {
			entries, _ := os.ReadDir(dir)
			vals := map[string]bool{}
			for _, e := range entries {
				if strings.HasPrefix(e.Name(), "doc") && !e.IsDir() {
					if raw, err := os.ReadFile(filepath.Join(dir, e.Name())); err == nil {
						vals[string(raw)] = true
					}
				}
			}
			return vals["edit by A"] && vals["edit by B"]
		}
		if hasBoth(dirA) && hasBoth(dirB) && (engA.Status().GetConflictCount() > 0 || engB.Status().GetConflictCount() > 0) {
			break
		}
		if time.Now().After(deadline) {
			dump := func(dir string) map[string]string {
				m := map[string]string{}
				entries, _ := os.ReadDir(dir)
				for _, e := range entries {
					if !e.IsDir() && strings.HasPrefix(e.Name(), "doc") {
						b, _ := os.ReadFile(filepath.Join(dir, e.Name()))
						m[e.Name()] = string(b)
					}
				}
				return m
			}
			t.Fatalf("timeout: dirA=%v dirB=%v confA=%d confB=%d", dump(dirA), dump(dirB), engA.Status().GetConflictCount(), engB.Status().GetConflictCount())
		}
		time.Sleep(25 * time.Millisecond)
	}
}

func TestMassDeleteCircuitBreakerAndImportCopy(t *testing.T) {
	h := newSimHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeManual)

	// 创建 60 个文件
	for i := 0; i < 60; i++ {
		_ = os.WriteFile(filepath.Join(dirA, fmt.Sprintf("f-%02d.txt", i)), []byte("data"), 0o644)
	}
	engA.Start()
	defer engA.Close()
	waitUntil(t, 3*time.Second, "60 files indexed", func() bool {
		return engA.Status().GetTotalFiles() == 60
	})

	// 一次性删掉 55 个文件 → 触发批量误删熔断，暂停同步
	for i := 0; i < 55; i++ {
		_ = os.Remove(filepath.Join(dirA, fmt.Sprintf("f-%02d.txt", i)))
	}
	engA.scanAndBroadcast(false)
	st := engA.Status()
	if !st.GetCircuitBreaker().GetTriggered() || st.GetState() != "paused_circuit_breaker" {
		t.Fatalf("expected circuit breaker triggered, got state=%s cb=%+v", st.GetState(), st.GetCircuitBreaker())
	}

	// 确认熔断删除后恢复正常
	st = engA.ConfirmCircuitBreaker(true)
	if st.GetCircuitBreaker().GetTriggered() {
		t.Fatal("expected circuit breaker cleared after confirmation")
	}

	// 验证 ImportPaths 是复制而不是移走源文件
	extFile := filepath.Join(t.TempDir(), "outside.txt")
	_ = os.WriteFile(extFile, []byte("keep me"), 0o644)
	resp, err := engA.ImportPaths([]string{extFile}, "", "overwrite")
	if err != nil || resp.GetImportedCount() != 1 {
		t.Fatalf("ImportPaths failed: resp=%+v err=%v", resp, err)
	}
	if _, err := os.Stat(extFile); err != nil {
		t.Fatal("original file must still exist after import (copy, never move)")
	}
	got, err := os.ReadFile(filepath.Join(dirA, "outside.txt"))
	if err != nil || !bytes.Equal(got, []byte("keep me")) {
		t.Fatalf("imported file mismatch: %q %v", string(got), err)
	}
}
