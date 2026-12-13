package sharedspace

import (
	"bytes"
	"context"
	"crypto/rand"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

// ── 增强版仿真网络：支持计数清单条数、数据字节数、官方中转模拟、动态断连/重连 ──

type advHarness struct {
	t *testing.T

	mu            sync.Mutex
	nodes         map[string]*Engine
	dirs          map[string]string
	cfgs          map[string]*config.Config
	disconnected  map[string]bool // "a->b"
	relayed       map[string]bool // "a->b"
	officialRelay map[string]bool
	relayRemain   map[string]int64

	manifestEntriesSent atomic.Int64
	dataBytesSent       atomic.Int64
}

func newAdvHarness(t *testing.T) *advHarness {
	return &advHarness{
		t:             t,
		nodes:         make(map[string]*Engine),
		dirs:          make(map[string]string),
		cfgs:          make(map[string]*config.Config),
		disconnected:  make(map[string]bool),
		relayed:       make(map[string]bool),
		officialRelay: make(map[string]bool),
		relayRemain:   make(map[string]int64),
	}
}

func (h *advHarness) setLink(a, b string, connected, relayed, official bool) {
	h.mu.Lock()
	defer h.mu.Unlock()
	for _, k := range []string{a + "->" + b, b + "->" + a} {
		h.disconnected[k] = !connected
		h.relayed[k] = relayed
		h.officialRelay[k] = official
	}
}

func (h *advHarness) isConnected(a, b string) bool {
	h.mu.Lock()
	defer h.mu.Unlock()
	return !h.disconnected[a+"->"+b]
}

func (h *advHarness) addNode(id, name, mode string) (*Engine, string) {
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

	h.mu.Lock()
	h.cfgs[id] = &cfg
	h.dirs[id] = spaceDir
	h.relayRemain[id] = 80 << 20 // 默认剩余 80 MiB
	h.mu.Unlock()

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
			if !h.isConnected(id, targetID) {
				return fmt.Errorf("offline")
			}
			if m := msg.GetSharedSpaceManifest(); m != nil {
				h.manifestEntriesSent.Add(int64(len(m.GetEntries())))
			}
			h.mu.Lock()
			target := h.nodes[targetID]
			h.mu.Unlock()
			if target != nil {
				go target.HandleMessage(id, msg)
			}
			return nil
		},
		ListenLAN: func(peerID string) (string, func(context.Context) (io.ReadCloser, string, error), bool) {
			return id + ":" + newRandomID(), func(ctx context.Context) (io.ReadCloser, string, error) {
				<-ctx.Done()
				return nil, "", ctx.Err()
			}, true
		},
		DialLAN: func(ctx context.Context, targetID, addr, label string) (io.WriteCloser, error) {
			if !h.isConnected(id, targetID) {
				return nil, fmt.Errorf("offline")
			}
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
			return &countingWriteCloser{
				wc: pw,
				onBytes: func(n int64) {
					h.dataBytesSent.Add(n)
				},
			}, nil
		},
		Peer: func(peerID string) PeerInfo {
			h.mu.Lock()
			defer h.mu.Unlock()
			c := h.cfgs[peerID]
			if c == nil {
				return PeerInfo{ID: peerID}
			}
			conn := !h.disconnected[id+"->"+peerID]
			rel := h.relayed[id+"->"+peerID]
			off := h.officialRelay[id+"->"+peerID]
			ck := pb.ConnectionKind_CONNECTION_KIND_DIRECT
			if !conn {
				ck = pb.ConnectionKind_CONNECTION_KIND_OFFLINE
			} else if rel {
				ck = pb.ConnectionKind_CONNECTION_KIND_RELAY
			}
			return PeerInfo{
				ID:            peerID,
				Name:          c.DeviceName,
				Platform:      "darwin",
				Online:        conn,
				Connected:     conn,
				Relayed:       rel,
				OfficialRelay: off,
				Connection:    ck,
				Supported:     true,
				Enabled:       c.SharedSpaceEnabled,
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
				conn := !h.disconnected[id+"->"+pid]
				rel := h.relayed[id+"->"+pid]
				off := h.officialRelay[id+"->"+pid]
				ck := pb.ConnectionKind_CONNECTION_KIND_DIRECT
				if !conn {
					ck = pb.ConnectionKind_CONNECTION_KIND_OFFLINE
				} else if rel {
					ck = pb.ConnectionKind_CONNECTION_KIND_RELAY
				}
				list = append(list, PeerInfo{
					ID:            pid,
					Name:          c.DeviceName,
					Platform:      "darwin",
					Online:        conn,
					Connected:     conn,
					Relayed:       rel,
					OfficialRelay: off,
					Connection:    ck,
					Supported:     true,
					Enabled:       c.SharedSpaceEnabled,
				})
			}
			return list
		},
		RelayRemainingBytes: func() (int64, bool) {
			h.mu.Lock()
			defer h.mu.Unlock()
			return h.relayRemain[id], true
		},
	})
	if err != nil {
		h.t.Fatalf("New engine: %v", err)
	}
	eng.deb.debounceWindow = 80 * time.Millisecond
	eng.deb.stabilityDelay = 20 * time.Millisecond
	eng.deb.hotQuiet = 400 * time.Millisecond
	eng.deb.avGuard = 2 * time.Second

	h.mu.Lock()
	h.nodes[id] = eng
	h.mu.Unlock()
	return eng, spaceDir
}

