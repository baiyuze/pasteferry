package sharedspace

import (
	"crypto/sha256"
	"database/sql"
	"encoding/binary"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"

	_ "modernc.org/sqlite"
)

var ErrNotFound = errors.New("not_found")

// LocalStatus 描述本机条目的运行态。
const (
	StatusNormal                  = "normal"
	StatusHotWriting              = "hot_writing"
	StatusLockedRetry             = "locked_retry"
	StatusMissingAfterSync        = "missing_after_sync"
	StatusPermissionDenied        = "permission_denied"
	StatusSkippedInvalidName      = "skipped_invalid_name"
	StatusSkippedTooLarge         = "skipped_too_large"
	StatusSkippedCloudPlaceholder = "skipped_cloud_placeholder"
)

type LocalEntry struct {
	RelPath      string
	ParentDir    string
	FoldPath     string
	Kind         string // "file" | "dir"
	Size         int64
	MTimeUnix    int64
	LocalMTimeNS int64
	ExecBit      bool
	SHA256       []byte
	Version      VersionVector
	LocalSeq     uint64
	LastDeviceID string
	LastModUnix  int64
	Deleted      bool
	DeletedAt    int64
	DeletedBy    string
	LocalStatus  string
	StatusDetail string
}

type RemoteEntry struct {
	PeerID       string
	RelPath      string
	ParentDir    string
	Kind         string
	Size         int64
	MTimeUnix    int64
	ExecBit      bool
	SHA256       []byte
	Version      VersionVector
	RemoteSeq    uint64
	LastDeviceID string
	LastModUnix  int64
	Deleted      bool
	DeletedAt    int64
	DeletedBy    string
}

type PeerCursor struct {
	PeerID       string
	AckRemoteSeq uint64
	LastRootHash []byte
	ClockOffset  int64
	UpdatedAt    int64
}

type TrashItem struct {
	ID            string
	RelPath       string
	Name          string
	IsDir         bool
	Size          int64
	SHA256        []byte
	TrashPath     string
	DeletedByID   string
	DeletedByName string
	DeletedAt     int64
	ExpiresAt     int64
}

type ConflictItem struct {
	ID             string
	RelPath        string
	ConflictPath   string
	Kind           string
	PeerDeviceID   string
	PeerDeviceName string
	CreatedAt      int64
}

type EventItem struct {
	ID       int64
	AtUnix   int64
	Kind     string
	RelPath  string
	PeerName string
	Message  string
}

type Store struct {
	db *sql.DB
	mu sync.Mutex // 串行化写入，避免 SQLite BUSY
}

func OpenStore(dbPath string) (*Store, error) {
	if err := os.MkdirAll(filepath.Dir(dbPath), 0o700); err != nil {
		return nil, err
	}
	db, err := sql.Open("sqlite", dbPath+"?_pragma=journal_mode(WAL)&_pragma=busy_timeout(5000)&_pragma=synchronous(NORMAL)")
	if err != nil {
		return nil, err
	}
	db.SetMaxOpenConns(1)
	s := &Store{db: db}
	if err := s.migrate(); err != nil {
		_ = db.Close()
		return nil, err
	}
	return s, nil
}

func (s *Store) Close() error {
	if s == nil || s.db == nil {
		return nil
	}
	return s.db.Close()
}

