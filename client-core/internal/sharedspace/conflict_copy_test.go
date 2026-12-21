package sharedspace

import (
	"crypto/sha256"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
)

// conflictFixture 准备一台节点和一条记录为 content 的本地文件 spec.txt。
func conflictFixture(t *testing.T, content string) (*Engine, string, *LocalEntry) {
	t.Helper()
	h := newAdvHarness(t)
	e, dir := h.addNode("devA", "MacA", config.SharedSpaceModeManual)
	t.Cleanup(e.Close)
	if err := os.WriteFile(filepath.Join(dir, "spec.txt"), []byte(content), 0o644); err != nil {
		t.Fatal(err)
	}
	sum := sha256.Sum256([]byte(content))
	local := &LocalEntry{RelPath: "spec.txt", ParentDir: "", FoldPath: FoldPath("spec.txt"), Kind: "file",
		Size: int64(len(content)), SHA256: sum[:], Version: VersionVector{"devA": 2},
		LastDeviceID: "devA", LastModUnix: time.Now().Unix(), LocalStatus: StatusNormal}
	if err := e.store.UpsertLocal(local); err != nil {
		t.Fatal(err)
	}
	real, err := filepath.EvalSymlinks(dir)
	if err != nil {
		t.Fatal(err)
	}
	return e, real, local
}

func readConflictCopies(t *testing.T, dir string) map[string]string {
	t.Helper()
	out := map[string]string{}
	entries, err := os.ReadDir(dir)
	if err != nil {
		t.Fatal(err)
	}
	for _, en := range entries {
		if en.IsDir() || filepath.Ext(en.Name()) != ".txt" || en.Name() == "spec.txt" {
			continue
		}
		b, _ := os.ReadFile(filepath.Join(dir, en.Name()))
		out[en.Name()] = string(b)
	}
	return out
}

// TestStaleConflictRoundKeepsLocalCopy：两轮对账同时处理同一文件时，第一轮已把本地版本存成
// 冲突副本、并把对端版本落到原名；第二轮拿着过时的本地记录再来另存副本。以前它会把原名里
// 刚落下的对端内容复制过去、覆盖掉正确的副本，本地的修改就此丢失。
func TestStaleConflictRoundKeepsLocalCopy(t *testing.T) {
	e, dir, local := conflictFixture(t, "content-from-MacA")
	root := dir

	if ok, stale := e.renameLocalToConflict(root, local, "devB", "edit_edit"); !ok || stale {
		t.Fatalf("first round: ok=%v stale=%v", ok, stale)
	}
	// 第一轮的拉取落下了对端版本
	if err := os.WriteFile(filepath.Join(dir, "spec.txt"), []byte("content-from-WinB"), 0o644); err != nil {
		t.Fatal(err)
	}

	stale := *local
	if ok, isStale := e.renameLocalToConflict(root, &stale, "devB", "edit_edit"); ok || !isStale {
		t.Fatalf("stale round: ok=%v stale=%v, want it abandoned as stale", ok, isStale)
	}
	copies := readConflictCopies(t, dir)
	if len(copies) != 1 {
		t.Fatalf("conflict copies %v, want exactly one", copies)
	}
	for name, content := range copies {
		if content != "content-from-MacA" {
			t.Fatalf("%s holds %q, the local edit was lost", name, content)
		}
	}
}

// TestConflictCopyNeverOverwritesAnother：副本名字已被另一份内容占用时另取名字，两份都在。
func TestConflictCopyNeverOverwritesAnother(t *testing.T) {
	e, dir, local := conflictFixture(t, "second-edit")
	root := dir
	ts := time.Unix(local.LastModUnix, 0)
	taken := ConflictRelPath("spec.txt", "MacA", ts)
	if err := os.WriteFile(filepath.Join(dir, taken), []byte("first-edit"), 0o644); err != nil {
		t.Fatal(err)
	}

	if ok, stale := e.renameLocalToConflict(root, local, "devB", "edit_edit"); !ok || stale {
		t.Fatalf("ok=%v stale=%v", ok, stale)
	}
	copies := readConflictCopies(t, dir)
	if copies[taken] != "first-edit" {
		t.Fatalf("existing copy %s overwritten: %v", taken, copies)
	}
	var found bool
	for name, content := range copies {
		found = found || (name != taken && content == "second-edit")
	}
	if !found {
		t.Fatalf("new conflict copy missing: %v", copies)
	}
}

// TestConflictCopyReusesIdenticalCopy：同名副本已是同一份内容时直接用它，不多出一份。
func TestConflictCopyReusesIdenticalCopy(t *testing.T) {
	e, dir, local := conflictFixture(t, "same-edit")
	root := dir
	for range 2 {
		if ok, stale := e.renameLocalToConflict(root, local, "devB", "edit_edit"); !ok || stale {
			t.Fatalf("ok=%v stale=%v", ok, stale)
		}
	}
	if copies := readConflictCopies(t, dir); len(copies) != 1 {
		t.Fatalf("conflict copies %v, want one", copies)
	}
}