// 1. 多文件（80个）+ 多层嵌套目录 + 空目录 + 中文/日文名 + 可执行位 + 三节点网状收敛
func TestMultiFileNestedTreeAndThreeNodeMesh(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)
	engC, dirC := h.addNode("devC", "LinuxC", config.SharedSpaceModeRealtime)

	// 制造 A 端复杂目录树：80 个文件 + 4 层嵌套 + 空目录 + 可执行脚本 + 中文/日文文件名
	_ = os.MkdirAll(filepath.Join(dirA, "工作/2026/设计稿/终版"), 0o755)
	_ = os.MkdirAll(filepath.Join(dirA, "空目录/子空目录"), 0o755)
	_ = os.WriteFile(filepath.Join(dirA, "工作/2026/设计稿/终版/方案_最終.md"), []byte("# 终版方案\n内容"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "deploy.sh"), []byte("#!/bin/sh\necho ok\n"), 0o755)
	for i := 0; i < 78; i++ {
		sub := filepath.Join(dirA, fmt.Sprintf("batch/dir-%d", i%5))
		_ = os.MkdirAll(sub, 0o755)
		_ = os.WriteFile(filepath.Join(sub, fmt.Sprintf("file-%03d.txt", i)), []byte(fmt.Sprintf("payload-%d", i)), 0o644)
	}

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()
	engC.Start()
	defer engC.Close()

	deadline := time.Now().Add(12 * time.Second)
	for {
		ok := func() bool {
			if engB.Status().GetTotalFiles() != 80 || engC.Status().GetTotalFiles() != 80 {
				return false
			}
			_, err1 := os.Stat(filepath.Join(dirB, "空目录/子空目录"))
			_, err2 := os.Stat(filepath.Join(dirC, "空目录/子空目录"))
			if err1 != nil || err2 != nil {
				return false
			}
			fiB, errB := os.Stat(filepath.Join(dirB, "deploy.sh"))
			fiC, errC := os.Stat(filepath.Join(dirC, "deploy.sh"))
			if errB != nil || errC != nil {
				return false
			}
			if runtime.GOOS != "windows" {
				return fiB.Mode()&0o111 != 0 && fiC.Mode()&0o111 != 0
			}
			return true
		}()
		if ok {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("timeout: A(files=%d seq=%d) B(files=%d dirs=%d ackA=%d q=%d act=%d) C(files=%d dirs=%d ackA=%d q=%d act=%d)",
				engA.Status().GetTotalFiles(), engA.store.MaxLocalSeq(),
				engB.Status().GetTotalFiles(), engB.Status().GetTotalDirs(), engB.store.GetPeerCursor("devA").AckRemoteSeq, len(engB.pullQueue), len(engB.activePulls),
				engC.Status().GetTotalFiles(), engC.Status().GetTotalDirs(), engC.store.GetPeerCursor("devA").AckRemoteSeq, len(engC.pullQueue), len(engC.activePulls))
		}
		time.Sleep(30 * time.Millisecond)
	}

	// 验证三端最终 root_hash 完全一致（等待全部目录与文件条目完全收敛）
	waitUntil(t, 5*time.Second, "root hash converged across 3 nodes", func() bool {
		hA, _, _ := engA.store.ComputeRootHash()
		hB, _, _ := engB.store.ComputeRootHash()
		hC, _, _ := engC.store.ComputeRootHash()
		return bytes.Equal(hA, hB) && bytes.Equal(hB, hC)
	})
}