func (s *Store) migrate() error {
	const ddl = `
CREATE TABLE IF NOT EXISTS shared_meta (
	key TEXT PRIMARY KEY,
	value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS local_entries (
	rel_path TEXT PRIMARY KEY,
	parent_dir TEXT NOT NULL,
	fold_path TEXT NOT NULL,
	kind TEXT NOT NULL,
	size INTEGER NOT NULL DEFAULT 0,
	mtime_unix INTEGER NOT NULL DEFAULT 0,
	local_mtime_ns INTEGER NOT NULL DEFAULT 0,
	exec_bit INTEGER NOT NULL DEFAULT 0,
	sha256 BLOB,
	version_json TEXT NOT NULL,
	local_seq INTEGER NOT NULL,
	last_device_id TEXT NOT NULL DEFAULT '',
	last_mod_unix INTEGER NOT NULL DEFAULT 0,
	deleted INTEGER NOT NULL DEFAULT 0,
	deleted_at INTEGER NOT NULL DEFAULT 0,
	deleted_by TEXT NOT NULL DEFAULT '',
	local_status TEXT NOT NULL DEFAULT 'normal',
	status_detail TEXT NOT NULL DEFAULT ''
);
CREATE INDEX IF NOT EXISTS idx_local_parent ON local_entries(parent_dir, deleted);
CREATE INDEX IF NOT EXISTS idx_local_fold ON local_entries(fold_path);
CREATE INDEX IF NOT EXISTS idx_local_sha ON local_entries(sha256);
CREATE UNIQUE INDEX IF NOT EXISTS idx_local_seq ON local_entries(local_seq);

CREATE TABLE IF NOT EXISTS remote_entries (
	peer_id TEXT NOT NULL,
	rel_path TEXT NOT NULL,
	parent_dir TEXT NOT NULL,
	kind TEXT NOT NULL,
	size INTEGER NOT NULL DEFAULT 0,
	mtime_unix INTEGER NOT NULL DEFAULT 0,
	exec_bit INTEGER NOT NULL DEFAULT 0,
	sha256 BLOB,
	version_json TEXT NOT NULL,
	remote_seq INTEGER NOT NULL DEFAULT 0,
	last_device_id TEXT NOT NULL DEFAULT '',
	last_mod_unix INTEGER NOT NULL DEFAULT 0,
	deleted INTEGER NOT NULL DEFAULT 0,
	deleted_at INTEGER NOT NULL DEFAULT 0,
	deleted_by TEXT NOT NULL DEFAULT '',
	PRIMARY KEY (peer_id, rel_path)
);
CREATE INDEX IF NOT EXISTS idx_remote_peer_parent ON remote_entries(peer_id, parent_dir);
CREATE INDEX IF NOT EXISTS idx_remote_rel ON remote_entries(rel_path);

CREATE TABLE IF NOT EXISTS shared_peer_cursors (
	peer_id TEXT PRIMARY KEY,
	ack_remote_seq INTEGER NOT NULL DEFAULT 0,
	last_root_hash BLOB,
	clock_offset INTEGER NOT NULL DEFAULT 0,
	updated_at INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS shared_trash (
	id TEXT PRIMARY KEY,
	rel_path TEXT NOT NULL,
	name TEXT NOT NULL,
	is_dir INTEGER NOT NULL DEFAULT 0,
	size INTEGER NOT NULL DEFAULT 0,
	sha256 BLOB,
	trash_path TEXT NOT NULL,
	deleted_by_id TEXT NOT NULL DEFAULT '',
	deleted_by_name TEXT NOT NULL DEFAULT '',
	deleted_at INTEGER NOT NULL,
	expires_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_trash_sha ON shared_trash(sha256);
CREATE INDEX IF NOT EXISTS idx_trash_exp ON shared_trash(expires_at);

CREATE TABLE IF NOT EXISTS shared_trash_blobs (
	trash_id TEXT NOT NULL,
	sha256 BLOB NOT NULL,
	size INTEGER NOT NULL,
	file_path TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_trash_blobs_sha ON shared_trash_blobs(sha256, size);
CREATE INDEX IF NOT EXISTS idx_trash_blobs_id ON shared_trash_blobs(trash_id);

CREATE TABLE IF NOT EXISTS shared_conflicts (
	id TEXT PRIMARY KEY,
	rel_path TEXT NOT NULL,
	conflict_path TEXT NOT NULL,
	kind TEXT NOT NULL,
	peer_device_id TEXT NOT NULL DEFAULT '',
	peer_device_name TEXT NOT NULL DEFAULT '',
	created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS shared_events (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	at_unix INTEGER NOT NULL,
	kind TEXT NOT NULL,
	rel_path TEXT NOT NULL DEFAULT '',
	peer_name TEXT NOT NULL DEFAULT '',
	message TEXT NOT NULL
);
`
	_, err := s.db.Exec(ddl)
	return err
}

func (s *Store) GetMeta(key string) (string, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	var v string
	err := s.db.QueryRow(`SELECT value FROM shared_meta WHERE key = ?`, key).Scan(&v)
	if errors.Is(err, sql.ErrNoRows) {
		return "", nil
	}
	return v, err
}

func (s *Store) SetMeta(key, value string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, err := s.db.Exec(`INSERT INTO shared_meta(key, value) VALUES(?, ?) ON CONFLICT(key) DO UPDATE SET value=excluded.value`, key, value)
	return err
}

func (s *Store) nextSeqLocked() (uint64, error) {
	var cur uint64
	_ = s.db.QueryRow(`SELECT COALESCE(MAX(local_seq), 0) FROM local_entries`).Scan(&cur)
	var savedStr string
	if err := s.db.QueryRow(`SELECT value FROM shared_meta WHERE key = 'next_seq'`).Scan(&savedStr); err == nil {
		var saved uint64
		if _, err := fmt.Sscanf(savedStr, "%d", &saved); err == nil && saved > cur {
			cur = saved
		}
	}
	next := cur + 1
	_, err := s.db.Exec(`INSERT INTO shared_meta(key, value) VALUES('next_seq', ?) ON CONFLICT(key) DO UPDATE SET value=excluded.value`, fmt.Sprintf("%d", next))
	return next, err
}

