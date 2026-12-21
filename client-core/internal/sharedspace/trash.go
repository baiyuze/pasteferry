package sharedspace

import (
	"bytes"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strings"
	"time"
)

// TrashManager 管理隔空贴专属回收站（<dataDir>/shared-trash/）。
// 远端同步删除与 App 内主动删除一律移入此处，绝不硬删。
type TrashManager struct {
	dir   string
	store *Store
}

func NewTrashManager(trashDir string, st *Store) *TrashManager {
	return &TrashManager{dir: trashDir, store: st}
}

func (t *TrashManager) MoveToTrash(absPath, relPath string, sha []byte, deletedByID, deletedByName string, retentionDays int, maxBytes int64) (TrashItem, error) {
	info, err := os.Lstat(absPath)
	if err != nil {
		return TrashItem{}, err
	}
	id := newRandomID()
	destDir := filepath.Join(t.dir, id)
	if err := os.MkdirAll(destDir, 0o700); err != nil {
		return TrashItem{}, err
	}
	base := path.Base(relPath)
	destPath := filepath.Join(destDir, base)

	var totalSize int64
	isDir := info.IsDir()
	if isDir {
		totalSize = dirSize(absPath)
	} else {
		totalSize = info.Size()
	}

	clearReadOnlyIfNeeded(absPath)
	if err := movePath(absPath, destPath); err != nil {
		_ = os.RemoveAll(destDir)
		return TrashItem{}, err
	}

	now := time.Now().Unix()
	if retentionDays <= 0 {
		retentionDays = 7
	}
	item := TrashItem{
		ID:            id,
		RelPath:       relPath,
		Name:          base,
		IsDir:         isDir,
		Size:          totalSize,
		SHA256:        sha,
		TrashPath:     destPath,
		DeletedByID:   deletedByID,
		DeletedByName: deletedByName,
		DeletedAt:     now,
		ExpiresAt:     now + int64(retentionDays)*86400,
	}
	if err := t.store.PutTrash(item); err != nil {
		return TrashItem{}, err
	}
	if isDir {
		// 为被移入回收站的目录登记子文件 SHA-256 索引（零磁盘重算），确保整目录重命名在删除与新建分批到达时仍可 0 字节复用
		if all, err := t.store.ListAllLocal(); err == nil {
			prefix := relPath + "/"
			var blobs []TrashBlob
			for _, le := range all {
				if le.Kind == "file" && len(le.SHA256) > 0 && strings.HasPrefix(le.RelPath, prefix) {
					subRel := strings.TrimPrefix(le.RelPath, prefix)
					blobs = append(blobs, TrashBlob{
						SHA256:   le.SHA256,
						Size:     le.Size,
						FilePath: filepath.Join(destPath, filepath.FromSlash(subRel)),
					})
				}
			}
			_ = t.store.PutTrashBlobs(id, blobs)
		}
	}
	t.GC(time.Now().Unix(), maxBytes)
	return item, nil
}

// Restore 将回收站条目还原回共享目录（原路径被占用时自动加编号后缀），返回最终还原的相对路径。
func (t *TrashManager) Restore(id, spaceRoot string) (string, TrashItem, error) {
	item, err := t.store.GetTrash(id)
	if err != nil {
		return "", TrashItem{}, err
	}
	if _, err := os.Lstat(item.TrashPath); err != nil {
		_ = t.store.DeleteTrashRow(id)
		return "", item, ErrNotFound
	}
	targetRel := item.RelPath
	targetAbs, err := SafeJoin(spaceRoot, targetRel)
	if err != nil {
		return "", item, err
	}
	if _, err := os.Lstat(targetAbs); err == nil {
		targetRel, targetAbs = uniqueRestorePath(spaceRoot, targetRel)
	}
	if err := os.MkdirAll(filepath.Dir(targetAbs), 0o755); err != nil {
		return "", item, err
	}
	if err := movePath(item.TrashPath, targetAbs); err != nil {
		return "", item, err
	}
	_ = os.RemoveAll(filepath.Dir(item.TrashPath))
	_ = t.store.DeleteTrashRow(id)
	return targetRel, item, nil
}