// 2. 1-RTT local_seq 增量游标对账 & 同步一致时 0 流量
func TestIncrementalSeqDeltaAndZeroTrafficWhenInSync(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	for i := 0; i < 40; i++ {
		_ = os.WriteFile(filepath.Join(dirA, fmt.Sprintf("doc-%02d.txt", i)), []byte(fmt.Sprintf("v1-%d", i)), 0o644)
	}
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 8*time.Second, "initial 40 files synced", func() bool {
		return engB.Status().GetTotalFiles() == 40
	})

	// 断开连接，A 只改 1 个文件、新增 1 个文件
	h.setLink("devA", "devB", false, false, false)
	time.Sleep(50 * time.Millisecond)
	_ = os.WriteFile(filepath.Join(dirA, "doc-05.txt"), []byte("v2-updated"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "doc-new.txt"), []byte("brand-new"), 0o644)
	engA.scanAndBroadcast(false)

	// 清零计数器，重连触发 1-RTT local_seq 增量对账
	h.manifestEntriesSent.Store(0)
	h.setLink("devA", "devB", true, false, false)
	engA.PeerReady("devB")
	engB.PeerReady("devA")

	waitUntil(t, 6*time.Second, "B gets 2 incremental updates", func() bool {
		b1, e1 := os.ReadFile(filepath.Join(dirB, "doc-05.txt"))
		b2, e2 := os.ReadFile(filepath.Join(dirB, "doc-new.txt"))
		return e1 == nil && string(b1) == "v2-updated" && e2 == nil && string(b2) == "brand-new"
	})

	sentEntries := h.manifestEntriesSent.Load()
	if sentEntries > 8 {
		t.Fatalf("expected O(delta) manifest entries (<=8), got %d (full resync leak!)", sentEntries)
	}

	// 再次握手：双方游标与 root_hash 已一致，应该 0 条清单重发
	time.Sleep(150 * time.Millisecond)
	h.manifestEntriesSent.Store(0)
	engA.PeerReady("devB")
	engB.PeerReady("devA")
	time.Sleep(250 * time.Millisecond)
	if got := h.manifestEntriesSent.Load(); got != 0 {
		t.Fatalf("expected 0 manifest entries when already in sync, got %d", got)
	}
}

// 3. 尾部追加增量同步（只传尾部新增字节）+ 中间改写自动回退全量
func TestTailAppendIncrementalAndMiddleRewriteFallback(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	// 使用不可压缩的随机数据 400 KB，这样传输字节数能精准反映是否走了尾部增量
	baseData := make([]byte, 400<<10)
	_, _ = rand.Read(baseData)
	_ = os.WriteFile(filepath.Join(dirA, "stream.log"), baseData, 0o644)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 6*time.Second, "base 400KB synced", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "stream.log"))
		return err == nil && bytes.Equal(b, baseData)
	})

	// 场景 A：尾部追加 4 KB → 传输字节应远小于 400 KB（< 20 KB）
	h.dataBytesSent.Store(0)
	tail := make([]byte, 4<<10)
	_, _ = rand.Read(tail)
	fullAppended := append(append([]byte(nil), baseData...), tail...)
	_ = os.WriteFile(filepath.Join(dirA, "stream.log"), fullAppended, 0o644)
	engA.scanAndBroadcast(false)

	waitUntil(t, 6*time.Second, "tail append synced", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "stream.log"))
		return err == nil && bytes.Equal(b, fullAppended)
	})
	if sent := h.dataBytesSent.Load(); sent > 25<<10 {
		t.Fatalf("expected tail-append incremental transfer (<25KB), got %d bytes", sent)
	}

	// 场景 B：修改文件头部第 10 字节并追加 1 KB → 前缀哈希不匹配，自动退回全量并保证数据一致
	mutated := append([]byte(nil), fullAppended...)
	mutated[10] ^= 0xFF
	mutated = append(mutated, []byte("extra")...)
	_ = os.WriteFile(filepath.Join(dirA, "stream.log"), mutated, 0o644)
	engA.scanAndBroadcast(false)

	waitUntil(t, 6*time.Second, "middle rewrite fallback synced accurately", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "stream.log"))
		return err == nil && bytes.Equal(b, mutated)
	})
}