func (s *Store) MaxLocalSeq() uint64 {
	s.mu.Lock()
	defer s.mu.Unlock()
	var cur uint64
	_ = s.db.QueryRow(`SELECT COALESCE(MAX(local_seq), 0) FROM local_entries`).Scan(&cur)
	return cur
}

// UpsertLocal 写入或更新本机条目，自动分配新的单调 local_seq。
func (s *Store) UpsertLocal(e *LocalEntry) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	seq, err := s.nextSeqLocked()
	if err != nil {
		return err
	}
	e.LocalSeq = seq
	if e.ParentDir == "" {
		e.ParentDir = ParentDir(e.RelPath)
	}
	if e.FoldPath == "" {
		e.FoldPath = FoldPath(e.RelPath)
	}
	if e.LocalStatus == "" {
		e.LocalStatus = StatusNormal
	}
	_, err = s.db.Exec(`
INSERT INTO local_entries(
	rel_path, parent_dir, fold_path, kind, size, mtime_unix, local_mtime_ns,
	exec_bit, sha256, version_json, local_seq, last_device_id, last_mod_unix,
	deleted, deleted_at, deleted_by, local_status, status_detail
) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT(rel_path) DO UPDATE SET
	parent_dir=excluded.parent_dir,
	fold_path=excluded.fold_path,
	kind=excluded.kind,
	size=excluded.size,
	mtime_unix=excluded.mtime_unix,
	local_mtime_ns=excluded.local_mtime_ns,
	exec_bit=excluded.exec_bit,
	sha256=excluded.sha256,
	version_json=excluded.version_json,
	local_seq=excluded.local_seq,
	last_device_id=excluded.last_device_id,
	last_mod_unix=excluded.last_mod_unix,
	deleted=excluded.deleted,
	deleted_at=excluded.deleted_at,
	deleted_by=excluded.deleted_by,
	local_status=excluded.local_status,
	status_detail=excluded.status_detail`,
		e.RelPath, e.ParentDir, e.FoldPath, e.Kind, e.Size, e.MTimeUnix, e.LocalMTimeNS,
		boolInt(e.ExecBit), e.SHA256, EncodeVersion(e.Version), e.LocalSeq, e.LastDeviceID, e.LastModUnix,
		boolInt(e.Deleted), e.DeletedAt, e.DeletedBy, e.LocalStatus, e.StatusDetail,
	)
	return err
}

// UpdateLocalStatusOnly 仅更新本地运行态，不递增版本号或 local_seq。
func (s *Store) UpdateLocalStatusOnly(relPath, status, detail string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, err := s.db.Exec(`UPDATE local_entries SET local_status=?, status_detail=? WHERE rel_path=?`, status, detail, relPath)
	return err
}

// DeleteLocal 移除单条本机索引记录（用于取消批量删除熔断后让对端完好版本重新拉回本地）。
func (s *Store) DeleteLocal(relPath string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, err := s.db.Exec(`DELETE FROM local_entries WHERE rel_path=?`, relPath)
	return err
}

func scanLocalRow(scan func(dest ...any) error) (*LocalEntry, error) {
	var e LocalEntry
	var execInt, delInt int
	var verJSON string
	err := scan(
		&e.RelPath, &e.ParentDir, &e.FoldPath, &e.Kind, &e.Size, &e.MTimeUnix, &e.LocalMTimeNS,
		&execInt, &e.SHA256, &verJSON, &e.LocalSeq, &e.LastDeviceID, &e.LastModUnix,
		&delInt, &e.DeletedAt, &e.DeletedBy, &e.LocalStatus, &e.StatusDetail,
	)
	if err != nil {
		return nil, err
	}
	e.ExecBit = execInt != 0
	e.Deleted = delInt != 0
	e.Version = DecodeVersion(verJSON)
	return &e, nil
}

const localSelectCols = `rel_path, parent_dir, fold_path, kind, size, mtime_unix, local_mtime_ns,
	exec_bit, sha256, version_json, local_seq, last_device_id, last_mod_unix,
	deleted, deleted_at, deleted_by, local_status, status_detail`

func (s *Store) GetLocal(relPath string) (*LocalEntry, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	row := s.db.QueryRow(`SELECT `+localSelectCols+` FROM local_entries WHERE rel_path=?`, relPath)
	e, err := scanLocalRow(row.Scan)
	if errors.Is(err, sql.ErrNoRows) {
		return nil, ErrNotFound
	}
	return e, err
}

func (s *Store) ListAllLocal() ([]*LocalEntry, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`SELECT ` + localSelectCols + ` FROM local_entries ORDER BY rel_path ASC`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []*LocalEntry
	for rows.Next() {
		e, err := scanLocalRow(rows.Scan)
		if err != nil {
			return nil, err
		}
		out = append(out, e)
	}
	return out, rows.Err()
}