func (t *TrashManager) Delete(id string) error {
	item, err := t.store.GetTrash(id)
	if err != nil {
		return err
	}
	_ = os.RemoveAll(filepath.Dir(item.TrashPath))
	return t.store.DeleteTrashRow(id)
}

func (t *TrashManager) Empty() error {
	items, err := t.store.ListTrash()
	if err != nil {
		return err
	}
	for _, it := range items {
		_ = os.RemoveAll(filepath.Dir(it.TrashPath))
		_ = t.store.DeleteTrashRow(it.ID)
	}
	return nil
}

// GC 清理到期条目，并在总容量超出 maxBytes 时按最旧 FIFO 淘汰。
func (t *TrashManager) GC(nowUnix int64, maxBytes int64) {
	items, err := t.store.ListTrash()
	if err != nil || len(items) == 0 {
		return
	}
	var kept []TrashItem
	var total int64
	for _, it := range items {
		if it.ExpiresAt > 0 && it.ExpiresAt <= nowUnix {
			_ = os.RemoveAll(filepath.Dir(it.TrashPath))
			_ = t.store.DeleteTrashRow(it.ID)
			continue
		}
		kept = append(kept, it)
		total += it.Size
	}
	if maxBytes > 0 && total > maxBytes {
		sort.Slice(kept, func(i, j int) bool { return kept[i].DeletedAt < kept[j].DeletedAt })
		for _, it := range kept {
			if total <= maxBytes {
				break
			}
			_ = os.RemoveAll(filepath.Dir(it.TrashPath))
			_ = t.store.DeleteTrashRow(it.ID)
			total -= it.Size
		}
	}
}

func uniqueRestorePath(spaceRoot, rel string) (string, string) {
	dir := ParentDir(rel)
	base := path.Base(rel)
	ext := path.Ext(base)
	stem := strings.TrimSuffix(base, ext)
	for i := 1; i < 1000; i++ {
		name := fmt.Sprintf("%s (还原 %d)%s", stem, i, ext)
		candRel := name
		if dir != "" {
			candRel = dir + "/" + name
		}
		abs, err := SafeJoin(spaceRoot, candRel)
		if err != nil {
			continue
		}
		if _, err := os.Lstat(abs); os.IsNotExist(err) {
			return candRel, abs
		}
	}
	return rel, filepath.Join(spaceRoot, filepath.FromSlash(rel))
}

func dirSize(root string) int64 {
	var total int64
	_ = filepath.WalkDir(root, func(_ string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return nil
		}
		if fi, err := d.Info(); err == nil {
			total += fi.Size()
		}
		return nil
	})
	return total
}

func movePath(src, dst string) error {
	if err := retryFileOp(func() error { return os.Rename(src, dst) }); err == nil {
		return nil
	}
	// 跨盘降级为复制再删除
	if err := copyPathRecursive(src, dst); err != nil {
		return err
	}
	return retryFileOp(func() error { return os.RemoveAll(src) })
}

func copyPathRecursive(src, dst string) error {
	return copyPathRecursiveFiltered(src, dst, false)
}

func copyImportRecursive(src, dst string) error {
	return copyPathRecursiveFiltered(src, dst, true)
}