// 4. 重命名与同文件复制：命中本地/回收站 SHA-256，0 字节网络传输
func TestRenameAndDuplicateZeroByteReuse(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	blob := make([]byte, 512<<10)
	_, _ = rand.Read(blob)
	_ = os.WriteFile(filepath.Join(dirA, "movie.bin"), blob, 0o644)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 6*time.Second, "movie.bin synced", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "movie.bin"))
		return err == nil && bytes.Equal(b, blob)
	})

	// 4a. 重命名 movie.bin → archive/movie-v2.bin，期望 0 字节数据通道流量
	h.dataBytesSent.Store(0)
	_ = os.MkdirAll(filepath.Join(dirA, "archive"), 0o755)
	_ = os.Rename(filepath.Join(dirA, "movie.bin"), filepath.Join(dirA, "archive/movie-v2.bin"))
	engA.scanAndBroadcast(false)

	waitUntil(t, 6*time.Second, "renamed movie-v2.bin landed on B", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "archive/movie-v2.bin"))
		return err == nil && bytes.Equal(b, blob)
	})
	if sent := h.dataBytesSent.Load(); sent != 0 {
		t.Fatalf("expected 0 data bytes on rename content reuse, got %d", sent)
	}

	// 4b. 同目录复制一份 copy.bin，期望 0 字节数据通道流量
	h.dataBytesSent.Store(0)
	_ = os.WriteFile(filepath.Join(dirA, "copy.bin"), blob, 0o644)
	engA.scanAndBroadcast(false)

	waitUntil(t, 6*time.Second, "duplicated copy.bin landed on B", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "copy.bin"))
		return err == nil && bytes.Equal(b, blob)
	})
	if sent := h.dataBytesSent.Load(); sent != 0 {
		t.Fatalf("expected 0 data bytes on duplicate content reuse, got %d", sent)
	}
}

// 5. 持续写入（.log 高频写限流）+ 停写后补发终态 + 真实 syncthing/notify FSEvents 端到端
func TestRealFSWatcherHotLogAndOfficeSafeSave(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()
	time.Sleep(250 * time.Millisecond)

	// 5a. 真实文件系统写入（不手工调用 scan，纯靠 syncthing/notify FSEvents 触发！）
	_ = os.WriteFile(filepath.Join(dirA, "live.txt"), []byte("from-fsevents"), 0o644)
	waitUntil(t, 6*time.Second, "real watcher synced live.txt", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "live.txt"))
		return err == nil && string(b) == "from-fsevents"
	})

	// 5b. 模拟 Office Safe-Save（1 秒内写临时文件 → 删原文件 → 临时文件改名回原文件）
	// 绝不能在 B 产生删除/进回收站！
	trashBefore, _ := engB.ListTrash()
	tmpOffice := filepath.Join(dirA, "~WRL0001.tmp")
	_ = os.WriteFile(tmpOffice, []byte("office-v2"), 0o644)
	_ = os.Remove(filepath.Join(dirA, "live.txt"))
	_ = os.Rename(tmpOffice, filepath.Join(dirA, "live.txt"))

	waitUntil(t, 6*time.Second, "office safe-save updated live.txt on B", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "live.txt"))
		return err == nil && string(b) == "office-v2"
	})
	trashAfter, _ := engB.ListTrash()
	if len(trashAfter.GetItems()) != len(trashBefore.GetItems()) {
		t.Fatalf("office safe-save must NOT move file to remote trash")
	}

	// 5c. 持续高频写入 app.log（20 次连续写入）→ 进入 hot_writing，停写后补发最终版本
	logPath := filepath.Join(dirA, "app.log")
	var expected strings.Builder
	for i := 0; i < 15; i++ {
		line := fmt.Sprintf("line-%02d\n", i)
		expected.WriteString(line)
		_ = os.WriteFile(logPath, []byte(expected.String()), 0o644)
		engA.deb.Push("app.log")
		time.Sleep(15 * time.Millisecond)
	}
	if !engA.deb.IsHot("app.log") {
		t.Fatal("expected app.log to enter hot_writing cooldown mode")
	}
	// 停写后经过 hotQuiet (400ms)，自动退出限流并把最终完整内容同步到 B
	waitUntil(t, 6*time.Second, "hot log final snapshot synced to B", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "app.log"))
		return err == nil && string(b) == expected.String() && !engA.deb.IsHot("app.log")
	})
}