func (s *Store) ListLocalAfterSeq(afterSeq uint64, limit int) ([]*LocalEntry, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if limit <= 0 {
		limit = 500
	}
	rows, err := s.db.Query(`SELECT `+localSelectCols+` FROM local_entries WHERE local_seq > ? ORDER BY local_seq ASC LIMIT ?`, afterSeq, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []*LocalEntry
	for rows.Next() {
		e, err := scanLocalRow(rows.Scan)
		if err != nil {
			return nil, err
		}
		out = append(out, e)
	}
	return out, rows.Err()
}

func (s *Store) ListLocalByParent(parentDir string) ([]*LocalEntry, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`SELECT `+localSelectCols+` FROM local_entries WHERE parent_dir=? AND deleted=0 ORDER BY CASE WHEN kind='dir' THEN 0 ELSE 1 END, LOWER(rel_path) ASC`, parentDir)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []*LocalEntry
	for rows.Next() {
		e, err := scanLocalRow(rows.Scan)
		if err != nil {
			return nil, err
		}
		out = append(out, e)
	}
	return out, rows.Err()
}

func (s *Store) SearchLocal(query string) ([]*LocalEntry, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	q := "%" + strings.ToLower(strings.TrimSpace(query)) + "%"
	rows, err := s.db.Query(`SELECT `+localSelectCols+` FROM local_entries WHERE deleted=0 AND fold_path LIKE ? ORDER BY CASE WHEN kind='dir' THEN 0 ELSE 1 END, LOWER(rel_path) ASC LIMIT 300`, q)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []*LocalEntry
	for rows.Next() {
		e, err := scanLocalRow(rows.Scan)
		if err != nil {
			return nil, err
		}
		out = append(out, e)
	}
	return out, rows.Err()
}

func (s *Store) FindLocalByFold(foldPath string) ([]*LocalEntry, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`SELECT `+localSelectCols+` FROM local_entries WHERE fold_path=? AND deleted=0`, foldPath)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []*LocalEntry
	for rows.Next() {
		e, err := scanLocalRow(rows.Scan)
		if err != nil {
			return nil, err
		}
		out = append(out, e)
	}
	return out, rows.Err()
}

func (s *Store) FindLocalBySHA256(sum []byte, size int64) (*LocalEntry, error) {
	if len(sum) == 0 {
		return nil, ErrNotFound
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	row := s.db.QueryRow(`SELECT `+localSelectCols+` FROM local_entries WHERE sha256=? AND size=? AND deleted=0 AND kind='file' LIMIT 1`, sum, size)
	e, err := scanLocalRow(row.Scan)
	if errors.Is(err, sql.ErrNoRows) {
		return nil, ErrNotFound
	}
	return e, err
}

func (s *Store) CountChildren(dirRel string) int {
	s.mu.Lock()
	defer s.mu.Unlock()
	var n int
	_ = s.db.QueryRow(`SELECT COUNT(*) FROM local_entries WHERE parent_dir=? AND deleted=0`, dirRel).Scan(&n)
	return n
}

func (s *Store) Stats() (files, dirs int, totalBytes int64) {
	s.mu.Lock()
	defer s.mu.Unlock()
	_ = s.db.QueryRow(`SELECT
		COALESCE(SUM(CASE WHEN kind='file' THEN 1 ELSE 0 END), 0),
		COALESCE(SUM(CASE WHEN kind='dir' THEN 1 ELSE 0 END), 0),
		COALESCE(SUM(CASE WHEN kind='file' THEN size ELSE 0 END), 0)
		FROM local_entries WHERE deleted=0`).Scan(&files, &dirs, &totalBytes)
	return files, dirs, totalBytes
}

func (s *Store) StatusCounts() map[string]int {
	s.mu.Lock()
	defer s.mu.Unlock()
	out := map[string]int{}
	rows, err := s.db.Query(`SELECT local_status, COUNT(*) FROM local_entries WHERE deleted=0 GROUP BY local_status`)
	if err != nil {
		return out
	}
	defer rows.Close()
	for rows.Next() {
		var st string
		var n int
		if rows.Scan(&st, &n) == nil {
			out[st] = n
		}
	}
	return out
}

// ComputeRootHash 对排序后的本地权威状态计算确定性 SHA-256 摘要，用于握手一致性校验。
func (s *Store) ComputeRootHash() ([]byte, int64, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`SELECT rel_path, kind, size, sha256, version_json, deleted FROM local_entries ORDER BY rel_path ASC`)
	if err != nil {
		return nil, 0, err
	}
	defer rows.Close()
	h := sha256.New()
	var count int64
	var buf [8]byte
	for rows.Next() {
		var rel, kind, ver string
		var size int64
		var sum []byte
		var del int
		if err := rows.Scan(&rel, &kind, &size, &sum, &ver, &del); err != nil {
			return nil, 0, err
		}
		h.Write([]byte(rel))
		h.Write([]byte{0})
		h.Write([]byte(kind))
		h.Write([]byte{0})
		binary.BigEndian.PutUint64(buf[:], uint64(size))
		h.Write(buf[:])
		h.Write(sum)
		h.Write([]byte(ver))
		h.Write([]byte{byte(del)})
		count++
	}
	return h.Sum(nil), count, rows.Err()
}

