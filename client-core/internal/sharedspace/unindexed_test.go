package sharedspace

import (
	"crypto/sha256"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
)

// unindexedNode 准备一台没启动（所以没扫描）的节点，磁盘上已有 spec.txt=content，库里没有它。
func unindexedNode(t *testing.T, content string) (*Engine, string) {
	t.Helper()
	h := newAdvHarness(t)
	e, dir := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)
	t.Cleanup(e.Close)
	if err := os.WriteFile(filepath.Join(dir, "spec.txt"), []byte(content), 0o644); err != nil {
		t.Fatal(err)
	}
	real, err := filepath.EvalSymlinks(dir)
	if err != nil {
		t.Fatal(err)
	}
	return e, real
}

func remoteFile(rel, content string) *RemoteEntry {
	sum := sha256.Sum256([]byte(content))
	return &RemoteEntry{PeerID: "devA", RelPath: rel, ParentDir: ParentDir(rel), Kind: "file",
		Size: int64(len(content)), MTimeUnix: time.Now().Unix(), SHA256: sum[:],
		Version: VersionVector{"devA": 1}, LastDeviceID: "devA", LastModUnix: time.Now().Unix()}
}

func filesHolding(t *testing.T, dir, content string) []string {
	t.Helper()
	var out []string
	entries, err := os.ReadDir(dir)
	if err != nil {
		t.Fatal(err)
	}
	for _, en := range entries {
		if b, err := os.ReadFile(filepath.Join(dir, en.Name())); err == nil && string(b) == content {
			out = append(out, en.Name())
		}
	}
	return out
}

// TestReconcileIndexesUnindexedFileFirst：首次合并时本机还没扫到自己的 spec.txt，对端的同名文件就到了。
// 以前当成本地没有、直接拉对端版本覆盖；现在先入库，按两边并发修改处理，记一条冲突。
func TestReconcileIndexesUnindexedFileFirst(t *testing.T) {
	e, dir := unindexedNode(t, "from-B")
	rem := remoteFile("spec.txt", "from-A")
	e.reconcileEntry(dir, "devA", rem, map[string]*RemoteEntry{rem.RelPath: rem}, 0, true, false, e.opts.LoadConfig())

	if _, err := e.store.GetLocal("spec.txt"); err != nil {
		t.Fatalf("local spec.txt was not indexed: %v", err)
	}
	if cs, _ := e.store.ListConflicts(); len(cs) == 0 {
		t.Fatal("no conflict recorded for two different pre-existing versions")
	}
	if got := filesHolding(t, dir, "from-B"); len(got) == 0 {
		t.Fatal("local content from-B is gone")
	}
}

// TestLandingKeepsUnindexedFile：落盘时目标位置有一个库里没有、内容不同的文件，先另存为冲突副本再覆盖。
func TestLandingKeepsUnindexedFile(t *testing.T) {
	e, dir := unindexedNode(t, "from-B")
	staging := filepath.Join(t.TempDir(), "part")
	if err := os.WriteFile(staging, []byte("from-A"), 0o644); err != nil {
		t.Fatal(err)
	}
	e.landPulledFileEx(dir, "devA", remoteFile("spec.txt", "from-A"), staging, false)

	if b, _ := os.ReadFile(filepath.Join(dir, "spec.txt")); string(b) != "from-A" {
		t.Fatalf("spec.txt = %q, want the landed version", b)
	}
	kept := filesHolding(t, dir, "from-B")
	if len(kept) != 1 || kept[0] == "spec.txt" {
		t.Fatalf("local content from-B not kept as a conflict copy: %v", kept)
	}
	if _, err := e.store.GetLocal(kept[0]); err != nil {
		t.Fatalf("conflict copy %s not indexed: %v", kept[0], err)
	}
	if cs, _ := e.store.ListConflicts(); len(cs) != 1 {
		t.Fatalf("%d conflicts recorded, want 1", len(cs))
	}
}

// TestLandingOverIdenticalOrIndexedFile：同样内容的未入库文件、或已入库的文件，正常落盘，不多出副本。
func TestLandingOverIdenticalOrIndexedFile(t *testing.T) {
	t.Run("identical", func(t *testing.T) {
		e, dir := unindexedNode(t, "same")
		staging := filepath.Join(t.TempDir(), "part")
		_ = os.WriteFile(staging, []byte("same"), 0o644)
		e.landPulledFileEx(dir, "devA", remoteFile("spec.txt", "same"), staging, false)
		if got := filesHolding(t, dir, "same"); len(got) != 1 {
			t.Fatalf("files holding the content: %v", got)
		}
	})
	t.Run("indexed", func(t *testing.T) {
		e, dir := unindexedNode(t, "old")
		sum := sha256.Sum256([]byte("old"))
		_ = e.store.UpsertLocal(&LocalEntry{RelPath: "spec.txt", FoldPath: FoldPath("spec.txt"), Kind: "file",
			Size: 3, SHA256: sum[:], Version: VersionVector{"devB": 1}, LastDeviceID: "devB", LocalStatus: StatusNormal})
		staging := filepath.Join(t.TempDir(), "part")
		_ = os.WriteFile(staging, []byte("new"), 0o644)
		e.landPulledFileEx(dir, "devA", remoteFile("spec.txt", "new"), staging, false)
		if got := filesHolding(t, dir, "old"); len(got) != 0 {
			t.Fatalf("a regular update left a copy behind: %v", got)
		}
		if cs, _ := e.store.ListConflicts(); len(cs) != 0 {
			t.Fatalf("a regular update recorded %d conflicts", len(cs))
		}
	})
}