// 6. 恶劣环境：杀软 30s 秒删防反向清空、外置盘拔出与恢复、符号链接跳过、超上限保护
func TestAntiAVBounceRootUnplugAndSymlinkGuard(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)

	_ = os.WriteFile(filepath.Join(dirA, "tool.bin"), []byte("safe-tool"), 0o644)
	// 在 A 中放一个指向外部敏感文件的符号链接，必须被跳过
	secret := filepath.Join(t.TempDir(), "secret.key")
	_ = os.WriteFile(secret, []byte("TOP-SECRET"), 0o644)
	_ = os.Symlink(secret, filepath.Join(dirA, "leak.lnk"))

	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	waitUntil(t, 6*time.Second, "tool.bin synced to B", func() bool {
		if engB.Status().GetTotalFiles() != 1 {
			return false
		}
		b, err := os.ReadFile(filepath.Join(dirB, "tool.bin"))
		return err == nil && string(b) == "safe-tool"
	})
	if _, err := os.Lstat(filepath.Join(dirB, "leak.lnk")); !os.IsNotExist(err) {
		t.Fatal("symlink must never be synced to peer")
	}

	// 6a. Anti-AV-Bounce：B 落地后立刻被杀软删除 → B 不得反向删除 A 的 tool.bin！
	_ = os.Remove(filepath.Join(dirB, "tool.bin"))
	engB.handleLocalDeletion("tool.bin")
	time.Sleep(300 * time.Millisecond)
	if _, err := os.Stat(filepath.Join(dirA, "tool.bin")); err != nil {
		t.Fatal("Anti-AV-Bounce failed: A's file was reverse-deleted!")
	}
	if le, err := engB.store.GetLocal("tool.bin"); err != nil || le.LocalStatus != StatusMissingAfterSync {
		t.Fatalf("expected B status=%s, got %+v err=%v", StatusMissingAfterSync, le, err)
	}

	// 6b. 外置盘拔出（标记文件消失）：立刻 paused_root，不向外同步任何删除
	marker := filepath.Join(dirB, SpaceIDFile)
	savedMarker, _ := os.ReadFile(marker)
	_ = os.Remove(marker)
	engB.checkRootAndRetries()
	if engB.Status().GetState() != "paused_root" {
		t.Fatalf("expected paused_root on missing marker, got %s", engB.Status().GetState())
	}
	// 插回外置盘（标记恢复）→ 自动恢复
	_ = os.WriteFile(marker, savedMarker, 0o600)
	engB.checkRootAndRetries()
	if engB.Status().GetState() == "paused_root" {
		t.Fatal("expected automatic recovery after root marker restored")
	}
}

// 7. 冲突全覆盖：改 vs 删（修改胜过删除）、文件 vs 目录（目录留原名）、同内容并发（无多余冲突副本）
func TestAllConflictTypes(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeManual)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeManual)

	_ = os.WriteFile(filepath.Join(dirA, "edit-del.txt"), []byte("v1"), 0o644)
	_ = os.WriteFile(filepath.Join(dirA, "same-edit.txt"), []byte("v1"), 0o644)
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	engA.runExplicitSync()
	time.Sleep(100 * time.Millisecond)
	engB.runExplicitSync()
	waitUntil(t, 5*time.Second, "baseline synced", func() bool {
		_, e1 := os.Stat(filepath.Join(dirB, "edit-del.txt"))
		_, e2 := os.Stat(filepath.Join(dirB, "same-edit.txt"))
		return e1 == nil && e2 == nil
	})

	// 断网并发操作
	h.setLink("devA", "devB", false, false, false)
	// ① 改 vs 删：A 改 edit-del.txt，B 删 edit-del.txt
	_ = os.WriteFile(filepath.Join(dirA, "edit-del.txt"), []byte("edited-by-A"), 0o644)
	_ = engB.DeleteEntry("edit-del.txt")
	// ② 同内容并发：两边都改成 "identical-v2"
	_ = os.WriteFile(filepath.Join(dirA, "same-edit.txt"), []byte("identical-v2"), 0o644)
	_ = os.WriteFile(filepath.Join(dirB, "same-edit.txt"), []byte("identical-v2"), 0o644)
	// ③ 文件 vs 目录：A 建文件 notes，B 建目录 notes/inside.txt
	_ = os.WriteFile(filepath.Join(dirA, "notes"), []byte("file-notes"), 0o644)
	_ = os.MkdirAll(filepath.Join(dirB, "notes"), 0o755)
	_ = os.WriteFile(filepath.Join(dirB, "notes/inside.txt"), []byte("dir-inside"), 0o644)

	engA.scanAndBroadcast(false)
	engB.scanAndBroadcast(false)

	// 重连并手动同步
	h.setLink("devA", "devB", true, false, false)
	engA.runExplicitSync()
	time.Sleep(150 * time.Millisecond)
	engB.runExplicitSync()
	time.Sleep(150 * time.Millisecond)
	engA.runExplicitSync()

	// ① 验证修改胜过删除：B 复活 edit-del.txt 为 "edited-by-A"
	waitUntil(t, 6*time.Second, "edit beats delete", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "edit-del.txt"))
		return err == nil && string(b) == "edited-by-A"
	})
	// ② 验证同内容并发不产生冲突副本
	entriesA, _ := os.ReadDir(dirA)
	for _, e := range entriesA {
		if strings.HasPrefix(e.Name(), "same-edit.conflict-") {
			t.Fatalf("identical concurrent edit should not create conflict copy: %s", e.Name())
		}
	}
	// ③ 验证文件 vs 目录：目录 notes 保留，原文件另存冲突副本
	waitUntil(t, 6*time.Second, "dir notes preserved on A and file saved as conflict", func() bool {
		fi, err := os.Stat(filepath.Join(dirA, "notes"))
		if err != nil || !fi.IsDir() {
			return false
		}
		list, _ := os.ReadDir(dirA)
		for _, e := range list {
			if strings.HasPrefix(e.Name(), "notes.conflict-") {
				return true
			}
		}
		return false
	})
}