// ClearLocalState 更换共享目录时清空本机条目、对端游标与冲突（保留回收站与日志），
// 同时单调抬升本机版本向量下界 ver_floor，确保新目录中的同名文件不会因版本号回退而被旧版本静默覆盖。
func (s *Store) ClearLocalState(selfDeviceID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	tx, err := s.db.Begin()
	if err != nil {
		return err
	}
	defer tx.Rollback()

	// 计算当前曾发出过的最大本机版本计数，抬升 ver_floor
	var maxSelf uint64
	var curFloorStr string
	if tx.QueryRow(`SELECT value FROM shared_meta WHERE key = 'ver_floor'`).Scan(&curFloorStr) == nil {
		var f uint64
		if _, err := fmt.Sscanf(curFloorStr, "%d", &f); err == nil && f > maxSelf {
			maxSelf = f
		}
	}
	if selfDeviceID != "" {
		if rows, qErr := tx.Query(`SELECT version_json FROM local_entries`); qErr == nil {
			for rows.Next() {
				var raw string
				if rows.Scan(&raw) == nil {
					if v := DecodeVersion(raw)[selfDeviceID]; v > maxSelf {
						maxSelf = v
					}
				}
			}
			_ = rows.Close()
		}
	}
	nextFloor := maxSelf + 1
	if _, err := tx.Exec(`INSERT INTO shared_meta(key, value) VALUES('ver_floor', ?) ON CONFLICT(key) DO UPDATE SET value=excluded.value`, fmt.Sprintf("%d", nextFloor)); err != nil {
		return err
	}

	for _, stmt := range []string{
		`DELETE FROM local_entries`,
		`DELETE FROM remote_entries`,
		`DELETE FROM shared_peer_cursors`,
		`DELETE FROM shared_conflicts`,
	} {
		if _, err := tx.Exec(stmt); err != nil {
			return err
		}
	}
	return tx.Commit()
}

// VersionFloor 返回本机版本向量计数的单调下界（更换目录后防止版本号倒退）。
func (s *Store) VersionFloor() uint64 {
	raw, err := s.GetMeta("ver_floor")
	if err != nil || raw == "" {
		return 1
	}
	var f uint64
	if _, err := fmt.Sscanf(raw, "%d", &f); err != nil || f < 1 {
		return 1
	}
	return f
}

// GCTombstones 清理早于 cutoff 的删除墓碑（默认 30 天）。
func (s *Store) GCTombstones(cutoffUnix int64) (int64, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	res, err := s.db.Exec(`DELETE FROM local_entries WHERE deleted=1 AND deleted_at > 0 AND deleted_at < ?`, cutoffUnix)
	if err != nil {
		return 0, err
	}
	return res.RowsAffected()
}

// ── remote_entries 与 peer cursors ──

func (s *Store) UpsertRemote(e *RemoteEntry) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if e.ParentDir == "" {
		e.ParentDir = ParentDir(e.RelPath)
	}
	_, err := s.db.Exec(`
INSERT INTO remote_entries(
	peer_id, rel_path, parent_dir, kind, size, mtime_unix, exec_bit,
	sha256, version_json, remote_seq, last_device_id, last_mod_unix,
	deleted, deleted_at, deleted_by
) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT(peer_id, rel_path) DO UPDATE SET
	parent_dir=excluded.parent_dir,
	kind=excluded.kind,
	size=excluded.size,
	mtime_unix=excluded.mtime_unix,
	exec_bit=excluded.exec_bit,
	sha256=excluded.sha256,
	version_json=excluded.version_json,
	remote_seq=excluded.remote_seq,
	last_device_id=excluded.last_device_id,
	last_mod_unix=excluded.last_mod_unix,
	deleted=excluded.deleted,
	deleted_at=excluded.deleted_at,
	deleted_by=excluded.deleted_by`,
		e.PeerID, e.RelPath, e.ParentDir, e.Kind, e.Size, e.MTimeUnix, boolInt(e.ExecBit),
		e.SHA256, EncodeVersion(e.Version), e.RemoteSeq, e.LastDeviceID, e.LastModUnix,
		boolInt(e.Deleted), e.DeletedAt, e.DeletedBy,
	)
	return err
}