func copyPathRecursiveFiltered(src, dst string, skipIgnored bool) error {
	info, err := os.Lstat(src)
	if err != nil {
		return err
	}
	if info.Mode()&os.ModeSymlink != 0 {
		return nil
	}
	if skipIgnored && ignoreSegment(filepath.Base(src), info.IsDir()) {
		return nil
	}
	if !info.IsDir() {
		return copyFileAtomic(src, dst, info.Mode().Perm())
	}
	if err := os.MkdirAll(dst, 0o755); err != nil {
		return err
	}
	entries, err := os.ReadDir(src)
	if err != nil {
		return err
	}
	for _, e := range entries {
		if skipIgnored && ignoreSegment(e.Name(), e.IsDir()) {
			continue
		}
		if err := copyPathRecursiveFiltered(filepath.Join(src, e.Name()), filepath.Join(dst, e.Name()), skipIgnored); err != nil {
			return err
		}
	}
	return nil
}

func copyFileAtomic(src, dst string, perm os.FileMode) error {
	if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
		return err
	}
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()

	tmp := filepath.Join(filepath.Dir(dst), TempFilePrefix+newRandomID())
	out, err := os.OpenFile(tmp, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, perm)
	if err != nil {
		return err
	}
	_, copyErr := io.Copy(out, in)
	closeErr := out.Close()
	if copyErr != nil {
		_ = os.Remove(tmp)
		return copyErr
	}
	if closeErr != nil {
		_ = os.Remove(tmp)
		return closeErr
	}
	clearReadOnlyIfNeeded(dst)
	if err := retryFileOp(func() error { return os.Rename(tmp, dst) }); err != nil {
		_ = os.Remove(tmp)
		return err
	}
	return nil
}

// errStaleContent 表示磁盘上的文件已不是预期的那份内容。
var errStaleContent = errors.New("文件内容已变")

// copyFileVerified 与 copyFileAtomic 相同，但只有复制出的内容哈希等于 want 时才落到 dst；
// 对不上返回 errStaleContent，dst 保持原样。want 为空时不核对。
func copyFileVerified(src, dst string, want []byte, perm os.FileMode) error {
	if len(want) == 0 {
		return copyFileAtomic(src, dst, perm)
	}
	if err := os.MkdirAll(filepath.Dir(dst), 0o755); err != nil {
		return err
	}
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()

	tmp := filepath.Join(filepath.Dir(dst), TempFilePrefix+newRandomID())
	out, err := os.OpenFile(tmp, os.O_CREATE|os.O_WRONLY|os.O_TRUNC, perm)
	if err != nil {
		return err
	}
	h := sha256.New()
	_, copyErr := io.Copy(io.MultiWriter(out, h), in)
	closeErr := out.Close()
	if copyErr == nil {
		copyErr = closeErr
	}
	if copyErr == nil && !bytes.Equal(h.Sum(nil), want) {
		copyErr = errStaleContent
	}
	if copyErr != nil {
		_ = os.Remove(tmp)
		return copyErr
	}
	clearReadOnlyIfNeeded(dst)
	if err := retryFileOp(func() error { return os.Rename(tmp, dst) }); err != nil {
		_ = os.Remove(tmp)
		return err
	}
	return nil
}

// uniqueConflictDest 返回冲突副本实际要写的位置：目标不存在或已是同一份内容（want）时用原名，
// 已被另一份内容占用时在名字后加序号，免得覆盖别的副本。
func uniqueConflictDest(root, confRel string, want []byte) (string, string) {
	ext := path.Ext(confRel)
	stem := strings.TrimSuffix(confRel, ext)
	rel := confRel
	for n := 2; ; n++ {
		abs, err := SafeJoin(root, rel)
		if err != nil {
			return rel, abs
		}
		fi, err := os.Lstat(abs)
		if err != nil {
			return rel, abs // 还没有这个文件
		}
		if !fi.IsDir() && len(want) > 0 {
			if sum, hErr := hashFile(abs); hErr == nil && bytes.Equal(sum, want) {
				return rel, abs // 已是同一份内容
			}
		}
		if n > 1000 {
			return rel, abs
		}
		rel = fmt.Sprintf("%s-%d%s", stem, n, ext)
	}
}

func newRandomID() string {
	var b [8]byte
	_, _ = rand.Read(b[:])
	return hex.EncodeToString(b[:])
}