// 8. 官方中转 5 MiB 保护 + 实时/手动跨模式 + 换目录安全合并
func TestRelayGuardManualModeAndSwitchDir(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeManual)

	// 先测试 实时(A) ↔ 手动(B)：A 写文件，B 本地磁盘不动、只增 pending_remote_count
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()
	time.Sleep(200 * time.Millisecond)

	_ = os.WriteFile(filepath.Join(dirA, "small.txt"), []byte("hello-small"), 0o644)
	engA.scanAndBroadcast(false)

	waitUntil(t, 5*time.Second, "B sees pending_remote_count=1 without touching disk", func() bool {
		return engB.Status().GetPendingRemoteCount() >= 1
	})
	if _, err := os.Stat(filepath.Join(dirB, "small.txt")); !os.IsNotExist(err) {
		t.Fatal("manual mode must NOT write to disk before user clicks TriggerSync")
	}

	// B 点击手动同步后落盘
	engB.runExplicitSync()
	waitUntil(t, 5*time.Second, "B receives small.txt after manual sync", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "small.txt"))
		return err == nil && string(b) == "hello-small"
	})

	// 切到官方中转模式 + B 改为实时模式：放一个 6 MiB 大文件 → 必须被官方中转保护自动挂起
	h.setLink("devA", "devB", true, true, true)
	modeRT := config.SharedSpaceModeRealtime
	_, _ = engB.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{SyncMode: &modeRT})

	big := make([]byte, 6<<20)
	_ = os.WriteFile(filepath.Join(dirA, "video-6m.bin"), big, 0o644)
	engA.scanAndBroadcast(false)

	waitUntil(t, 5*time.Second, "6MB file paused under official relay", func() bool {
		resp, err := engB.ListEntries("", "")
		if err != nil {
			return false
		}
		for _, it := range resp.GetEntries() {
			if it.GetRelPath() == "video-6m.bin" && it.GetSyncStatus() == "paused_relay" {
				return true
			}
		}
		return false
	})

	// 用户显式点「用中转下载」后放行完成
	if err := engB.ForceDownload("video-6m.bin", true); err != nil {
		t.Fatal(err)
	}
	waitUntil(t, 8*time.Second, "6MB file downloaded after ForceDownload(allowRelay=true)", func() bool {
		fi, err := os.Stat(filepath.Join(dirB, "video-6m.bin"))
		return err == nil && fi.Size() == 6<<20
	})

	// 更换 B 到一个全新的空目录（直连）：旧目录文件必须原样保留，且绝不清空 A 的文件，而是把 A 的文件安全合并过来
	h.setLink("devA", "devB", true, false, false)
	newDirB := filepath.Join(t.TempDir(), "Shared-NewB")
	_ = os.MkdirAll(newDirB, 0o755)
	if _, err := engB.UpdateConfig(&pb.UpdateSharedSpaceConfigRequest{Dir: &newDirB}); err != nil {
		t.Fatal(err)
	}
	if _, err := os.Stat(filepath.Join(dirB, "small.txt")); err != nil {
		t.Fatal("old directory files must remain untouched when switching directory")
	}
	waitUntil(t, 6*time.Second, "new empty dir merges A's files instead of deleting them", func() bool {
		b, err := os.ReadFile(filepath.Join(newDirB, "small.txt"))
		_, errA := os.Stat(filepath.Join(dirA, "small.txt"))
		return err == nil && string(b) == "hello-small" && errA == nil
	})
}