func (s *Store) ListRemoteForPeer(peerID string) ([]*RemoteEntry, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`SELECT peer_id, rel_path, parent_dir, kind, size, mtime_unix, exec_bit,
		sha256, version_json, remote_seq, last_device_id, last_mod_unix, deleted, deleted_at, deleted_by
		FROM remote_entries WHERE peer_id=? ORDER BY rel_path ASC`, peerID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []*RemoteEntry
	for rows.Next() {
		var e RemoteEntry
		var execInt, delInt int
		var ver string
		if err := rows.Scan(&e.PeerID, &e.RelPath, &e.ParentDir, &e.Kind, &e.Size, &e.MTimeUnix, &execInt,
			&e.SHA256, &ver, &e.RemoteSeq, &e.LastDeviceID, &e.LastModUnix, &delInt, &e.DeletedAt, &e.DeletedBy); err != nil {
			return nil, err
		}
		e.ExecBit = execInt != 0
		e.Deleted = delInt != 0
		e.Version = DecodeVersion(ver)
		out = append(out, &e)
	}
	return out, rows.Err()
}

// CountPendingRemote 一次性用单条 LEFT JOIN 统计对端领先或本地缺失的条目，避免 Status() 高频 N+1 查询。
func (s *Store) CountPendingRemote(skipInvalid map[string]string) int {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`
		SELECT r.rel_path, r.deleted, r.version_json, l.rel_path, l.deleted, l.version_json
		FROM remote_entries r
		LEFT JOIN local_entries l ON l.rel_path = r.rel_path`)
	if err != nil {
		return 0
	}
	defer rows.Close()
	type remVer struct {
		deleted bool
		ver     VersionVector
	}
	type group struct {
		hasLocal bool
		localDel bool
		localVer VersionVector
		remotes  []remVer
	}
	groups := make(map[string]*group)
	for rows.Next() {
		var rel, rVer string
		var rDel int
		var lRel, lVer sql.NullString
		var lDel sql.NullInt64
		if rows.Scan(&rel, &rDel, &rVer, &lRel, &lDel, &lVer) != nil {
			continue
		}
		if _, skipped := skipInvalid[rel]; skipped {
			continue
		}
		g := groups[rel]
		if g == nil {
			g = &group{
				hasLocal: lRel.Valid,
				localDel: lDel.Valid && lDel.Int64 != 0,
			}
			if lRel.Valid {
				g.localVer = DecodeVersion(lVer.String)
			}
			groups[rel] = g
		}
		g.remotes = append(g.remotes, remVer{
			deleted: rDel != 0,
			ver:     DecodeVersion(rVer),
		})
	}
	count := 0
	for _, g := range groups {
		pending := false
		for _, r := range g.remotes {
			// 多设备场景：若已有其他对端持有更新版本的墓碑，说明该旧版远端记录已过期，绝不计为待同步
			if !r.deleted {
				dominated := false
				for _, other := range g.remotes {
					if other.deleted && CompareVersions(other.ver, r.ver) == VersionGreater {
						dominated = true
						break
					}
				}
				if dominated {
					continue
				}
			}
			if !g.hasLocal {
				if !r.deleted {
					pending = true
					break
				}
				continue
			}
			cmp := CompareVersions(g.localVer, r.ver)
			if cmp == VersionLess || (cmp == VersionConcurrent && g.localDel && !r.deleted) {
				pending = true
				break
			}
		}
		if pending {
			count++
		}
	}
	return count
}

func (s *Store) ListAllRemote() ([]*RemoteEntry, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`SELECT peer_id, rel_path, parent_dir, kind, size, mtime_unix, exec_bit,
		sha256, version_json, remote_seq, last_device_id, last_mod_unix, deleted, deleted_at, deleted_by
		FROM remote_entries ORDER BY rel_path ASC`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []*RemoteEntry
	for rows.Next() {
		var e RemoteEntry
		var execInt, delInt int
		var ver string
		if err := rows.Scan(&e.PeerID, &e.RelPath, &e.ParentDir, &e.Kind, &e.Size, &e.MTimeUnix, &execInt,
			&e.SHA256, &ver, &e.RemoteSeq, &e.LastDeviceID, &e.LastModUnix, &delInt, &e.DeletedAt, &e.DeletedBy); err != nil {
			return nil, err
		}
		e.ExecBit = execInt != 0
		e.Deleted = delInt != 0
		e.Version = DecodeVersion(ver)
		out = append(out, &e)
	}
	return out, rows.Err()
}

func (s *Store) DeletePeerData(peerID string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	tx, err := s.db.Begin()
	if err != nil {
		return err
	}
	defer tx.Rollback()
	if _, err := tx.Exec(`DELETE FROM remote_entries WHERE peer_id=?`, peerID); err != nil {
		return err
	}
	if _, err := tx.Exec(`DELETE FROM shared_peer_cursors WHERE peer_id=?`, peerID); err != nil {
		return err
	}
	return tx.Commit()
}

func (s *Store) GetPeerCursor(peerID string) PeerCursor {
	s.mu.Lock()
	defer s.mu.Unlock()
	var c PeerCursor
	c.PeerID = peerID
	_ = s.db.QueryRow(`SELECT ack_remote_seq, last_root_hash, clock_offset, updated_at FROM shared_peer_cursors WHERE peer_id=?`, peerID).
		Scan(&c.AckRemoteSeq, &c.LastRootHash, &c.ClockOffset, &c.UpdatedAt)
	return c
}

func (s *Store) SavePeerCursor(c PeerCursor) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if c.UpdatedAt == 0 {
		c.UpdatedAt = time.Now().Unix()
	}
	_, err := s.db.Exec(`
INSERT INTO shared_peer_cursors(peer_id, ack_remote_seq, last_root_hash, clock_offset, updated_at)
VALUES(?, ?, ?, ?, ?)
ON CONFLICT(peer_id) DO UPDATE SET
	ack_remote_seq=excluded.ack_remote_seq,
	last_root_hash=excluded.last_root_hash,
	clock_offset=excluded.clock_offset,
	updated_at=excluded.updated_at`,
		c.PeerID, c.AckRemoteSeq, c.LastRootHash, c.ClockOffset, c.UpdatedAt,
	)
	return err
}

// ── 回收站 ──

func (s *Store) PutTrash(item TrashItem) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, err := s.db.Exec(`
INSERT INTO shared_trash(id, rel_path, name, is_dir, size, sha256, trash_path, deleted_by_id, deleted_by_name, deleted_at, expires_at)
VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		item.ID, item.RelPath, item.Name, boolInt(item.IsDir), item.Size, item.SHA256, item.TrashPath,
		item.DeletedByID, item.DeletedByName, item.DeletedAt, item.ExpiresAt,
	)
	return err
}

func (s *Store) ListTrash() ([]TrashItem, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`SELECT id, rel_path, name, is_dir, size, sha256, trash_path, deleted_by_id, deleted_by_name, deleted_at, expires_at
		FROM shared_trash ORDER BY deleted_at DESC`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []TrashItem
	for rows.Next() {
		var it TrashItem
		var dirInt int
		if err := rows.Scan(&it.ID, &it.RelPath, &it.Name, &dirInt, &it.Size, &it.SHA256, &it.TrashPath,
			&it.DeletedByID, &it.DeletedByName, &it.DeletedAt, &it.ExpiresAt); err != nil {
			return nil, err
		}
		it.IsDir = dirInt != 0
		out = append(out, it)
	}
	return out, rows.Err()
}

func (s *Store) GetTrash(id string) (TrashItem, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	var it TrashItem
	var dirInt int
	err := s.db.QueryRow(`SELECT id, rel_path, name, is_dir, size, sha256, trash_path, deleted_by_id, deleted_by_name, deleted_at, expires_at
		FROM shared_trash WHERE id=?`, id).
		Scan(&it.ID, &it.RelPath, &it.Name, &dirInt, &it.Size, &it.SHA256, &it.TrashPath,
			&it.DeletedByID, &it.DeletedByName, &it.DeletedAt, &it.ExpiresAt)
	if errors.Is(err, sql.ErrNoRows) {
		return TrashItem{}, ErrNotFound
	}
	it.IsDir = dirInt != 0
	return it, err
}

type TrashBlob struct {
	SHA256   []byte
	Size     int64
	FilePath string
}

func (s *Store) PutTrashBlobs(trashID string, blobs []TrashBlob) error {
	if len(blobs) == 0 {
		return nil
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	tx, err := s.db.Begin()
	if err != nil {
		return err
	}
	defer tx.Rollback()
	stmt, err := tx.Prepare(`INSERT INTO shared_trash_blobs(trash_id, sha256, size, file_path) VALUES(?, ?, ?, ?)`)
	if err != nil {
		return err
	}
	defer stmt.Close()
	for _, b := range blobs {
		if len(b.SHA256) == 0 {
			continue
		}
		if _, err := stmt.Exec(trashID, b.SHA256, b.Size, b.FilePath); err != nil {
			return err
		}
	}
	return tx.Commit()
}

func (s *Store) FindTrashBySHA256(sum []byte, size int64) (TrashItem, error) {
	if len(sum) == 0 {
		return TrashItem{}, ErrNotFound
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	var it TrashItem
	var dirInt int
	err := s.db.QueryRow(`SELECT id, rel_path, name, is_dir, size, sha256, trash_path, deleted_by_id, deleted_by_name, deleted_at, expires_at
		FROM shared_trash WHERE sha256=? AND size=? AND is_dir=0 ORDER BY deleted_at DESC LIMIT 1`, sum, size).
		Scan(&it.ID, &it.RelPath, &it.Name, &dirInt, &it.Size, &it.SHA256, &it.TrashPath,
			&it.DeletedByID, &it.DeletedByName, &it.DeletedAt, &it.ExpiresAt)
	if err == nil {
		it.IsDir = dirInt != 0
		return it, nil
	}
	if !errors.Is(err, sql.ErrNoRows) {
		return TrashItem{}, err
	}
	// 兜底查找被整目录移入回收站的子文件索引（支持目录重命名跨清单 0 字节秒传）
	var tid, fp string
	bErr := s.db.QueryRow(`SELECT trash_id, file_path FROM shared_trash_blobs WHERE sha256=? AND size=? LIMIT 1`, sum, size).Scan(&tid, &fp)
	if errors.Is(bErr, sql.ErrNoRows) {
		return TrashItem{}, ErrNotFound
	}
	if bErr != nil {
		return TrashItem{}, bErr
	}
	return TrashItem{ID: tid, Size: size, SHA256: sum, TrashPath: fp}, nil
}

func (s *Store) DeleteTrashRow(id string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, _ = s.db.Exec(`DELETE FROM shared_trash_blobs WHERE trash_id=?`, id)
	_, err := s.db.Exec(`DELETE FROM shared_trash WHERE id=?`, id)
	return err
}

func (s *Store) TrashStats() (count int, totalBytes int64) {
	s.mu.Lock()
	defer s.mu.Unlock()
	_ = s.db.QueryRow(`SELECT COUNT(*), COALESCE(SUM(size), 0) FROM shared_trash`).Scan(&count, &totalBytes)
	return count, totalBytes
}

// ── 冲突 ──

func (s *Store) PutConflict(c ConflictItem) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, err := s.db.Exec(`
INSERT OR REPLACE INTO shared_conflicts(id, rel_path, conflict_path, kind, peer_device_id, peer_device_name, created_at)
VALUES(?, ?, ?, ?, ?, ?, ?)`,
		c.ID, c.RelPath, c.ConflictPath, c.Kind, c.PeerDeviceID, c.PeerDeviceName, c.CreatedAt,
	)
	return err
}

func (s *Store) ListConflicts() ([]ConflictItem, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	rows, err := s.db.Query(`SELECT id, rel_path, conflict_path, kind, peer_device_id, peer_device_name, created_at
		FROM shared_conflicts ORDER BY created_at DESC`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []ConflictItem
	for rows.Next() {
		var c ConflictItem
		if err := rows.Scan(&c.ID, &c.RelPath, &c.ConflictPath, &c.Kind, &c.PeerDeviceID, &c.PeerDeviceName, &c.CreatedAt); err != nil {
			return nil, err
		}
		out = append(out, c)
	}
	return out, rows.Err()
}

func (s *Store) GetConflict(id string) (ConflictItem, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	var c ConflictItem
	err := s.db.QueryRow(`SELECT id, rel_path, conflict_path, kind, peer_device_id, peer_device_name, created_at
		FROM shared_conflicts WHERE id=?`, id).
		Scan(&c.ID, &c.RelPath, &c.ConflictPath, &c.Kind, &c.PeerDeviceID, &c.PeerDeviceName, &c.CreatedAt)
	if errors.Is(err, sql.ErrNoRows) {
		return ConflictItem{}, ErrNotFound
	}
	return c, err
}

func (s *Store) DeleteConflict(id string) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, err := s.db.Exec(`DELETE FROM shared_conflicts WHERE id=?`, id)
	return err
}

// ── 同步动态日志（保留最近 200 条）──

func (s *Store) AppendEvent(kind, relPath, peerName, message string) {
	s.mu.Lock()
	defer s.mu.Unlock()
	_, _ = s.db.Exec(`INSERT INTO shared_events(at_unix, kind, rel_path, peer_name, message) VALUES(?, ?, ?, ?, ?)`,
		time.Now().Unix(), kind, relPath, peerName, message)
	_, _ = s.db.Exec(`DELETE FROM shared_events WHERE id NOT IN (SELECT id FROM shared_events ORDER BY id DESC LIMIT 200)`)
}

func (s *Store) ListEvents(limit int) ([]EventItem, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if limit <= 0 || limit > 200 {
		limit = 100
	}
	rows, err := s.db.Query(`SELECT id, at_unix, kind, rel_path, peer_name, message FROM shared_events ORDER BY id DESC LIMIT ?`, limit)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []EventItem
	for rows.Next() {
		var ev EventItem
		if err := rows.Scan(&ev.ID, &ev.AtUnix, &ev.Kind, &ev.RelPath, &ev.PeerName, &ev.Message); err != nil {
			return nil, err
		}
		out = append(out, ev)
	}
	return out, rows.Err()
}

func boolInt(b bool) int {
	if b {
		return 1
	}
	return 0
}
