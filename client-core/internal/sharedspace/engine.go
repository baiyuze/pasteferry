package sharedspace

import (
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"log/slog"
	"os"
	"path"
	"path/filepath"
	"runtime"
	"slices"
	"sort"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/pion/webrtc/v4"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	"github.com/baiyuze/pasteferry/client-core/internal/docpreview"
	"github.com/baiyuze/pasteferry/client-core/internal/transport/p2p"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

const (
	spaceProtocolVersion  = "v1"
	manifestPageSize      = 250
	tombstoneRetentionSec = 30 * 86400
	periodicRescanEvery   = 5 * time.Minute
	massDeleteMinFiles    = 50
	massDeleteMinBytes    = 1 << 30 // 1 GiB
	massDeleteMinRatio    = 0.50
)

// PeerInfo 描述某台已配对设备与共享空间相关的实时状态（由 peers.Manager 提供）。
type PeerInfo struct {
	ID            string
	Name          string
	Platform      string
	Online        bool
	Connected     bool
	Relayed       bool
	OfficialRelay bool
	Connection    pb.ConnectionKind
	Supported     bool // 对方声明了 shared_space_v1 或 shared_space_off
	Enabled       bool // 对方声明了 shared_space_v1
	AppVersion    string
}

type Options struct {
	Logger     *slog.Logger
	DeviceID   string
	DataDir    string
	LoadConfig func() config.Config
	SaveConfig func(config.Config) error

	Send       func(deviceID string, msg *pb.PeerMessage) error
	OpenStream func(deviceID, label string) (*webrtc.DataChannel, error)
	ListenLAN  func(deviceID string) (addr string, accept func(ctx context.Context) (io.ReadCloser, string, error), ok bool)
	DialLAN    func(ctx context.Context, deviceID, addr, label string) (io.WriteCloser, error)

	Peer                func(deviceID string) PeerInfo
	PairedPeers         func() []PeerInfo
	BroadcastFeatures   func()
	RelayRemainingBytes func() (remaining int64, known bool)
	Inhibit             func() (release func())
	OnStatusChanged     func(*pb.SharedSpaceStatus)
}

type circuitBreakerState struct {
	Triggered    bool
	Reason       string
	DeletedCount int32
	DeletedBytes int64
	TotalBefore  int32
	PendingPaths []string // 被熔断拦截的待删路径
}

type Engine struct {
	opts  Options
	log   *slog.Logger
	store *Store
	trash *TrashManager

	ctx  context.Context
	stop context.CancelFunc
	wg   sync.WaitGroup

	watcher *dirWatcher
	deb     *debouncer

	mu                  sync.Mutex
	running             bool
	rootDir             string
	rootReal            string // EvalSymlinks 后的真实路径，匹配 macOS FSEvents 上报的 canonical path
	spaceUUID           string
	initialMerge        bool
	rootUnavailable     bool
	permissionPaused    bool
	errorCode           string
	errorDetail         string
	scanning            bool
	lastSyncUnix        int64
	nextSyncUnix        int64
	circuitBreaker      circuitBreakerState
	pullQueue           []pullTask
	activePulls         map[string]*activePull
	activePullsByPath   map[string]string
	activePeerPullCount map[string]int
	relayPaused         map[string]*RemoteEntry
	lockedRetries       map[string]*lockedItem
	peerInitialMerge    map[string]bool
	initialMergeDone    map[string]bool // 已完成首次合并的对端，避免启动竞态下重复发送 InitialMerge=true 触发全量重推
	lastHelloReplySeq   map[string]uint64
	lastHelloReplyAt    map[string]time.Time
	lastManifestSent    map[string]time.Time
	lastFullFallback    map[string]time.Time
	skippedInvalid      map[string]string // Windows 非法文件名缓存（relPath -> reason），防重复刷屏并供 UI 展示
	reconcileBusy       map[string]bool      // 串行化单对端对账，批量到达 300+ 清单时自动合并为 1~2 趟
	reconcileAgain      map[string]bool
	reconcileAllowRelay map[string]bool
	activeManifests     map[string]int       // 按对端隔离的在途并发清单页计数，避免对端 C 的清单吞掉对端 A 的对账触发
	pendingGapSeq       map[string]uint64    // 同对端并发清单入库期间累计发现的序号空洞最大值
	lanDialFailedUntil  map[string]time.Time // 对端局域网直连拨号失败后短暂跳过（2分钟），避免跨网段/NAT 每文件白等 2 秒
	explicitSyncUntil   time.Time            // 手动/定时同步窗口：窗口内收到对端清单立刻触发落盘
	intervalStop        chan struct{}

	// 测试可注入钩子（生产环境使用默认 OS 行为）
	targetOS       string
	writeLockCheck func(abs string) bool

	revision    atomic.Int64
	notifyDirty chan struct{}
	scanMu      sync.Mutex // 串行化扫描，避免并发重复入库
}

func New(opts Options) (*Engine, error) {
	if opts.Logger == nil {
		opts.Logger = slog.Default()
	}
	st, err := OpenStore(filepath.Join(opts.DataDir, "shared_space.db"))
	if err != nil {
		return nil, err
	}
	ctx, cancel := context.WithCancel(context.Background())
	e := &Engine{
		opts:                opts,
		log:                 opts.Logger,
		store:               st,
		trash:               NewTrashManager(filepath.Join(opts.DataDir, "shared-trash"), st),
		ctx:                 ctx,
		stop:                cancel,
		activePulls:         make(map[string]*activePull),
		activePullsByPath:   make(map[string]string),
		activePeerPullCount: make(map[string]int),
		relayPaused:         make(map[string]*RemoteEntry),
		lockedRetries:       make(map[string]*lockedItem),
		peerInitialMerge:    make(map[string]bool),
		initialMergeDone:    make(map[string]bool),
		lastHelloReplySeq:   make(map[string]uint64),
		lastHelloReplyAt:    make(map[string]time.Time),
		lastManifestSent:    make(map[string]time.Time),
		lastFullFallback:    make(map[string]time.Time),
		skippedInvalid:      make(map[string]string),
		reconcileBusy:       make(map[string]bool),
		reconcileAgain:      make(map[string]bool),
		reconcileAllowRelay: make(map[string]bool),
		activeManifests:     make(map[string]int),
		pendingGapSeq:       make(map[string]uint64),
		lanDialFailedUntil:  make(map[string]time.Time),
		notifyDirty:         make(chan struct{}, 1),
	}
	e.deb = newDebouncer(
		func(relPath string, fromHotSnapshot bool) {
			e.handleDebouncedPath(relPath, fromHotSnapshot)
		},
		func(relPath string, hot bool) {
			if e.ctx.Err() != nil {
				return
			}
			if cur, err := e.store.GetLocal(relPath); err == nil && cur.LocalStatus == StatusMissingAfterSync {
				return
			}
			if hot {
				_ = e.store.UpdateLocalStatusOnly(relPath, StatusHotWriting, "正在持续写入，已降低同步频率")
			} else {
				_ = e.store.UpdateLocalStatusOnly(relPath, StatusNormal, "")
			}
			e.notifyStatusChanged()
		},
	)
	e.watcher = newDirWatcher(e.onWatchEvent, func() {
		go e.scanAndBroadcast(false)
	})
	return e, nil
}

func (e *Engine) Start() {
	raiseNofileLimit()
	e.wg.Add(1)
	go e.notifyLoop()
	e.wg.Add(1)
	go e.housekeepingLoop()
	e.ApplyConfig()
	go e.cleanupOrphanTempFiles()
}

func (e *Engine) Close() {
	e.stop()
	e.stopIntervalLoop()
	e.watcher.Stop()
	e.deb.Close()
	e.mu.Lock()
	for _, ap := range e.activePulls {
		if ap.cancelFunc != nil {
			ap.cancelFunc()
		}
	}
	e.mu.Unlock()
	e.wg.Wait()
	_ = e.store.Close()
}

func (e *Engine) notifyLoop() {
	defer e.wg.Done()
	for {
		select {
		case <-e.ctx.Done():
			return
		case <-e.notifyDirty:
			// 合并 120ms 内的突发状态推送
			select {
			case <-time.After(120 * time.Millisecond):
			case <-e.ctx.Done():
				return
			}
			if e.opts.OnStatusChanged != nil {
				e.opts.OnStatusChanged(e.Status())
			}
		}
	}
}

func (e *Engine) notifyStatusChanged() {
	e.revision.Add(1)
	select {
	case e.notifyDirty <- struct{}{}:
	default:
	}
}

func (e *Engine) housekeepingLoop() {
	defer e.wg.Done()
	rootCheck := time.NewTicker(5 * time.Second)
	rescan := time.NewTicker(periodicRescanEvery)
	gcTick := time.NewTicker(30 * time.Minute)
	defer rootCheck.Stop()
	defer rescan.Stop()
	defer gcTick.Stop()

	for {
		select {
		case <-e.ctx.Done():
			return
		case <-rootCheck.C:
			e.checkRootAndRetries()
		case <-rescan.C:
			cfg := e.opts.LoadConfig()
			if cfg.SharedSpaceEnabled && cfg.EffectiveSharedSpaceSyncMode() == config.SharedSpaceModeRealtime {
				go e.scanAndBroadcast(false)
			}
		case <-gcTick.C:
			cfg := e.opts.LoadConfig()
			e.deb.Prune()
			e.trash.GC(time.Now().Unix(), cfg.EffectiveSharedSpaceTrashMaxBytes())
			_, _ = e.store.GCTombstones(time.Now().Unix() - tombstoneRetentionSec)
			e.cleanupOrphanTempFiles()
		}
	}
}

func (e *Engine) checkRootAndRetries() {
	e.mu.Lock()
	running := e.running
	root := e.rootDir
	wasUnavailable := e.rootUnavailable
	now := time.Now()
	var dueLocked bool
	for _, it := range e.lockedRetries {
		if !now.Before(it.nextAt) {
			dueLocked = true
			break
		}
	}
	e.mu.Unlock()

	if !running || root == "" {
		return
	}
	ok := e.verifyRootMarker(root)
	if !ok && !wasUnavailable {
		e.mu.Lock()
		e.rootUnavailable = true
		e.errorCode = "root_unavailable"
		e.errorDetail = "共享文件夹暂时不可访问（外置盘可能已拔出或目录被移走），恢复后自动继续"
		e.mu.Unlock()
		e.watcher.Stop()
		e.store.AppendEvent("error", "", "", "共享文件夹不可访问，同步已暂停")
		e.notifyStatusChanged()
		return
	}
	if ok && wasUnavailable {
		rootReal := root
		if r, err := filepath.EvalSymlinks(root); err == nil && r != "" {
			rootReal = r
		}
		e.mu.Lock()
		e.rootReal = rootReal
		e.rootUnavailable = false
		e.errorCode = ""
		e.errorDetail = ""
		e.mu.Unlock()
		cfg := e.opts.LoadConfig()
		if cfg.EffectiveSharedSpaceSyncMode() == config.SharedSpaceModeRealtime {
			_, _ = e.watcher.Start(rootReal)
		}
		e.store.AppendEvent("system", "", "", "共享文件夹已恢复可访问，继续同步")
		e.notifyStatusChanged()
		go func() {
			e.scanAndBroadcast(false)
			e.reconcileAllPeers(false)
			e.greetAllPeers()
		}()
		return
	}
	if ok && dueLocked {
		go e.reconcileAllPeers(false)
	}
}

// ApplyConfig 根据最新配置热启停共享空间、切换目录（自动安全合并）或切换同步模式。
func (e *Engine) ApplyConfig() {
	cfg := e.opts.LoadConfig()
	if !cfg.SharedSpaceEnabled {
		e.stopSpace()
		return
	}
	root := cfg.EffectiveSharedSpaceDir()
	mode := cfg.EffectiveSharedSpaceSyncMode()
	intervalMin := cfg.EffectiveSharedSpaceIntervalMinutes()

	if err := os.MkdirAll(root, 0o755); err != nil {
		e.mu.Lock()
		e.running = false
		e.rootDir = root
		e.permissionPaused = true
		e.errorCode = "permission_denied"
		e.errorDetail = fmt.Sprintf("无法创建或访问共享文件夹: %v", err)
		e.mu.Unlock()
		e.notifyStatusChanged()
		return
	}

	lastDir, _ := e.store.GetMeta("last_dir")
	dirChanged := lastDir != "" && !samePath(lastDir, root)
	initialized, _ := e.store.GetMeta("initialized")

	if dirChanged {
		// 更换目录：绝不删旧目录文件，清空同步状态表并抬升版本下界，按 Union Merge 安全对齐
		_ = e.store.ClearLocalState(e.opts.DeviceID)
		_ = e.store.SetMeta("initialized", "")
		initialized = ""
		e.mu.Lock()
		clear(e.initialMergeDone)
		e.mu.Unlock()
		e.store.AppendEvent("system", "", "", fmt.Sprintf("已切换共享文件夹至 %s（安全合并模式）", root))
	}

	spaceUUID, err := e.ensureRootMarker(root)
	if err != nil {
		e.mu.Lock()
		e.running = false
		e.rootDir = root
		e.permissionPaused = true
		e.errorCode = "permission_denied"
		e.errorDetail = fmt.Sprintf("共享文件夹不可写: %v", err)
		e.mu.Unlock()
		e.notifyStatusChanged()
		return
	}

	_ = e.store.SetMeta("last_dir", root)
	initialMerge := initialized == ""

	// 清理已排除设备的对端视图数据
	for _, ex := range cfg.SharedSpaceExcludedPeers {
		_ = e.store.DeletePeerData(ex)
	}

	rootReal := root
	if r, err := filepath.EvalSymlinks(root); err == nil && r != "" {
		rootReal = r
	}

	e.mu.Lock()
	e.running = true
	e.rootDir = root
	e.rootReal = rootReal
	e.spaceUUID = spaceUUID
	e.initialMerge = initialMerge
	e.rootUnavailable = false
	e.permissionPaused = false
	e.errorCode = ""
	e.errorDetail = ""
	e.circuitBreaker = circuitBreakerState{}
	e.mu.Unlock()

	// 按同步模式启停实时监听与周期定时器（macOS FSEvents 需基于 EvalSymlinks 真实路径监听）
	e.stopIntervalLoop()
	if mode == config.SharedSpaceModeRealtime {
		if _, err := e.watcher.Start(rootReal); err != nil {
			e.log.Warn("启动共享空间目录监听失败", "dir", rootReal, "err", err)
		}
	} else {
		e.watcher.Stop()
	}
	if mode == config.SharedSpaceModeInterval {
		e.startIntervalLoop(time.Duration(intervalMin) * time.Minute)
	} else {
		e.mu.Lock()
		e.nextSyncUnix = 0
		e.mu.Unlock()
	}

	if e.opts.BroadcastFeatures != nil {
		e.opts.BroadcastFeatures()
	}
	e.notifyStatusChanged()

	go func() {
		e.scanAndBroadcast(initialMerge)
		if initialMerge {
			_ = e.store.SetMeta("initialized", "1")
		}
		if mode == config.SharedSpaceModeRealtime {
			e.reconcileAllPeers(false)
		}
		e.greetAllPeers()
	}()
}

func (e *Engine) stopSpace() {
	e.stopIntervalLoop()
	e.watcher.Stop()
	e.mu.Lock()
	wasRunning := e.running
	e.running = false
	e.rootUnavailable = false
	e.permissionPaused = false
	e.errorCode = ""
	e.errorDetail = ""
	e.nextSyncUnix = 0
	e.pullQueue = nil
	for _, ap := range e.activePulls {
		if ap.cancelFunc != nil {
			ap.cancelFunc()
		}
	}
	e.mu.Unlock()
	if wasRunning && e.opts.BroadcastFeatures != nil {
		e.opts.BroadcastFeatures()
	}
	e.notifyStatusChanged()
}

func (e *Engine) startIntervalLoop(interval time.Duration) {
	stopCh := make(chan struct{})
	e.mu.Lock()
	e.intervalStop = stopCh
	e.nextSyncUnix = time.Now().Add(interval).Unix()
	e.mu.Unlock()

	e.wg.Add(1)
	go func() {
		defer e.wg.Done()
		t := time.NewTicker(interval)
		defer t.Stop()
		for {
			select {
			case <-e.ctx.Done():
				return
			case <-stopCh:
				return
			case <-t.C:
				e.mu.Lock()
				e.nextSyncUnix = time.Now().Add(interval).Unix()
				e.mu.Unlock()
				e.runExplicitSync()
			}
		}
	}()
}

func (e *Engine) stopIntervalLoop() {
	e.mu.Lock()
	ch := e.intervalStop
	e.intervalStop = nil
	e.mu.Unlock()
	if ch != nil {
		close(ch)
	}
}

func (e *Engine) ensureRootMarker(root string) (string, error) {
	markerPath := filepath.Join(root, SpaceIDFile)
	if raw, err := os.ReadFile(markerPath); err == nil {
		u := strings.TrimSpace(string(raw))
		if u != "" {
			_ = e.store.SetMeta("space_id", u)
			return u, nil
		}
	}
	u := newRandomID() + newRandomID()
	if err := os.WriteFile(markerPath, []byte(u+"\n"), 0o600); err != nil {
		return "", err
	}
	_ = e.store.SetMeta("space_id", u)
	return u, nil
}

func (e *Engine) verifyRootMarker(root string) bool {
	if root == "" {
		return false
	}
	fi, err := os.Stat(root)
	if err != nil || !fi.IsDir() {
		return false
	}
	raw, err := os.ReadFile(filepath.Join(root, SpaceIDFile))
	if err != nil {
		return false
	}
	e.mu.Lock()
	want := e.spaceUUID
	e.mu.Unlock()
	return want == "" || strings.TrimSpace(string(raw)) == want
}

func (e *Engine) activeRoot() string {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.running || e.rootUnavailable || e.permissionPaused {
		return ""
	}
	return e.rootDir
}

// ── 目录监听与扫描 ──

func (e *Engine) onWatchEvent(ev WatchEvent) {
	e.mu.Lock()
	running := e.running && !e.rootUnavailable && !e.permissionPaused
	root := e.rootDir
	rootReal := e.rootReal
	e.mu.Unlock()
	if !running || root == "" {
		return
	}
	// Office ~$ 锁文件消失时，立即提前唤醒被锁住的重试队列
	base := path.Base(strings.ReplaceAll(ev.AbsPath, `\`, "/"))
	if IsOfficeLockFile(base) && (ev.IsRemove || ev.IsRename) {
		e.wakeLockedRetries()
		return
	}
	rel, err := RelFromLocal(root, ev.AbsPath)
	if err != nil && rootReal != "" && rootReal != root {
		rel, err = RelFromLocal(rootReal, ev.AbsPath)
	}
	if err != nil {
		return
	}
	info, statErr := os.Lstat(ev.AbsPath)
	isDir := statErr == nil && info.IsDir()
	if ShouldIgnore(rel, isDir) {
		return
	}
	// 入口先做回环过滤：本机刚刚落盘的远端文件产生的内核事件直接丢弃，避免污染 hot_writing 计数
	if statErr == nil && !isDir && e.deb.MatchEcho(rel, info.Size(), info.ModTime().UnixNano()) {
		return
	}
	e.deb.Push(rel)
}

func (e *Engine) handleDebouncedPath(rel string, fromHotSnapshot bool) {
	root := e.activeRoot()
	if root == "" || !e.verifyRootMarker(root) {
		return
	}
	if e.isCircuitBreakerOpen() {
		return
	}
	cfg := e.opts.LoadConfig()
	if cfg.EffectiveSharedSpaceSyncMode() != config.SharedSpaceModeRealtime {
		return
	}
	abs, info, statErr := ResolveDiskPath(root, rel)
	if os.IsNotExist(statErr) {
		// 检查是否为子目录被删或单文件被删
		e.handleLocalDeletion(rel)
		return
	}
	if statErr != nil {
		return
	}
	// 跳过符号链接与云盘纯云端占位符
	if info.Mode()&os.ModeSymlink != 0 {
		e.store.AppendEvent("skipped", rel, "", "已跳过符号链接")
		return
	}
	if isCloudPlaceholder(abs, info) {
		e.store.AppendEvent("skipped", rel, "", "已跳过云盘纯云端占位符")
		return
	}
	if !info.IsDir() {
		// 持续写入态下，超过 5 MiB 且仍在高频写则暂缓直至停写
		if fromHotSnapshot && info.Size() > defaultHotLargeDefer {
			return
		}
		// 稳定性复检（非持续写入快照时等待 300ms 确认未在拷贝半截）
		delay := defaultStabilityDelay
		if fromHotSnapshot {
			delay = 0
		}
		stableInfo, ok := waitFileStable(abs, delay, e.checkFileWriteLocked)
		if !ok {
			if !fromHotSnapshot {
				e.deb.Push(rel)
			}
			return
		}
		info = stableInfo
	}

	if e.deb.MatchEcho(rel, info.Size(), info.ModTime().UnixNano()) {
		return
	}

	changed := e.indexSingleEntry(root, rel, abs, info, cfg)
	if info.IsDir() && len(changed) > 0 {
		// 整目录重命名（如 mv b/g0 b-renamed-g0）或从外部直接移入非空目录时，
		// macOS FSEvents / Windows ReadDirectoryChangesW / Linux inotify 往往只发新目录本身事件，
		// 不会逐条派发内部已有子文件事件；因此新目录入库时立即递归扫描其子树。
		changed = append(changed, e.indexNewDirSubtree(root, abs, cfg)...)
	}
	if len(changed) > 0 {
		e.broadcastLocalDelta(changed, "")
		e.notifyStatusChanged()
	}
}

func (e *Engine) indexNewDirSubtree(root, dirAbs string, cfg config.Config) []*LocalEntry {
	maxFiles := cfg.EffectiveSharedSpaceMaxFiles()
	existingFiles, _, _ := e.store.Stats()
	fileCount := int(existingFiles)
	var out []*LocalEntry

	_ = filepath.WalkDir(dirAbs, func(cur string, d fs.DirEntry, walkErr error) error {
		if e.ctx.Err() != nil {
			return fs.SkipAll
		}
		if walkErr != nil || cur == dirAbs {
			return nil
		}
		childRel, rErr := RelFromLocal(root, cur)
		if rErr != nil {
			return nil
		}
		if ShouldIgnore(childRel, d.IsDir()) {
			if d.IsDir() {
				return fs.SkipDir
			}
			return nil
		}
		if d.Type()&os.ModeSymlink != 0 {
			return nil
		}
		cInfo, infoErr := d.Info()
		if infoErr != nil {
			return nil
		}
		if isCloudPlaceholder(cur, cInfo) {
			return nil
		}
		if !cInfo.IsDir() {
			if e.deb.MatchEcho(childRel, cInfo.Size(), cInfo.ModTime().UnixNano()) {
				return nil
			}
			if e.checkFileWriteLocked(cur) {
				e.deb.Push(childRel)
				return nil
			}
			if fileCount >= maxFiles {
				return nil
			}
			fileCount++
		}
		if c := e.indexSingleEntry(root, childRel, cur, cInfo, cfg); len(c) > 0 {
			out = append(out, c...)
		}
		return nil
	})
	return out
}

func (e *Engine) handleLocalDeletion(rel string) {
	existing, err := e.store.GetLocal(rel)
	if err != nil || existing.Deleted {
		return
	}
	// 30 秒杀软防反向误删保护（Anti-AV-Bounce）
	if e.deb.IsWithinAVGuard(rel) {
		_ = e.store.UpdateLocalStatusOnly(rel, StatusMissingAfterSync, "同步落盘后立刻消失，疑似被杀毒软件拦截，未同步删除到其他电脑")
		e.store.AppendEvent("error", rel, "", "文件落地后立刻消失，疑似被杀毒软件拦截，已阻断反向删除")
		e.notifyStatusChanged()
		return
	}

	now := time.Now().Unix()
	var deletedEntries []*LocalEntry
	if existing.Kind == "dir" {
		// 目录下所有子项一并标墓碑
		all, _ := e.store.ListAllLocal()
		prefix := rel + "/"
		for _, item := range all {
			if item.Deleted {
				continue
			}
			if item.RelPath == rel || strings.HasPrefix(item.RelPath, prefix) {
				deletedEntries = append(deletedEntries, item)
			}
		}
	} else {
		deletedEntries = []*LocalEntry{existing}
	}

	// 检查是否触发批量误删熔断
	if e.checkMassDeleteBreaker(deletedEntries) {
		return
	}

	var changed []*LocalEntry
	for _, item := range deletedEntries {
		item.Deleted = true
		item.DeletedAt = now
		item.DeletedBy = e.opts.DeviceID
		item.Version = item.Version.Bump(e.opts.DeviceID)
		item.LastDeviceID = e.opts.DeviceID
		item.LastModUnix = now
		item.LocalStatus = StatusNormal
		if err := e.store.UpsertLocal(item); err == nil {
			changed = append(changed, item)
		}
	}
	if len(changed) > 0 {
		e.store.AppendEvent("delete_out", rel, "", "本机已删除并通知其他设备")
		e.broadcastLocalDelta(changed, "")
		e.notifyStatusChanged()
	}
}

func (e *Engine) checkMassDeleteBreaker(toDelete []*LocalEntry) bool {
	totalFiles, _, _ := e.store.Stats()
	if totalFiles == 0 {
		return false
	}
	var delFiles int32
	var delBytes int64
	var paths []string
	for _, it := range toDelete {
		paths = append(paths, it.RelPath)
		if it.Kind == "file" {
			delFiles++
			delBytes += it.Size
		}
	}
	ratio := float64(delFiles) / float64(totalFiles)
	if (int(delFiles) >= massDeleteMinFiles && ratio >= massDeleteMinRatio) ||
		(delBytes >= massDeleteMinBytes && ratio >= massDeleteMinRatio) {
		e.mu.Lock()
		e.circuitBreaker = circuitBreakerState{
			Triggered:    true,
			Reason:       "mass_delete",
			DeletedCount: delFiles,
			DeletedBytes: delBytes,
			TotalBefore:  int32(totalFiles),
			PendingPaths: paths,
		}
		e.mu.Unlock()
		e.store.AppendEvent("error", "", "", fmt.Sprintf("触发批量删除保护：检测到移除了 %d 个文件，已暂停同步等待确认", delFiles))
		e.notifyStatusChanged()
		return true
	}
	return false
}

func (e *Engine) isCircuitBreakerOpen() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.circuitBreaker.Triggered
}

// scanAndBroadcast 全目录轻量扫描（基于 local_mtime_ns + size 快速跳过未变更文件），并广播增量。
func (e *Engine) scanAndBroadcast(isInitial bool) {
	e.scanMu.Lock()
	defer e.scanMu.Unlock()

	root := e.activeRoot()
	if root == "" || !e.verifyRootMarker(root) || e.isCircuitBreakerOpen() {
		return
	}

	e.mu.Lock()
	e.scanning = true
	e.mu.Unlock()
	e.notifyStatusChanged()
	defer func() {
		e.mu.Lock()
		e.scanning = false
		e.lastSyncUnix = time.Now().Unix()
		e.mu.Unlock()
		e.notifyStatusChanged()
	}()

	cfg := e.opts.LoadConfig()
	existingList, err := e.store.ListAllLocal()
	if err != nil {
		return
	}
	existingMap := make(map[string]*LocalEntry, len(existingList))
	for _, it := range existingList {
		existingMap[it.RelPath] = it
	}

	seen := make(map[string]bool)
	var changed []*LocalEntry
	maxFiles := cfg.EffectiveSharedSpaceMaxFiles()
	fileCount := 0
	limitHit := false

	_ = filepath.WalkDir(root, func(cur string, d fs.DirEntry, walkErr error) error {
		if e.ctx.Err() != nil {
			return fs.SkipAll
		}
		if walkErr != nil || cur == root {
			return nil
		}
		rel, rErr := RelFromLocal(root, cur)
		if rErr != nil {
			return nil
		}
		if ShouldIgnore(rel, d.IsDir()) {
			if d.IsDir() {
				return fs.SkipDir
			}
			return nil
		}
		if d.Type()&os.ModeSymlink != 0 {
			return nil
		}
		info, infoErr := d.Info()
		if infoErr != nil {
			return nil
		}
		if isCloudPlaceholder(cur, info) {
			return nil
		}
		if !info.IsDir() {
			fileCount++
			if fileCount > maxFiles {
				limitHit = true
				return nil
			}
		}
		seen[rel] = true
		if old, ok := existingMap[rel]; ok && !old.Deleted {
			if old.Kind == "dir" && info.IsDir() {
				return nil
			}
			if old.Kind == "file" && !info.IsDir() &&
				old.Size == info.Size() &&
				old.LocalMTimeNS == info.ModTime().UnixNano() &&
				old.LocalStatus == StatusNormal {
				return nil
			}
		}
		if c := e.indexSingleEntry(root, rel, cur, info, cfg); len(c) > 0 {
			changed = append(changed, c...)
		}
		return nil
	})

	if limitHit {
		e.mu.Lock()
		e.errorCode = "file_limit_reached"
		e.errorDetail = fmt.Sprintf("共享空间文件数超过上限（%d），超出部分暂不索引", maxFiles)
		e.mu.Unlock()
	} else {
		e.mu.Lock()
		if e.errorCode == "file_limit_reached" {
			e.errorCode = ""
			e.errorDetail = ""
		}
		e.mu.Unlock()
	}

	// 检测扫描中消失的已索引条目（首次初始化不生成删除墓碑）
	if !isInitial {
		var vanished []*LocalEntry
		for _, old := range existingList {
			if old.Deleted || seen[old.RelPath] {
				continue
			}
			if e.deb.IsWithinAVGuard(old.RelPath) {
				_ = e.store.UpdateLocalStatusOnly(old.RelPath, StatusMissingAfterSync, "同步落盘后立刻消失，疑似被杀毒软件拦截")
				continue
			}
			vanished = append(vanished, old)
		}
		if len(vanished) > 0 && !e.checkMassDeleteBreaker(vanished) {
			now := time.Now().Unix()
			for _, v := range vanished {
				v.Deleted = true
				v.DeletedAt = now
				v.DeletedBy = e.opts.DeviceID
				v.Version = v.Version.Bump(e.opts.DeviceID)
				v.LastDeviceID = e.opts.DeviceID
				v.LastModUnix = now
				v.LocalStatus = StatusNormal
				if err := e.store.UpsertLocal(v); err == nil {
					changed = append(changed, v)
				}
			}
		}
	}

	if len(changed) > 0 && !isInitial {
		e.broadcastLocalDelta(changed, "")
	}
}

func (e *Engine) indexSingleEntry(root, rel, abs string, info os.FileInfo, cfg config.Config) []*LocalEntry {
	now := time.Now().Unix()
	old, oldErr := e.store.GetLocal(rel)
	var ver VersionVector
	if oldErr == nil {
		ver = old.Version
	}

	bumpSelf := func(v VersionVector) VersionVector {
		out := v.Bump(e.opts.DeviceID)
		if floor := e.store.VersionFloor(); out[e.opts.DeviceID] < floor {
			out[e.opts.DeviceID] = floor
		}
		return out
	}

	if info.IsDir() {
		if oldErr == nil && !old.Deleted && old.Kind == "dir" {
			return nil
		}
		entry := &LocalEntry{
			RelPath:      rel,
			ParentDir:    ParentDir(rel),
			FoldPath:     FoldPath(rel),
			Kind:         "dir",
			MTimeUnix:    info.ModTime().Unix(),
			LocalMTimeNS: info.ModTime().UnixNano(),
			Version:      bumpSelf(ver),
			LastDeviceID: e.opts.DeviceID,
			LastModUnix:  now,
			Deleted:      false,
			LocalStatus:  StatusNormal,
		}
		if err := e.store.UpsertLocal(entry); err != nil {
			return nil
		}
		return []*LocalEntry{entry}
	}

	// 单文件大小软上限保护（默认 4 GiB）
	maxFileBytes := cfg.EffectiveSharedSpaceMaxFileBytes()
	if info.Size() > maxFileBytes {
		entry := &LocalEntry{
			RelPath:      rel,
			ParentDir:    ParentDir(rel),
			FoldPath:     FoldPath(rel),
			Kind:         "file",
			Size:         info.Size(),
			MTimeUnix:    info.ModTime().Unix(),
			LocalMTimeNS: info.ModTime().UnixNano(),
			Version:      ver,
			LastDeviceID: e.opts.DeviceID,
			LastModUnix:  now,
			Deleted:      false,
			LocalStatus:  StatusSkippedTooLarge,
			StatusDetail: "超过单文件同步上限，超大文件请使用「隔空传送」",
		}
		_ = e.store.UpsertLocal(entry)
		e.store.AppendEvent("skipped", rel, "", "超过单文件大小上限，已跳过")
		return nil
	}

	sum, err := hashFile(abs)
	if err != nil {
		return nil
	}
	execBit := info.Mode()&0o111 != 0
	// Windows NTFS 不支持 POSIX 可执行位，保留已有元数据中的 ExecBit，防止把 Mac/Linux 的 chmod +x 抹掉
	if e.effectiveOS() == "windows" && oldErr == nil && !old.Deleted && old.Kind == "file" {
		execBit = old.ExecBit
	}

	// 内容与类型均未变化：只更新本机磁盘时间戳，不递增版本号也不广播
	if oldErr == nil && !old.Deleted && old.Kind == "file" && bytes.Equal(old.SHA256, sum) && old.ExecBit == execBit {
		return nil
	}

	entry := &LocalEntry{
		RelPath:      rel,
		ParentDir:    ParentDir(rel),
		FoldPath:     FoldPath(rel),
		Kind:         "file",
		Size:         info.Size(),
		MTimeUnix:    info.ModTime().Unix(),
		LocalMTimeNS: info.ModTime().UnixNano(),
		ExecBit:      execBit,
		SHA256:       sum,
		Version:      bumpSelf(ver),
		LastDeviceID: e.opts.DeviceID,
		LastModUnix:  now,
		Deleted:      false,
		LocalStatus:  StatusNormal,
	}
	if err := e.store.UpsertLocal(entry); err != nil {
		return nil
	}
	return []*LocalEntry{entry}
}

// ── 设备间协议处理（Hello / 1-RTT Delta / Reconciliation）──

func (e *Engine) PeerReady(peerID string) {
	if !e.isPeerAllowed(peerID) {
		return
	}
	e.sendHello(peerID, false)
}

func (e *Engine) PeerFeaturesChanged(peerID string) {
	if !e.isPeerAllowed(peerID) {
		e.notifyStatusChanged()
		return
	}
	e.notifyStatusChanged()
	e.sendHello(peerID, false)
}

func (e *Engine) PeerRemoved(peerID string) {
	_ = e.store.DeletePeerData(peerID)
	e.notifyStatusChanged()
}

func (e *Engine) Busy(peerID string) bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.activePeerPullCount[peerID] > 0
}

func (e *Engine) isPathPulling(relPath string) bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return e.activePullsByPath[relPath] != ""
}

// isPathQueued 报告拉取队列里是否有这个路径。
func (e *Engine) isPathQueued(relPath string) bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	for i := range e.pullQueue {
		if e.pullQueue[i].entry.RelPath == relPath {
			return true
		}
	}
	return false
}

func (e *Engine) HandleMessage(peerID string, msg *pb.PeerMessage) bool {
	if e.ctx.Err() != nil {
		return false
	}
	switch p := msg.GetPayload().(type) {
	case *pb.PeerMessage_SharedSpaceHello:
		e.wg.Add(1)
		go func() {
			defer e.wg.Done()
			if e.ctx.Err() == nil {
				e.handleHello(peerID, p.SharedSpaceHello)
			}
		}()
		return true
	case *pb.PeerMessage_SharedSpaceManifest:
		e.mu.Lock()
		e.activeManifests[peerID]++
		e.mu.Unlock()
		e.wg.Add(1)
		go func() {
			defer e.wg.Done()
			if e.ctx.Err() == nil {
				e.handleManifestWire(peerID, p.SharedSpaceManifest, true)
			} else {
				e.mu.Lock()
				if e.activeManifests[peerID] > 0 {
					e.activeManifests[peerID]--
				}
				e.mu.Unlock()
			}
		}()
		return true
	case *pb.PeerMessage_SharedSpacePullRequest:
		e.wg.Add(1)
		go func() {
			defer e.wg.Done()
			if e.ctx.Err() == nil {
				e.handlePullRequest(peerID, p.SharedSpacePullRequest)
			}
		}()
		return true
	case *pb.PeerMessage_SharedSpacePullAnswer:
		e.handlePullAnswer(p.SharedSpacePullAnswer)
		return true
	case *pb.PeerMessage_SharedSpacePullCancel:
		e.handlePullCancel(p.SharedSpacePullCancel)
		return true
	case *pb.PeerMessage_SharedSpacePullResult:
		return true
	default:
		return false
	}
}

func (e *Engine) HandleStream(peerID, label string, stream *p2p.Stream) {
	e.deliverPullStream(peerID, label, &streamReaderCloser{st: stream, r: stream.Reader()})
}

type streamReaderCloser struct {
	st *p2p.Stream
	r  io.Reader
}

func (s *streamReaderCloser) Read(b []byte) (int, error) { return s.r.Read(b) }
func (s *streamReaderCloser) Close() error               { return s.st.Close() }

func (e *Engine) greetAllPeers() {
	if e.opts.PairedPeers == nil {
		return
	}
	for _, p := range e.opts.PairedPeers() {
		if p.Connected && p.Enabled && !e.isPeerExcluded(p.ID) {
			e.sendHello(p.ID, false)
		}
	}
}

func (e *Engine) sendHello(peerID string, requestFull bool) {
	if !e.isPeerAllowed(peerID) || e.opts.Send == nil {
		return
	}
	rootHash, count, _ := e.store.ComputeRootHash()
	cursor := e.store.GetPeerCursor(peerID)
	e.mu.Lock()
	initMerge := e.initialMerge && !e.initialMergeDone[peerID]
	e.mu.Unlock()
	_ = e.opts.Send(peerID, &pb.PeerMessage{
		Payload: &pb.PeerMessage_SharedSpaceHello{
			SharedSpaceHello: &pb.SharedSpaceHello{
				SpaceProtocol:     spaceProtocolVersion,
				TotalEntries:      count,
				RootHash:          rootHash,
				InitialMerge:      initMerge,
				MaxLocalSeq:       e.store.MaxLocalSeq(),
				AckPeerSeq:        cursor.AckRemoteSeq,
				RequestFullResync: requestFull,
				SentAtUnix:        time.Now().Unix(),
			},
		},
	})
}

func (e *Engine) handleHello(peerID string, hello *pb.SharedSpaceHello) {
	if !e.isPeerAllowed(peerID) {
		return
	}
	// 估算本机与对端时钟偏差（仅用于真并发冲突决定谁留原名）
	cursor := e.store.GetPeerCursor(peerID)
	if hello.GetSentAtUnix() > 0 {
		cursor.ClockOffset = time.Now().Unix() - hello.GetSentAtUnix()
	}
	cursor.LastRootHash = hello.GetRootHash()
	_ = e.store.SavePeerCursor(cursor)

	e.mu.Lock()
	e.peerInitialMerge[peerID] = hello.GetInitialMerge()
	// 仅当对端已完成自身首次扫描（!InitialMerge）且为空目录或已持有游标时，才标记首次合并结束，
	// 避免对端刚启动尚未扫完本地文件时发来的 TotalEntries=0 提前关闭本机 Union Merge 保护
	if !hello.GetInitialMerge() && (hello.GetTotalEntries() == 0 || hello.GetAckPeerSeq() > 0) {
		e.initialMergeDone[peerID] = true
		if e.initialMerge {
			e.initialMerge = false
		}
	}
	lastSentManifest := e.lastManifestSent[peerID]
	lastFull := e.lastFullFallback[peerID]
	e.mu.Unlock()

	localHash, _, _ := e.store.ComputeRootHash()
	localMax := e.store.MaxLocalSeq()

	// 游标与 root_hash 完全一致且未要求全量纠偏 → 0 流量结束
	if !hello.GetRequestFullResync() && hello.GetAckPeerSeq() >= localMax && bytes.Equal(localHash, hello.GetRootHash()) {
		return
	}

	if hello.GetRequestFullResync() || (hello.GetAckPeerSeq() == 0 && localMax > 0 && (hello.GetInitialMerge() || !bytes.Equal(localHash, hello.GetRootHash()))) {
		e.sendFullManifest(peerID, hello.GetInitialMerge() || hello.GetRequestFullResync())
	} else if localMax > hello.GetAckPeerSeq() {
		e.sendDeltaSince(peerID, hello.GetAckPeerSeq(), hello.GetInitialMerge())
	} else if !bytes.Equal(localHash, hello.GetRootHash()) && localMax > 0 && hello.GetMaxLocalSeq() <= cursor.AckRemoteSeq &&
		!e.Busy(peerID) && time.Since(lastSentManifest) > 5*time.Second && time.Since(lastFull) > 30*time.Second {
		// 只有双方游标都已追平、近期无在途增量/下载，且 root_hash 仍持续失配时，才做一次限频全量兜底纠偏
		e.mu.Lock()
		e.lastFullFallback[peerID] = time.Now()
		e.mu.Unlock()
		e.sendFullManifest(peerID, true)
	}

	// 关键防竞态：如果对端的 max_local_seq 大于本机记录的 ack_remote_seq，
	// 说明对端有我还没收到的更新（例如启动扫描先后竞态），主动回发一次 Hello 带上我的 ack_peer_seq 请对端立刻补推！
	if hello.GetMaxLocalSeq() > cursor.AckRemoteSeq {
		e.mu.Lock()
		canReply := hello.GetMaxLocalSeq() > e.lastHelloReplySeq[peerID] || time.Since(e.lastHelloReplyAt[peerID]) >= 300*time.Millisecond
		if canReply {
			e.lastHelloReplySeq[peerID] = hello.GetMaxLocalSeq()
			e.lastHelloReplyAt[peerID] = time.Now()
		}
		e.mu.Unlock()
		if canReply {
			e.sendHello(peerID, false)
		}
	}
}

func (e *Engine) sendFullManifest(peerID string, includePeerOriginated bool) {
	all, err := e.store.ListAllLocal()
	if err != nil {
		return
	}
	e.sendManifestPages(peerID, all, false, includePeerOriginated, true)
}

func (e *Engine) sendDeltaSince(peerID string, afterSeq uint64, includePeerOriginated bool) {
	var all []*LocalEntry
	cur := afterSeq
	for {
		batch, err := e.store.ListLocalAfterSeq(cur, 2000)
		if err != nil || len(batch) == 0 {
			break
		}
		all = append(all, batch...)
		last := batch[len(batch)-1].LocalSeq
		if last <= cur || len(batch) < 2000 {
			break
		}
		cur = last
	}
	if len(all) == 0 {
		return
	}
	e.sendManifestPages(peerID, all, true, includePeerOriginated, true)
}

func (e *Engine) sendManifestPages(peerID string, list []*LocalEntry, isDelta, includePeerOriginated, advanceWatermark bool) {
	if len(list) == 0 {
		var through uint64
		if advanceWatermark {
			through = e.store.MaxLocalSeq()
		}
		_ = e.opts.Send(peerID, &pb.PeerMessage{
			Payload: &pb.PeerMessage_SharedSpaceManifest{
				SharedSpaceManifest: &pb.SharedSpaceManifest{
					IsDelta:    isDelta,
					PageIndex:  0,
					HasMore:    false,
					ThroughSeq: through,
				},
			},
		})
		return
	}
	for start, page := 0, uint32(0); start < len(list); start, page = start+manifestPageSize, page+1 {
		end := start + manifestPageSize
		if end > len(list) {
			end = len(list)
		}
		chunk := list[start:end]
		entries := make([]*pb.SharedSpaceEntry, 0, len(chunk))
		var maxSeq uint64
		for _, it := range chunk {
			if it.LocalSeq > maxSeq {
				maxSeq = it.LocalSeq
			}
			if it.LocalStatus == StatusSkippedTooLarge || it.LocalStatus == StatusSkippedInvalidName || it.LocalStatus == StatusSkippedCloudPlaceholder {
				continue
			}
			// 非初始合并/纠偏时，不再把原本就由对端自己发过来的条目回弹回去，仅推进对端的 ThroughSeq 游标
			if !includePeerOriginated && it.LastDeviceID == peerID {
				continue
			}
			entries = append(entries, localToWireEntry(it))
		}
		if len(entries) > 0 {
			e.mu.Lock()
			e.lastManifestSent[peerID] = time.Now()
			e.mu.Unlock()
		}
		var through uint64
		if advanceWatermark {
			through = maxSeq
		}
		_ = e.opts.Send(peerID, &pb.PeerMessage{
			Payload: &pb.PeerMessage_SharedSpaceManifest{
				SharedSpaceManifest: &pb.SharedSpaceManifest{
					IsDelta:    isDelta,
					PageIndex:  page,
					HasMore:    end < len(list),
					Entries:    entries,
					ThroughSeq: through,
				},
			},
		})
	}
}

func (e *Engine) broadcastLocalDelta(entries []*LocalEntry, excludePeer string) {
	if len(entries) == 0 || e.opts.PairedPeers == nil {
		return
	}
	for _, p := range e.opts.PairedPeers() {
		if p.ID == excludePeer || !p.Connected || !p.Enabled || e.isPeerExcluded(p.ID) {
			continue
		}
		// 实时点推增量不携带 ThroughSeq 水位，防止对端游标跨越中间空洞漏掉早先条目
		e.sendManifestPages(p.ID, entries, true, false, false)
	}
}

func (e *Engine) handleManifest(peerID string, m *pb.SharedSpaceManifest) {
	e.handleManifestWire(peerID, m, false)
}

func (e *Engine) handleManifestWire(peerID string, m *pb.SharedSpaceManifest, fromWire bool) {
	decremented := false
	finishWire := func(gapSeq uint64) (remaining int, mergedGap uint64) {
		e.mu.Lock()
		defer e.mu.Unlock()
		if gapSeq > e.pendingGapSeq[peerID] {
			e.pendingGapSeq[peerID] = gapSeq
		}
		if fromWire && !decremented {
			decremented = true
			if e.activeManifests[peerID] > 0 {
				e.activeManifests[peerID]--
			}
		}
		remaining = e.activeManifests[peerID]
		if remaining == 0 {
			mergedGap = e.pendingGapSeq[peerID]
			delete(e.pendingGapSeq, peerID)
		}
		return remaining, mergedGap
	}
	defer func() { finishWire(0) }()
	if !e.isPeerAllowed(peerID) {
		return
	}
	cursor := e.store.GetPeerCursor(peerID)
	var pointSeqs []uint64
	for _, we := range m.GetEntries() {
		rel, err := NormalizeRelPath(we.GetRelPath())
		if err != nil || ShouldIgnore(rel, we.GetIsDir()) {
			continue
		}
		kind := "file"
		if we.GetIsDir() {
			kind = "dir"
		}
		rem := &RemoteEntry{
			PeerID:       peerID,
			RelPath:      rel,
			ParentDir:    ParentDir(rel),
			Kind:         kind,
			Size:         we.GetSize(),
			MTimeUnix:    we.GetMtimeUnix(),
			ExecBit:      we.GetMode()&0o111 != 0,
			SHA256:       we.GetSha256(),
			Version:      VersionVector(we.GetVersion()).Clone(),
			RemoteSeq:    we.GetSeq(),
			LastDeviceID: we.GetLastDeviceId(),
			LastModUnix:  we.GetLastModUnix(),
			Deleted:      we.GetDeleted(),
			DeletedAt:    we.GetDeletedAtUnix(),
			DeletedBy:    we.GetDeletedBy(),
		}
		_ = e.store.UpsertRemote(rem)
		if rem.RemoteSeq > 0 {
			pointSeqs = append(pointSeqs, rem.RemoteSeq)
		}
	}
	// 水位推进规则：
	// - 若对端携带 ThroughSeq > 0（来自全量清单或按我方 AckPeerSeq 连续拉取的增量），直接推进连续水位；
	// - 若 ThroughSeq == 0（来自实时点推 broadcastLocalDelta），仅当严格连续（seq == AckRemoteSeq+1）才推进，
	//   若发现空洞（seq > AckRemoteSeq+1），保持原水位不变并限频发 Hello 请对端补齐空洞！
	var maxGapSeq uint64
	if m.GetThroughSeq() > 0 {
		if m.GetThroughSeq() > cursor.AckRemoteSeq {
			cursor.AckRemoteSeq = m.GetThroughSeq()
		}
	} else if len(pointSeqs) > 0 {
		slices.Sort(pointSeqs)
		for _, seq := range pointSeqs {
			if seq == cursor.AckRemoteSeq+1 {
				cursor.AckRemoteSeq = seq
			} else if seq > cursor.AckRemoteSeq+1 && seq > maxGapSeq {
				maxGapSeq = seq
			}
		}
	}
	_ = e.store.SavePeerCursor(cursor)

	// 仅当同一对端并发到达的所有清单页全部落库完毕后再统一检查空洞与对账，杜绝跨对端互相吞触发与多页乱序漏同步
	remActive, mergedGap := finishWire(maxGapSeq)
	if remActive > 0 {
		return
	}
	if mergedGap > 0 {
		e.mu.Lock()
		canAsk := time.Since(e.lastHelloReplyAt[peerID]) >= 400*time.Millisecond
		if canAsk {
			e.lastHelloReplySeq[peerID] = mergedGap
			e.lastHelloReplyAt[peerID] = time.Now()
		}
		e.mu.Unlock()
		if canAsk {
			e.sendHello(peerID, false)
		}
	}
	if m.GetHasMore() {
		// 还有下一页尚未到达网络；但若早到的 HasMore=false 页已先完成，仍需对本页新入库的条目补对账
		cfg := e.opts.LoadConfig()
		if cfg.EffectiveSharedSpaceSyncMode() == config.SharedSpaceModeRealtime || e.isExplicitSyncActive() {
			e.reconcilePeer(peerID, false)
		}
		return
	}

	// 若本机为「周期同步」或「手动同步」，且不在本次主动同步窗口内，只写入 remote_entries，不动本地磁盘
	cfg := e.opts.LoadConfig()
	if cfg.EffectiveSharedSpaceSyncMode() != config.SharedSpaceModeRealtime && !e.isExplicitSyncActive() {
		e.notifyStatusChanged()
		return
	}
	e.reconcilePeer(peerID, false)
}

func (e *Engine) reconcileAllPeers(allowRelay bool) {
	if e.opts.PairedPeers == nil {
		return
	}
	for _, p := range e.opts.PairedPeers() {
		if p.Connected && p.Enabled && !e.isPeerExcluded(p.ID) {
			e.reconcilePeer(p.ID, allowRelay)
		}
	}
}

func (e *Engine) reconcilePeer(peerID string, allowRelay bool) {
	// 串行化并合并同对端的突发对账：300 个文件同时到来时自动合并成 1~2 趟，避免并发竞态与 O(N^2) 读库
	e.mu.Lock()
	if e.reconcileBusy[peerID] {
		e.reconcileAgain[peerID] = true
		if allowRelay {
			e.reconcileAllowRelay[peerID] = true
		}
		e.mu.Unlock()
		return
	}
	e.reconcileBusy[peerID] = true
	e.mu.Unlock()

	defer func() {
		e.mu.Lock()
		delete(e.reconcileBusy, peerID)
		delete(e.reconcileAgain, peerID)
		delete(e.reconcileAllowRelay, peerID)
		e.mu.Unlock()
	}()

	curAllow := allowRelay
	for {
		e.reconcilePeerOnce(peerID, curAllow)
		e.mu.Lock()
		again := e.reconcileAgain[peerID]
		nextAllow := e.reconcileAllowRelay[peerID]
		e.reconcileAgain[peerID] = false
		e.reconcileAllowRelay[peerID] = false
		e.mu.Unlock()
		if !again || e.ctx.Err() != nil {
			return
		}
		curAllow = nextAllow
	}
}

func (e *Engine) reconcilePeerOnce(peerID string, allowRelay bool) {
	root := e.activeRoot()
	if root == "" || e.isCircuitBreakerOpen() {
		return
	}
	remotes, err := e.store.ListRemoteForPeer(peerID)
	if err != nil {
		return
	}
	cursor := e.store.GetPeerCursor(peerID)
	e.mu.Lock()
	localInit := e.initialMerge
	peerInit := e.peerInitialMerge[peerID]
	e.mu.Unlock()
	inUnionMerge := localInit || peerInit

	cfg := e.opts.LoadConfig()
	remoteMap := make(map[string]*RemoteEntry, len(remotes))
	for _, rem := range remotes {
		remoteMap[rem.RelPath] = rem
	}
	// 四阶段对账：
	// 1) 先创建所有非删除目录并登记防回环，确保子目录先于文件就绪且不被 watcher 误打本地版本；
	// 2) 对所有非删除文件优先同步执行本地同哈希秒传（此时旧路径/旧目录仍在磁盘，整目录重命名可 100% 零流量复用）；
	// 3) 同步执行所有删除（移入回收站并落库；若被删目录内存在并发新增/修改的存活子项，自动复活目录不误删子项）；
	// 4) 对剩余未命中本地复用的非删除文件异步调度网络拉取。
	for _, rem := range remotes {
		if !rem.Deleted && rem.Kind == "dir" {
			e.reconcileEntry(root, peerID, rem, remoteMap, cursor.ClockOffset, inUnionMerge, allowRelay, cfg)
		}
	}
	reused := make(map[string]bool)
	for _, rem := range remotes {
		if !rem.Deleted && rem.Kind == "file" {
			if e.tryReconcileReuseOnly(root, peerID, rem, inUnionMerge) {
				reused[rem.RelPath] = true
			}
		}
	}
	for _, rem := range remotes {
		if rem.Deleted {
			e.reconcileEntry(root, peerID, rem, remoteMap, cursor.ClockOffset, inUnionMerge, allowRelay, cfg)
		}
	}
	for _, rem := range remotes {
		if !rem.Deleted && rem.Kind != "dir" && !reused[rem.RelPath] {
			e.reconcileEntry(root, peerID, rem, remoteMap, cursor.ClockOffset, inUnionMerge, allowRelay, cfg)
		}
	}
	if localInit || peerInit {
		e.mu.Lock()
		e.initialMerge = false
		e.initialMergeDone[peerID] = true
		delete(e.peerInitialMerge, peerID)
		e.mu.Unlock()
	}
	e.mu.Lock()
	e.lastSyncUnix = time.Now().Unix()
	e.mu.Unlock()
	e.notifyStatusChanged()
}

// tryReconcileReuseOnly 在删除旧目录/旧文件之前，尝试把纯粹新增或更新的远端文件直接通过本地同哈希 0 字节复用落盘。
func (e *Engine) tryReconcileReuseOnly(root, peerID string, rem *RemoteEntry, unionMerge bool) bool {
	osName := e.effectiveOS()
	if osName == "windows" {
		if ok, _ := ValidateWindowsPath(rem.RelPath); !ok {
			return false
		}
	}
	local, err := e.store.GetLocal(rem.RelPath)
	if errors.Is(err, ErrNotFound) {
		if osName == "darwin" || osName == "windows" {
			if sameFold, fErr := e.store.FindLocalByFold(FoldPath(rem.RelPath)); fErr == nil && len(sameFold) > 0 && sameFold[0].RelPath != rem.RelPath {
				return false
			}
		}
		return e.tryReuseLocalContent(root, rem, peerID)
	}
	if err != nil {
		return false
	}
	if CompareVersions(local.Version, rem.Version) == VersionLess {
		if unionMerge && !local.Deleted && !bytes.Equal(local.SHA256, rem.SHA256) {
			return false
		}
		if !local.Deleted && local.Kind == "file" {
			if abs, aErr := SafeJoin(root, local.RelPath); aErr == nil {
				if fi, sErr := os.Lstat(abs); sErr == nil && !fi.IsDir() &&
					!e.deb.MatchEcho(local.RelPath, fi.Size(), fi.ModTime().UnixNano()) &&
					!e.isPathPulling(local.RelPath) &&
					(fi.Size() != local.Size || (local.LocalMTimeNS > 0 && fi.ModTime().UnixNano() != local.LocalMTimeNS)) {
					// 磁盘上已有尚未入库的本地修改，留给第四阶段做冲突保护，不在此静默覆盖
					return false
				}
			}
		}
		return e.tryReuseLocalContent(root, rem, peerID)
	}
	return false
}

func (e *Engine) reconcileEntry(root, peerID string, rem *RemoteEntry, remoteMap map[string]*RemoteEntry, clockOffset int64, unionMerge, allowRelay bool, cfg config.Config) {
	osName := e.effectiveOS()
	// Windows 非法文件名单条跳过，不阻塞其余同步，并去重事件与标注 UI 状态
	if osName == "windows" {
		if ok, reason := ValidateWindowsPath(rem.RelPath); !ok {
			if rem.Deleted {
				e.mu.Lock()
				delete(e.skippedInvalid, rem.RelPath)
				e.mu.Unlock()
				return
			}
			e.mu.Lock()
			prev, seen := e.skippedInvalid[rem.RelPath]
			e.skippedInvalid[rem.RelPath] = reason
			e.mu.Unlock()
			if !seen || prev != reason {
				e.store.AppendEvent("skipped", rem.RelPath, e.peerDisplayName(peerID), "文件名不兼容 Windows ("+reason+")，请重命名")
			}
			return
		}
		e.mu.Lock()
		delete(e.skippedInvalid, rem.RelPath)
		e.mu.Unlock()
	}

	local, err := e.store.GetLocal(rem.RelPath)
	if errors.Is(err, ErrNotFound) && !rem.Deleted && rem.Kind == "file" {
		// 库里没有、磁盘上却已有同名文件：首次合并时本机的扫描还没扫到它，或用户刚放进来。
		// 以前当成本地没有，直接拉对端版本覆盖，本机这份就丢了。先入库，再按两边并发修改处理
		if fresh := e.indexIfUnindexed(root, rem.RelPath, cfg); fresh != nil {
			local, err = fresh, nil
		}
	}
	if errors.Is(err, ErrNotFound) {
		if rem.Deleted {
			// 本地本来就没有，记录墓碑以便后续版本因果连续（Union Merge 期间不做删除操作）
			if !unionMerge {
				_ = e.store.UpsertLocal(&LocalEntry{
					RelPath:      rem.RelPath,
					ParentDir:    rem.ParentDir,
					FoldPath:     FoldPath(rem.RelPath),
					Kind:         rem.Kind,
					Version:      rem.Version.Clone(),
					LastDeviceID: rem.LastDeviceID,
					LastModUnix:  rem.LastModUnix,
					Deleted:      true,
					DeletedAt:    rem.DeletedAt,
					DeletedBy:    rem.DeletedBy,
				})
			}
			return
		}
		// 大小写冲突检查（macOS / Windows 不区分大小写）：把对端异大小写文件另存冲突副本，两份全保留且不覆写
		if osName == "darwin" || osName == "windows" {
			if sameFold, fErr := e.store.FindLocalByFold(FoldPath(rem.RelPath)); fErr == nil && len(sameFold) > 0 {
				if sameFold[0].RelPath != rem.RelPath {
					if !e.hasExistingCaseConflict(sameFold[0].RelPath, peerID) {
						confRel := ConflictRelPath(rem.RelPath, e.peerDisplayName(peerID), time.Now())
						e.recordConflict(sameFold[0].RelPath, confRel, "case", peerID)
						if rem.Kind == "file" {
							remCopy := *rem
							remCopy.RelPath = confRel
							remCopy.ParentDir = ParentDir(confRel)
							remCopy.Version = VersionVector{e.opts.DeviceID: 1}
							remCopy.LastDeviceID = e.opts.DeviceID
							e.enqueuePull(pullTask{peerID: peerID, entry: &remCopy, sourceRelPath: rem.RelPath, allowRelay: allowRelay})
						}
					}
					return
				}
			}
		}
		if rem.Kind == "dir" {
			e.applyRemoteDir(root, rem)
			return
		}
		e.enqueuePull(pullTask{peerID: peerID, entry: rem, allowRelay: allowRelay})
		return
	}
	if err != nil {
		return
	}

	ord := CompareVersions(local.Version, rem.Version)
	// 防覆盖未入库本地修改：在手动/定时同步模式或实时防抖窗口内，若远端发来更高版本准备覆盖/删除本地文件，
	// 先核对磁盘真实 Size + LocalMTimeNS；发现磁盘已被用户改动但尚未扫描入库时，立即先入库本地版本，
	// 自动升级为并发冲突（两份全保留），绝不静默覆盖用户刚写下的内容！
	if ord == VersionLess && !local.Deleted && local.Kind == "file" {
		if abs, aErr := SafeJoin(root, local.RelPath); aErr == nil {
			if fi, sErr := os.Lstat(abs); sErr == nil && !fi.IsDir() && fi.Mode()&os.ModeSymlink == 0 &&
				!e.deb.MatchEcho(local.RelPath, fi.Size(), fi.ModTime().UnixNano()) &&
				!e.isPathPulling(local.RelPath) &&
				(fi.Size() != local.Size || (local.LocalMTimeNS > 0 && fi.ModTime().UnixNano() != local.LocalMTimeNS)) {
				if changed := e.indexSingleEntry(root, local.RelPath, abs, fi, cfg); len(changed) > 0 {
					e.broadcastLocalDelta(changed, "")
				}
				// 无论由本协程还是并发的 scanAndBroadcast 刚入库，必须重新从 SQLite 读回最新 local 并重算因果序！
				if fresh, fErr := e.store.GetLocal(local.RelPath); fErr == nil {
					local = fresh
					ord = CompareVersions(local.Version, rem.Version)
				}
			}
		}
	}
	switch ord {
	case VersionEqual, VersionGreater:
		return
	case VersionLess:
		if rem.Deleted {
			if unionMerge {
				// 首次合并期间绝不因对端历史墓碑清空本地已有文件：复活本地文件
				local.Version = MergeVersions(local.Version, rem.Version).Bump(e.opts.DeviceID)
				_ = e.store.UpsertLocal(local)
				e.broadcastLocalDelta([]*LocalEntry{local}, "")
				return
			}
			e.applyRemoteDelete(root, peerID, local, rem, remoteMap, cfg)
			return
		}
		if rem.Kind == "dir" {
			e.applyRemoteDir(root, rem)
			return
		}
		e.enqueuePull(pullTask{peerID: peerID, entry: rem, allowRelay: allowRelay})
	case VersionConcurrent:
		e.resolveConcurrent(root, peerID, local, rem, clockOffset, allowRelay)
	}
}

// indexIfUnindexed 把磁盘上已有、库里还没有的普通文件 rel 入库并广播，返回入库后的记录；
// 没有这样的文件时返回 nil。
func (e *Engine) indexIfUnindexed(root, rel string, cfg config.Config) *LocalEntry {
	// 正在拉取或排队拉取这个路径：磁盘上的文件是本机自己刚落下、还没登记完的，不是用户的未入库文件
	if e.isPathPulling(rel) || e.isPathQueued(rel) {
		return nil
	}
	abs, err := SafeJoin(root, rel)
	if err != nil {
		return nil
	}
	fi, ok := regularFileExactCase(abs)
	if !ok {
		return nil
	}
	if changed := e.indexSingleEntry(root, rel, abs, fi, cfg); len(changed) > 0 {
		e.broadcastLocalDelta(changed, "")
	}
	// 并发的扫描也可能刚把它入库，一律从库里读回最新记录
	fresh, err := e.store.GetLocal(rel)
	if err != nil || fresh.Deleted {
		return nil
	}
	return fresh
}

// regularFileExactCase 报告 abs 处是否有一个名字大小写完全一致的普通文件。
// macOS、Windows 不区分大小写，只看 Lstat 会把 Spec.txt 当成 spec.txt；大小写不同的情况另有冲突处理。
func regularFileExactCase(abs string) (os.FileInfo, bool) {
	fi, err := os.Lstat(abs)
	if err != nil || !fi.Mode().IsRegular() {
		return nil, false
	}
	entries, err := os.ReadDir(filepath.Dir(abs))
	if err != nil {
		return nil, false
	}
	base := filepath.Base(abs)
	for _, en := range entries {
		if en.Name() == base {
			return fi, true
		}
	}
	return nil, false
}

func (e *Engine) applyRemoteDir(root string, rem *RemoteEntry) {
	abs, err := SafeJoin(root, rem.RelPath)
	if err != nil {
		return
	}
	if err := os.MkdirAll(abs, 0o755); err != nil {
		return
	}
	fi, _ := os.Lstat(abs)
	var mtimeNS int64
	if fi != nil {
		mtimeNS = fi.ModTime().UnixNano()
		e.deb.Suppress(rem.RelPath, 0, mtimeNS)
	}
	_ = e.store.UpsertLocal(&LocalEntry{
		RelPath:      rem.RelPath,
		ParentDir:    rem.ParentDir,
		FoldPath:     FoldPath(rem.RelPath),
		Kind:         "dir",
		MTimeUnix:    rem.MTimeUnix,
		LocalMTimeNS: mtimeNS,
		Version:      rem.Version.Clone(),
		LastDeviceID: rem.LastDeviceID,
		LastModUnix:  rem.LastModUnix,
		Deleted:      false,
		LocalStatus:  StatusNormal,
	})
}

func (e *Engine) applyRemoteDelete(root, peerID string, local *LocalEntry, rem *RemoteEntry, remoteMap map[string]*RemoteEntry, cfg config.Config) {
	// 并发「删目录 vs 目录内新建/修改子文件」保护：
	// 若准备删除一个目录，先检查其下是否存在不被本次远端删除覆盖的存活子项；
	// 只要存在任意存活子项，绝不把目录整棵移入回收站，而是复活该目录并广播给对端！
	var dominatedChildren []*LocalEntry
	if !local.Deleted && local.Kind == "dir" {
		if allLocal, err := e.store.ListAllLocal(); err == nil {
			prefix := local.RelPath + "/"
			for _, child := range allLocal {
				if child.Deleted || !strings.HasPrefix(child.RelPath, prefix) {
					continue
				}
				remChild, hasRem := remoteMap[child.RelPath]
				if !hasRem || !remChild.Deleted || CompareVersions(child.Version, remChild.Version) != VersionLess {
					// 存在存活子项（如离线期间在被删目录内新建的文件）：复活目录本身
					local.Version = MergeVersions(local.Version, rem.Version).Bump(e.opts.DeviceID)
					local.LastDeviceID = e.opts.DeviceID
					local.LastModUnix = time.Now().Unix()
					_ = e.store.UpsertLocal(local)
					e.broadcastLocalDelta([]*LocalEntry{local}, "")
					return
				}
				dominatedChildren = append(dominatedChildren, child)
			}
		}
	}

	if !local.Deleted {
		if abs, err := SafeJoin(root, rem.RelPath); err == nil {
			if _, statErr := os.Lstat(abs); statErr == nil {
				peerName := e.peerDisplayName(rem.DeletedBy)
				if peerName == "" {
					peerName = e.peerDisplayName(peerID)
				}
				// 远端删除一律进隔空贴专属回收站，绝不硬删！
				if _, mErr := e.trash.MoveToTrash(abs, rem.RelPath, local.SHA256, rem.DeletedBy, peerName,
					cfg.EffectiveSharedSpaceTrashRetentionDays(), cfg.EffectiveSharedSpaceTrashMaxBytes()); mErr != nil && !errors.Is(mErr, os.ErrNotExist) {
					e.log.Warn("移入回收站失败", "rel", rem.RelPath, "err", mErr)
					return
				}
				e.deb.ClearEchoPrefix(rem.RelPath)
				e.store.AppendEvent("delete_in", rem.RelPath, peerName, fmt.Sprintf("%s 删除了此项，已移入回收站", peerName))
			}
		}
	}
	local.Deleted = true
	local.DeletedAt = rem.DeletedAt
	local.DeletedBy = rem.DeletedBy
	local.Version = rem.Version.Clone()
	local.LastDeviceID = rem.LastDeviceID
	local.LastModUnix = rem.LastModUnix
	local.LocalStatus = StatusNormal
	_ = e.store.UpsertLocal(local)

	// 整目录移入回收站时，一并把被覆盖的子条目本地墓碑落库，防止紧随其后的 RestoreTrash 与子条目对账竞态
	broadcasted := []*LocalEntry{local}
	for _, ch := range dominatedChildren {
		if remCh, ok := remoteMap[ch.RelPath]; ok && remCh.Deleted {
			ch.Deleted = true
			ch.DeletedAt = remCh.DeletedAt
			ch.DeletedBy = remCh.DeletedBy
			ch.Version = remCh.Version.Clone()
			ch.LastDeviceID = remCh.LastDeviceID
			ch.LastModUnix = remCh.LastModUnix
			ch.LocalStatus = StatusNormal
			if e.store.UpsertLocal(ch) == nil {
				broadcasted = append(broadcasted, ch)
			}
		}
	}
	e.broadcastLocalDelta(broadcasted, peerID)
}

func (e *Engine) resolveConcurrent(root, peerID string, local *LocalEntry, rem *RemoteEntry, clockOffset int64, allowRelay bool) {
	// 1. 修改 vs 删除：修改永远胜过删除
	if local.Deleted && !rem.Deleted {
		merged := MergeVersions(local.Version, rem.Version)
		remCopy := *rem
		remCopy.Version = merged
		if rem.Kind == "dir" {
			e.applyRemoteDir(root, &remCopy)
		} else {
			e.enqueuePull(pullTask{peerID: peerID, entry: &remCopy, allowRelay: allowRelay})
		}
		return
	}
	if !local.Deleted && rem.Deleted {
		local.Version = MergeVersions(local.Version, rem.Version).Bump(e.opts.DeviceID)
		_ = e.store.UpsertLocal(local)
		e.broadcastLocalDelta([]*LocalEntry{local}, "")
		return
	}
	if local.Deleted && rem.Deleted {
		local.Version = MergeVersions(local.Version, rem.Version)
		_ = e.store.UpsertLocal(local)
		return
	}

	// 2. 文件 vs 目录：目录保留原名，文件另存冲突副本，同时合并目录版本向量避免重复触发冲突
	if local.Kind != rem.Kind {
		if local.Kind == "file" {
			if ok, stale := e.renameLocalToConflict(root, local, peerID, "file_dir"); !ok {
				if !stale {
					e.enqueueLockedRetry(local.RelPath, peerID)
				}
				return
			}
			remDir := *rem
			remDir.Version = MergeVersions(local.Version, rem.Version)
			e.applyRemoteDir(root, &remDir)
		} else {
			// 对端是文件、本地是目录：目录留原名，先拉取对端文件成冲突副本，落盘后抬升目录合并版本
			confRel := ConflictRelPath(rem.RelPath, e.peerDisplayName(peerID), time.Unix(rem.LastModUnix, 0))
			promote := *local
			promote.Version = MergeVersions(local.Version, rem.Version).Bump(e.opts.DeviceID)
			promote.LastDeviceID = e.opts.DeviceID
			promote.LastModUnix = time.Now().Unix()

			remCopy := *rem
			remCopy.RelPath = confRel
			remCopy.ParentDir = ParentDir(confRel)
			// 与败方 renameLocalToConflict 使用同一基础版本 {peerID: 1}，防止任一方立刻删除冲突副本时版本并发导致复活
			remCopy.Version = VersionVector{peerID: 1}
			remCopy.LastDeviceID = e.opts.DeviceID
			e.recordConflict(local.RelPath, confRel, "file_dir", peerID)
			e.enqueuePull(pullTask{
				peerID:           peerID,
				entry:            &remCopy,
				sourceRelPath:    rem.RelPath,
				promoteAfterLand: &promote,
				allowRelay:       allowRelay,
			})
		}
		return
	}

	// 3. 修改 vs 修改：内容 SHA-256 一致则静默合并版本向量
	if local.Kind == "dir" || bytes.Equal(local.SHA256, rem.SHA256) {
		local.Version = MergeVersions(local.Version, rem.Version)
		_ = e.store.UpsertLocal(local)
		return
	}

	// 内容不同：两份全保留；严格使用双方清单里完全一致的字段做反对称决胜（不混入有截断误差的本机 clockOffset，
	// 保证任意两台真实电脑无论时钟偏差多大，永远恰有一台胜出原名、另一台让出原名，绝不出现双胜或双败）：
	// 1) last_mod_unix 大的保留原名；2) 相等则按内容 sha256 字典序大的保留原名；3) 兜底 peerID > 本机 ID。
	remoteWinsOriginal := rem.LastModUnix > local.LastModUnix ||
		(rem.LastModUnix == local.LastModUnix && (bytes.Compare(rem.SHA256, local.SHA256) > 0 ||
			(bytes.Equal(rem.SHA256, local.SHA256) && peerID > e.opts.DeviceID)))

	if remoteWinsOriginal {
		// 本地让出原名给对端，本地内容先另存为冲突副本（若因 Windows 共享占用暂不可改名，先拷贝备份再覆盖，绝不静默丢数据）
		if ok, stale := e.renameLocalToConflict(root, local, peerID, "edit_edit"); !ok {
			if !stale {
				e.enqueueLockedRetry(local.RelPath, peerID)
			}
			return
		}
		merged := MergeVersions(local.Version, rem.Version)
		remCopy := *rem
		remCopy.Version = merged
		e.enqueuePull(pullTask{peerID: peerID, entry: &remCopy, allowRelay: allowRelay})
	} else {
		// 本地保留原名，先拉取对端内容为冲突副本，落盘成功后再抬升并广播原名版本（防止对端提前覆写源文件导致拉取失败）
		confRel := ConflictRelPath(rem.RelPath, e.peerDisplayName(peerID), time.Unix(rem.LastModUnix, 0))
		promote := *local
		promote.Version = MergeVersions(local.Version, rem.Version).Bump(e.opts.DeviceID)
		promote.LastDeviceID = e.opts.DeviceID
		promote.LastModUnix = time.Now().Unix()

		remCopy := *rem
		remCopy.RelPath = confRel
		remCopy.ParentDir = ParentDir(confRel)
		// 与败方 renameLocalToConflict 使用同一基础版本 {peerID: 1}，防止任一方立刻处置删除冲突副本时版本并发复活
		remCopy.Version = VersionVector{peerID: 1}
		remCopy.LastDeviceID = e.opts.DeviceID
		e.recordConflict(local.RelPath, confRel, "edit_edit", peerID)
		e.enqueuePull(pullTask{
			peerID:           peerID,
			entry:            &remCopy,
			sourceRelPath:    rem.RelPath,
			promoteAfterLand: &promote,
			allowRelay:       allowRelay,
		})
	}
}

// renameLocalToConflict 把本地版本另存为冲突副本。ok 为 false 时 stale 区分原因：
// stale 表示磁盘上的文件已不是 local 记录的那份内容（同一文件的另一轮对账刚落下了对端版本，
// 或用户刚改过还没入库），这一轮的判断已过时，放弃即可，下一轮按最新状态重新对账；
// 否则是文件暂时被占用，调用方稍后重试。
func (e *Engine) renameLocalToConflict(root string, local *LocalEntry, peerID, kind string) (ok, stale bool) {
	srcAbs, err := SafeJoin(root, local.RelPath)
	if err != nil {
		return false, false
	}
	ts := time.Now()
	if local.LastModUnix > 0 {
		ts = time.Unix(local.LastModUnix, 0)
	}
	confRel := ConflictRelPath(local.RelPath, e.opts.LoadConfig().DeviceName, ts)
	dstAbs, err := SafeJoin(root, confRel)
	if err != nil {
		return false, false
	}
	// 先原子拷贝生成冲突副本再落库广播，绝不在入库前移走源文件：
	// 1) 杜绝并发拉取窗口内对端读不到原文件报 not_found/sha256_mismatch；
	// 2) 杜绝 Windows NTFS 上源文件正被出站流读取时 MoveFileEx 报共享占用；
	// 3) 若为 file_dir（需在原路径建同名目录），在副本安全入库后再移除原文件；edit_edit 则由后续 landPulledFile 原子替换。
	// 两轮对账同一秒处理同一文件时副本同名：只复用内容相同的副本，内容不同就另取名字，绝不覆盖
	if local.Kind == "file" {
		confRel, dstAbs = uniqueConflictDest(root, confRel, local.SHA256)
	}
	if local.Kind == "file" {
		// 只把与 local 记录同一份内容的文件存成副本：以前直接复制磁盘上的现状，
		// 过时的那一轮会把刚落下的对端版本当成本地版本，覆盖掉正确的副本，本地的修改就丢了
		if err := copyFileVerified(srcAbs, dstAbs, local.SHA256, 0o644); err != nil {
			if errors.Is(err, errStaleContent) {
				return false, true
			}
			if err := movePath(srcAbs, dstAbs); err != nil {
				return false, false
			}
		}
	} else {
		if err := movePath(srcAbs, dstAbs); err != nil {
			return false, false
		}
	}
	fi, _ := os.Lstat(dstAbs)
	var mtimeNS int64
	if fi != nil {
		mtimeNS = fi.ModTime().UnixNano()
		e.deb.Suppress(confRel, fi.Size(), mtimeNS)
	}
	confEntry := &LocalEntry{
		RelPath:      confRel,
		ParentDir:    ParentDir(confRel),
		FoldPath:     FoldPath(confRel),
		Kind:         local.Kind,
		Size:         local.Size,
		MTimeUnix:    local.MTimeUnix,
		LocalMTimeNS: mtimeNS,
		ExecBit:      local.ExecBit,
		SHA256:       local.SHA256,
		Version:      VersionVector{e.opts.DeviceID: 1},
		LastDeviceID: e.opts.DeviceID,
		LastModUnix:  time.Now().Unix(),
		Deleted:      false,
		LocalStatus:  StatusNormal,
	}
	_ = e.store.UpsertLocal(confEntry)
	if kind == "file_dir" && local.Kind == "file" {
		clearReadOnlyIfNeeded(srcAbs)
		_ = retryFileOp(func() error { return os.Remove(srcAbs) })
	}
	e.recordConflict(local.RelPath, confRel, kind, peerID)
	e.broadcastLocalDelta([]*LocalEntry{confEntry}, "")
	return true, false
}

func (e *Engine) recordConflict(origRel, conflictRel, kind, peerID string) {
	peerName := e.peerDisplayName(peerID)
	_ = e.store.PutConflict(ConflictItem{
		ID:             newRandomID(),
		RelPath:        origRel,
		ConflictPath:   conflictRel,
		Kind:           kind,
		PeerDeviceID:   peerID,
		PeerDeviceName: peerName,
		CreatedAt:      time.Now().Unix(),
	})
	e.store.AppendEvent("conflict", origRel, peerName, fmt.Sprintf("检测到冲突，已保留副本 %s", path.Base(conflictRel)))
	e.notifyStatusChanged()
}

// ── RPC / UI 操作入口 ──

func (e *Engine) ValidateDir(rawPath string) *pb.ValidateSharedSpaceDirResponse {
	cfg := e.opts.LoadConfig()
	return ValidateDir(rawPath, cfg.EffectiveReceiveDir(), e.opts.DataDir)
}

func (e *Engine) UpdateConfig(req *pb.UpdateSharedSpaceConfigRequest) (*pb.SharedSpaceStatus, error) {
	cfg := e.opts.LoadConfig()
	if req.Enabled != nil {
		cfg.SharedSpaceEnabled = req.GetEnabled()
	}
	if req.Dir != nil {
		dir := strings.TrimSpace(req.GetDir())
		if dir != "" {
			v := e.ValidateDir(dir)
			if !v.GetOk() {
				return nil, fmt.Errorf("%s: %s", v.GetErrorCode(), v.GetErrorMessage())
			}
			cfg.SharedSpaceDir = v.GetResolvedPath()
		}
	}
	if req.SyncMode != nil {
		cfg.SharedSpaceSyncMode = req.GetSyncMode()
	}
	if req.SyncIntervalMinutes != nil {
		cfg.SharedSpaceSyncIntervalMinutes = int(req.GetSyncIntervalMinutes())
	}
	if req.GetSetExcludedPeers() {
		cfg.SharedSpaceExcludedPeers = slices.Clone(req.GetExcludedPeers())
	}
	if req.TrashRetentionDays != nil {
		cfg.SharedSpaceTrashRetentionDays = int(req.GetTrashRetentionDays())
	}
	if req.TrashMaxBytes != nil {
		cfg.SharedSpaceTrashMaxBytes = req.GetTrashMaxBytes()
	}
	if req.MaxFileBytes != nil {
		cfg.SharedSpaceMaxFileBytes = req.GetMaxFileBytes()
	}
	if req.MaxFiles != nil {
		cfg.SharedSpaceMaxFiles = int(req.GetMaxFiles())
	}
	cfg.Validate()
	if err := e.opts.SaveConfig(cfg); err != nil {
		return nil, err
	}
	e.ApplyConfig()
	return e.Status(), nil
}

func (e *Engine) TriggerSync() *pb.SharedSpaceStatus {
	go e.runExplicitSync()
	return e.Status()
}

func (e *Engine) runExplicitSync() {
	root := e.activeRoot()
	if root == "" {
		e.checkRootAndRetries()
		return
	}
	e.mu.Lock()
	clear(e.lockedRetries)
	e.explicitSyncUntil = time.Now().Add(10 * time.Second)
	e.mu.Unlock()
	e.scanAndBroadcast(false)
	e.greetAllPeers()
	e.reconcileAllPeers(false)
}

func (e *Engine) isExplicitSyncActive() bool {
	e.mu.Lock()
	defer e.mu.Unlock()
	return !e.explicitSyncUntil.IsZero() && time.Now().Before(e.explicitSyncUntil)
}

func (e *Engine) effectiveOS() string {
	e.mu.Lock()
	osName := e.targetOS
	e.mu.Unlock()
	if osName != "" {
		return osName
	}
	return runtime.GOOS
}

func (e *Engine) checkFileWriteLocked(abs string) bool {
	e.mu.Lock()
	fn := e.writeLockCheck
	e.mu.Unlock()
	if fn != nil {
		return fn(abs)
	}
	return isFileWriteLocked(abs)
}

func (e *Engine) hasExistingCaseConflict(origRel, peerID string) bool {
	conflicts, err := e.store.ListConflicts()
	if err != nil {
		return false
	}
	for _, c := range conflicts {
		if c.Kind == "case" && c.RelPath == origRel && c.PeerDeviceID == peerID {
			return true
		}
	}
	return false
}

func (e *Engine) ForceDownload(relPath string, allowRelay bool) error {
	rel, err := NormalizeRelPath(relPath)
	if err != nil {
		return err
	}
	e.mu.Lock()
	paused := e.relayPaused[rel]
	e.mu.Unlock()
	if paused != nil {
		e.enqueuePull(pullTask{peerID: paused.PeerID, entry: paused, allowRelay: allowRelay, force: true})
		return nil
	}
	remotes, err := e.store.ListAllRemote()
	if err != nil {
		return err
	}
	var best *RemoteEntry
	for _, r := range remotes {
		if r.RelPath != rel || r.Deleted {
			continue
		}
		if isDominatedByRemoteTombstone(r, remotes) {
			continue
		}
		if best == nil || CompareVersions(best.Version, r.Version) == VersionLess {
			best = r
		}
	}
	if best != nil {
		e.enqueuePull(pullTask{peerID: best.PeerID, entry: best, allowRelay: allowRelay, force: true})
		return nil
	}
	return ErrNotFound
}

// ImportPaths 将外部文件/文件夹**复制**进共享空间（绝不移走原件）。
func (e *Engine) ImportPaths(sources []string, targetDir, conflictPolicy string) (*pb.ImportToSharedSpaceResponse, error) {
	root := e.activeRoot()
	if root == "" {
		return nil, ErrRootUnavailable
	}
	targetRelDir := ""
	if strings.TrimSpace(targetDir) != "" {
		var err error
		targetRelDir, err = NormalizeRelPath(targetDir)
		if err != nil {
			return nil, err
		}
	}
	destBase := root
	if targetRelDir != "" {
		var err error
		destBase, err = SafeJoin(root, targetRelDir)
		if err != nil {
			return nil, err
		}
	}
	if conflictPolicy == "" {
		conflictPolicy = "ask"
	}

	resp := &pb.ImportToSharedSpaceResponse{}
	var validSources []string
	for _, src := range sources {
		absSrc, err := filepath.Abs(src)
		if err != nil {
			continue
		}
		// 严禁把共享目录本身、目录内已有项或其祖先目录导入（防止无限递归拷贝撑爆磁盘）
		if sameOrNested(absSrc, root) {
			resp.SkippedNames = append(resp.SkippedNames, filepath.Base(absSrc))
			continue
		}
		if _, err := os.Stat(absSrc); err != nil {
			continue
		}
		base := filepath.Base(absSrc)
		dst := filepath.Join(destBase, base)
		if _, err := os.Lstat(dst); err == nil && conflictPolicy == "ask" {
			resp.ConflictNames = append(resp.ConflictNames, base)
		}
		validSources = append(validSources, absSrc)
	}
	if len(resp.ConflictNames) > 0 && conflictPolicy == "ask" {
		return resp, nil
	}

	for _, absSrc := range validSources {
		base := filepath.Base(absSrc)
		dst := filepath.Join(destBase, base)
		if _, err := os.Lstat(dst); err == nil && conflictPolicy == "keep_both" {
			dst = uniqueImportDest(destBase, base)
		}
		if err := copyImportRecursive(absSrc, dst); err != nil {
			return resp, err
		}
		resp.ImportedCount++
	}
	if resp.ImportedCount > 0 {
		go e.scanAndBroadcast(false)
	}
	return resp, nil
}

func uniqueImportDest(dir, base string) string {
	ext := filepath.Ext(base)
	stem := strings.TrimSuffix(base, ext)
	for i := 1; i < 1000; i++ {
		cand := filepath.Join(dir, fmt.Sprintf("%s (%d)%s", stem, i, ext))
		if _, err := os.Lstat(cand); os.IsNotExist(err) {
			return cand
		}
	}
	return filepath.Join(dir, fmt.Sprintf("%s-%s%s", stem, newRandomID()[:4], ext))
}

func (e *Engine) CreateFolder(parentDir, name string) error {
	root := e.activeRoot()
	if root == "" {
		return ErrRootUnavailable
	}
	name = strings.TrimSpace(name)
	if name == "" || strings.ContainsAny(name, `/\`) {
		return ErrInvalidPath
	}
	rel := name
	if parentDir != "" {
		p, err := NormalizeRelPath(parentDir)
		if err != nil {
			return err
		}
		rel = p + "/" + name
	}
	rel, err := NormalizeRelPath(rel)
	if err != nil {
		return err
	}
	abs, err := SafeJoin(root, rel)
	if err != nil {
		return err
	}
	if err := os.MkdirAll(abs, 0o755); err != nil {
		return err
	}
	go e.scanAndBroadcast(false)
	return nil
}

// DeleteEntry 在 App 内删除共享空间条目：移入专属回收站，并向其他设备同步删除墓碑。
func (e *Engine) DeleteEntry(relPath string) error {
	root := e.activeRoot()
	if root == "" {
		return ErrRootUnavailable
	}
	rel, err := NormalizeRelPath(relPath)
	if err != nil {
		return err
	}
	abs, err := SafeJoin(root, rel)
	if err != nil {
		return err
	}
	e.deb.ClearAVGuard(rel)

	cfg := e.opts.LoadConfig()
	local, _ := e.store.GetLocal(rel)
	var sha []byte
	if local != nil {
		sha = local.SHA256
	}
	if _, statErr := os.Lstat(abs); statErr == nil {
		if _, err := e.trash.MoveToTrash(abs, rel, sha, e.opts.DeviceID, cfg.DeviceName,
			cfg.EffectiveSharedSpaceTrashRetentionDays(), cfg.EffectiveSharedSpaceTrashMaxBytes()); err != nil {
			return err
		}
	}
	e.handleLocalDeletion(rel)
	return nil
}

func (e *Engine) ListTrash() (*pb.ListSharedSpaceTrashResponse, error) {
	items, err := e.store.ListTrash()
	if err != nil {
		return nil, err
	}
	out := &pb.ListSharedSpaceTrashResponse{}
	for _, it := range items {
		out.TotalBytes += it.Size
		out.Items = append(out.Items, &pb.SharedSpaceTrashItem{
			Id:            it.ID,
			RelPath:       it.RelPath,
			Name:          it.Name,
			IsDir:         it.IsDir,
			Size:          it.Size,
			DeletedById:   it.DeletedByID,
			DeletedByName: it.DeletedByName,
			DeletedAtUnix: it.DeletedAt,
			ExpiresAtUnix: it.ExpiresAt,
			TrashPath:     it.TrashPath,
		})
	}
	return out, nil
}

func (e *Engine) RestoreTrash(id string) error {
	root := e.activeRoot()
	if root == "" {
		return ErrRootUnavailable
	}
	rel, _, err := e.trash.Restore(id, root)
	if err != nil {
		return err
	}
	e.deb.ClearEchoPrefix(rel)
	e.store.AppendEvent("restore", rel, "", "已从回收站还原并同步")
	// 同步立刻入库并广播还原出来的条目（含整目录子树），避免与异步对账竞态
	if abs, info, sErr := ResolveDiskPath(root, rel); sErr == nil {
		cfg := e.opts.LoadConfig()
		changed := e.indexSingleEntry(root, rel, abs, info, cfg)
		if info.IsDir() {
			changed = append(changed, e.indexNewDirSubtree(root, abs, cfg)...)
		}
		if len(changed) > 0 {
			e.broadcastLocalDelta(changed, "")
		}
	}
	go e.scanAndBroadcast(false)
	e.notifyStatusChanged()
	return nil
}

func (e *Engine) DeleteTrash(id string) error {
	err := e.trash.Delete(id)
	e.notifyStatusChanged()
	return err
}

func (e *Engine) EmptyTrash() error {
	err := e.trash.Empty()
	e.notifyStatusChanged()
	return err
}

func (e *Engine) ListEvents(limit int) (*pb.ListSharedSpaceEventsResponse, error) {
	items, err := e.store.ListEvents(limit)
	if err != nil {
		return nil, err
	}
	out := &pb.ListSharedSpaceEventsResponse{}
	for _, it := range items {
		out.Events = append(out.Events, &pb.SharedSpaceEventItem{
			Id:       it.ID,
			AtUnix:   it.AtUnix,
			Kind:     it.Kind,
			RelPath:  it.RelPath,
			PeerName: it.PeerName,
			Message:  it.Message,
		})
	}
	return out, nil
}

func (e *Engine) ResolveConflict(id, action string) error {
	c, err := e.store.GetConflict(id)
	if err != nil {
		return err
	}
	root := e.activeRoot()
	switch action {
	case "keep_original":
		if root != "" {
			_ = e.DeleteEntry(c.ConflictPath)
		}
	case "keep_conflict":
		if root != "" {
			origAbs, err1 := SafeJoin(root, c.RelPath)
			confAbs, err2 := SafeJoin(root, c.ConflictPath)
			if err1 == nil && err2 == nil {
				if confInfo, sErr := os.Lstat(confAbs); sErr == nil && !confInfo.IsDir() {
					// 先把冲突副本安全拷贝到暂存文件，确保后续替换失败时可无损回滚原文件
					stage := filepath.Join(e.opts.DataDir, "shared-staging", newRandomID()+".pasteferry-part")
					_ = os.MkdirAll(filepath.Dir(stage), 0o700)
					if err := copyFileAtomic(confAbs, stage, confInfo.Mode().Perm()); err != nil {
						return err
					}
					defer os.Remove(stage)

					cfg := e.opts.LoadConfig()
					var trashedID string
					if _, oErr := os.Lstat(origAbs); oErr == nil {
						var origSHA []byte
						if le, lErr := e.store.GetLocal(c.RelPath); lErr == nil {
							origSHA = le.SHA256
						}
						if tr, mErr := e.trash.MoveToTrash(origAbs, c.RelPath, origSHA, e.opts.DeviceID, cfg.DeviceName,
							cfg.EffectiveSharedSpaceTrashRetentionDays(), cfg.EffectiveSharedSpaceTrashMaxBytes()); mErr == nil {
							trashedID = tr.ID
						} else {
							return mErr
						}
					}
					if err := movePath(stage, origAbs); err != nil {
						// 替换失败（如原路径被锁）时自动从回收站回滚，绝不丢原文件且保留冲突横幅
						if trashedID != "" {
							_, _, _ = e.trash.Restore(trashedID, root)
						}
						return err
					}
					_ = os.Remove(confAbs)
					e.deb.ClearAVGuard(c.ConflictPath)
					e.handleLocalDeletion(c.ConflictPath)
					if fi, fErr := os.Lstat(origAbs); fErr == nil {
						// 绕过 scanAndBroadcast 的 mtime/size 快跳过，直接按内容哈希入库并广播覆盖后的原件
						if changed := e.indexSingleEntry(root, c.RelPath, origAbs, fi, cfg); len(changed) > 0 {
							e.broadcastLocalDelta(changed, "")
						}
					}
				}
			}
		}
	case "keep_both":
		// 仅清除冲突横幅提示
	}
	_ = e.store.DeleteConflict(id)
	e.notifyStatusChanged()
	return nil
}

func (e *Engine) ConfirmCircuitBreaker(confirmDelete bool) *pb.SharedSpaceStatus {
	e.mu.Lock()
	cb := e.circuitBreaker
	if !cb.Triggered {
		e.mu.Unlock()
		return e.Status()
	}
	if !confirmDelete {
		// 用户选择「取消并恢复」：解除熔断；对仍缺失于磁盘的条目清除陈旧本地索引，使对端完好文件立即重新拉回本地
		paths := slices.Clone(cb.PendingPaths)
		root := e.rootDir
		e.circuitBreaker = circuitBreakerState{}
		e.mu.Unlock()

		var cleared int
		for _, rel := range paths {
			if root != "" {
				if abs, err := SafeJoin(root, rel); err == nil {
					if _, sErr := os.Lstat(abs); sErr == nil {
						continue // 文件已回到磁盘，保留原索引
					}
				}
			}
			if e.store.DeleteLocal(rel) == nil {
				cleared++
			}
		}
		e.store.AppendEvent("system", "", "", fmt.Sprintf("已取消批量删除保护（待恢复 %d 项），正在从其他设备核对并恢复同步", cleared))
		e.notifyStatusChanged()
		go func() {
			e.scanAndBroadcast(false)
			e.reconcileAllPeers(false)
			// 必须携带 RequestFullResync=true，让对端把原本由本机创建（LastDeviceID==本机）的文件也一并推回恢复！
			if e.opts.PairedPeers != nil {
				for _, p := range e.opts.PairedPeers() {
					if p.Connected && p.Enabled && !e.isPeerExcluded(p.ID) {
						e.sendHello(p.ID, true)
					}
				}
			}
		}()
		return e.Status()
	}
	paths := slices.Clone(cb.PendingPaths)
	e.circuitBreaker = circuitBreakerState{}
	e.mu.Unlock()

	now := time.Now().Unix()
	var changed []*LocalEntry
	for _, rel := range paths {
		if it, err := e.store.GetLocal(rel); err == nil && !it.Deleted {
			it.Deleted = true
			it.DeletedAt = now
			it.DeletedBy = e.opts.DeviceID
			it.Version = it.Version.Bump(e.opts.DeviceID)
			it.LastDeviceID = e.opts.DeviceID
			it.LastModUnix = now
			if e.store.UpsertLocal(it) == nil {
				changed = append(changed, it)
			}
		}
	}
	if len(changed) > 0 {
		e.broadcastLocalDelta(changed, "")
	}
	e.store.AppendEvent("system", "", "", fmt.Sprintf("用户已确认批量删除（%d 项），同步已恢复", len(changed)))
	e.notifyStatusChanged()
	return e.Status()
}

// PreviewFile 复用现有 docpreview 预览共享空间里的任意文件，严格限制在共享根目录内且拒绝符号链接。
func (e *Engine) PreviewFile(relPath string, offset int64, limit int) (*pb.PreviewFileResponse, error) {
	root := e.activeRoot()
	if root == "" {
		cfg := e.opts.LoadConfig()
		root = cfg.EffectiveSharedSpaceDir()
	}
	if root == "" {
		return nil, docpreview.ErrNotFound
	}
	rel, err := NormalizeRelPath(relPath)
	if err != nil {
		return nil, docpreview.ErrForbiddenPath
	}
	abs, err := SafeJoin(root, rel)
	if err != nil {
		return nil, docpreview.ErrForbiddenPath
	}
	fi, err := os.Lstat(abs)
	if err != nil {
		if os.IsNotExist(err) {
			return nil, docpreview.ErrNotFound
		}
		return nil, err
	}
	if fi.Mode()&os.ModeSymlink != 0 {
		return nil, docpreview.ErrForbiddenPath
	}
	return docpreview.PreviewResolved([]string{root}, filepath.Base(filepath.Clean(root))+"/"+rel, offset, limit)
}

func (e *Engine) ListEntries(parentDir, query string) (*pb.ListSharedSpaceEntriesResponse, error) {
	parentNorm := ""
	if strings.TrimSpace(parentDir) != "" {
		var err error
		parentNorm, err = NormalizeRelPath(parentDir)
		if err != nil {
			return nil, err
		}
	}
	var list []*LocalEntry
	var err error
	if strings.TrimSpace(query) != "" {
		list, err = e.store.SearchLocal(query)
	} else {
		list, err = e.store.ListLocalByParent(parentNorm)
	}
	if err != nil {
		return nil, err
	}

	root := e.activeRoot()
	if root == "" {
		root = e.opts.LoadConfig().EffectiveSharedSpaceDir()
	}
	conflicts, _ := e.store.ListConflicts()
	conflictSet := make(map[string]bool, len(conflicts)*2)
	for _, c := range conflicts {
		conflictSet[c.RelPath] = true
		conflictSet[c.ConflictPath] = true
	}

	e.mu.Lock()
	activeByPath := make(map[string]*activePull, len(e.activePulls))
	for _, ap := range e.activePulls {
		activeByPath[ap.relPath] = ap
	}
	relayMap := make(map[string]*RemoteEntry, len(e.relayPaused))
	for k, v := range e.relayPaused {
		relayMap[k] = v
	}
	invalidMap := make(map[string]string, len(e.skippedInvalid))
	for k, v := range e.skippedInvalid {
		invalidMap[k] = v
	}
	e.mu.Unlock()

	seen := make(map[string]bool, len(list))
	items := make([]*pb.SharedSpaceEntryItem, 0, len(list))
	for _, it := range list {
		seen[it.RelPath] = true
		abs, _ := SafeJoin(root, it.RelPath)
		syncStatus := "synced"
		var progress float64
		detail := it.StatusDetail
		switch it.LocalStatus {
		case StatusHotWriting, StatusLockedRetry, StatusMissingAfterSync, StatusPermissionDenied,
			StatusSkippedInvalidName, StatusSkippedTooLarge, StatusSkippedCloudPlaceholder:
			syncStatus = it.LocalStatus
		}
		if ap, ok := activeByPath[it.RelPath]; ok {
			syncStatus = "downloading"
			if ap.size > 0 {
				progress = float64(ap.doneBytes) / float64(ap.size)
			}
		} else if _, ok := relayMap[it.RelPath]; ok {
			syncStatus = "paused_relay"
			detail = "经官方中转，等待直连或手动点击下载"
		} else if conflictSet[it.RelPath] {
			syncStatus = "conflict"
		}
		isDir := it.Kind == "dir"
		var childCount int32
		if isDir {
			childCount = int32(e.store.CountChildren(it.RelPath))
		}
		name := path.Base(it.RelPath)
		items = append(items, &pb.SharedSpaceEntryItem{
			RelPath:        it.RelPath,
			Name:           name,
			ParentDir:      it.ParentDir,
			LocalPath:      abs,
			IsDir:          isDir,
			Size:           it.Size,
			MtimeUnix:      it.MTimeUnix,
			ChildCount:     childCount,
			SyncStatus:     syncStatus,
			Progress:       progress,
			StatusDetail:   detail,
			LastDeviceId:   it.LastDeviceID,
			LastDeviceName: e.peerDisplayName(it.LastDeviceID),
			PreviewKind:    docpreview.Classify(abs, isDir, it.Size),
			MimeType:       docpreview.MimeType(name),
			HasConflict:    conflictSet[it.RelPath],
			LocalExists:    true,
		})
	}

	// 把只存在于对端、尚未落盘（例如中转挂起、手动模式待同步、正在首次下载）的条目也展示出来
	if strings.TrimSpace(query) == "" {
		if remotes, rErr := e.store.ListAllRemote(); rErr == nil {
			remotesByPath := make(map[string][]*RemoteEntry, len(remotes))
			for _, rem := range remotes {
				remotesByPath[rem.RelPath] = append(remotesByPath[rem.RelPath], rem)
			}
			for _, rem := range remotes {
				if rem.Deleted || rem.ParentDir != parentNorm || seen[rem.RelPath] {
					continue
				}
				// 多设备场景：若另一台对端已有更新版本的删除墓碑覆盖该记录，绝不能再显示成「待同步」幽灵项
				if isDominatedByRemoteTombstone(rem, remotesByPath[rem.RelPath]) {
					continue
				}
				// 本地若已有同版本或更新版本（特别是本机刚删除并打了更新版本墓碑），
				// 说明 remote_entries 里残留的只是旧版本快照，绝不能再显示成「待同步」幽灵项！
				if local, lErr := e.store.GetLocal(rem.RelPath); lErr == nil {
					cmp := CompareVersions(local.Version, rem.Version)
					if cmp == VersionEqual || cmp == VersionGreater {
						continue
					}
				}
				seen[rem.RelPath] = true
				syncStatus := "pending_sync"
				var progress float64
				detail := "等待同步到本地"
				if ap, ok := activeByPath[rem.RelPath]; ok {
					syncStatus = "downloading"
					if ap.size > 0 {
						progress = float64(ap.doneBytes) / float64(ap.size)
					}
					detail = ""
				} else if _, ok := relayMap[rem.RelPath]; ok {
					syncStatus = "paused_relay"
					detail = "经官方中转，等待直连或手动点击下载"
				} else if reason, ok := invalidMap[rem.RelPath]; ok {
					syncStatus = StatusSkippedInvalidName
					detail = "文件名不兼容 Windows (" + reason + ")，请重命名"
				}
				name := path.Base(rem.RelPath)
				items = append(items, &pb.SharedSpaceEntryItem{
					RelPath:        rem.RelPath,
					Name:           name,
					ParentDir:      rem.ParentDir,
					IsDir:          rem.Kind == "dir",
					Size:           rem.Size,
					MtimeUnix:      rem.MTimeUnix,
					SyncStatus:     syncStatus,
					Progress:       progress,
					StatusDetail:   detail,
					LastDeviceId:   rem.LastDeviceID,
					LastDeviceName: e.peerDisplayName(rem.LastDeviceID),
					PreviewKind:    docpreview.Classify(name, rem.Kind == "dir", rem.Size),
					MimeType:       docpreview.MimeType(name),
					LocalExists:    false,
				})
			}
		}
	}

	sort.SliceStable(items, func(i, j int) bool {
		if items[i].IsDir != items[j].IsDir {
			return items[i].IsDir
		}
		return strings.ToLower(items[i].Name) < strings.ToLower(items[j].Name)
	})

	return &pb.ListSharedSpaceEntriesResponse{
		ParentDir: parentNorm,
		Entries:   items,
	}, nil
}

func (e *Engine) Status() *pb.SharedSpaceStatus {
	cfg := e.opts.LoadConfig()
	files, dirs, totalBytes := e.store.Stats()
	trashCount, trashBytes := e.store.TrashStats()
	conflicts, _ := e.store.ListConflicts()

	e.mu.Lock()
	running := e.running
	root := e.rootDir
	if root == "" {
		root = cfg.EffectiveSharedSpaceDir()
	}
	rootUnavailable := e.rootUnavailable
	permPaused := e.permissionPaused
	errCode := e.errorCode
	errDetail := e.errorDetail
	scanning := e.scanning
	cb := e.circuitBreaker
	lastSync := e.lastSyncUnix
	nextSync := e.nextSyncUnix
	activeTransfers := int32(len(e.activePulls))
	var activeFile string
	var doneSum, totalSum int64
	for _, ap := range e.activePulls {
		if activeFile == "" {
			activeFile = path.Base(ap.relPath)
		}
		doneSum += ap.doneBytes
		totalSum += ap.size
	}
	relayCount := len(e.relayPaused)
	e.mu.Unlock()

	var progress float64
	if totalSum > 0 {
		progress = float64(doneSum) / float64(totalSum)
	}

	pendingRemote := e.countPendingRemote()
	state := "off"
	if cfg.SharedSpaceEnabled {
		switch {
		case cb.Triggered:
			state = "paused_circuit_breaker"
		case rootUnavailable:
			state = "paused_root"
		case permPaused || !running:
			state = "paused_permission"
		case activeTransfers > 0:
			state = "syncing"
		case scanning:
			state = "scanning"
		case relayCount > 0:
			state = "paused_relay"
		default:
			state = "idle"
		}
	}

	pbConflicts := make([]*pb.SharedSpaceConflict, 0, len(conflicts))
	for _, c := range conflicts {
		pbConflicts = append(pbConflicts, &pb.SharedSpaceConflict{
			Id:             c.ID,
			RelPath:        c.RelPath,
			ConflictPath:   c.ConflictPath,
			Kind:           c.Kind,
			PeerDeviceId:   c.PeerDeviceID,
			PeerDeviceName: c.PeerDeviceName,
			CreatedAtUnix:  c.CreatedAt,
		})
	}

	var pbPeers []*pb.SharedSpacePeerState
	if e.opts.PairedPeers != nil {
		for _, p := range e.opts.PairedPeers() {
			excl := e.isPeerExcluded(p.ID)
			pbPeers = append(pbPeers, &pb.SharedSpacePeerState{
				DeviceId:    p.ID,
				DeviceName:  p.Name,
				Platform:    p.Platform,
				Online:      p.Online,
				Connection:  p.Connection,
				Supported:   p.Supported,
				PeerEnabled: p.Enabled,
				Excluded:    excl,
				Active:      cfg.SharedSpaceEnabled && p.Connected && p.Enabled && !excl,
				AppVersion:  p.AppVersion,
			})
		}
	}

	return &pb.SharedSpaceStatus{
		Enabled:                cfg.SharedSpaceEnabled,
		Dir:                    root,
		DefaultDir:             config.DefaultSharedSpaceDir(),
		SyncMode:               cfg.EffectiveSharedSpaceSyncMode(),
		SyncIntervalMinutes:    int32(cfg.EffectiveSharedSpaceIntervalMinutes()),
		State:                  state,
		ErrorCode:              errCode,
		ErrorDetail:            errDetail,
		TotalFiles:             int32(files),
		TotalDirs:              int32(dirs),
		TotalBytes:             totalBytes,
		ActiveTransfers:        activeTransfers,
		TransferProgress:       progress,
		ActiveFile:             activeFile,
		PendingRemoteCount:     int32(pendingRemote),
		TrashCount:             int32(trashCount),
		TrashBytes:             trashBytes,
		ConflictCount:          int32(len(pbConflicts)),
		Conflicts:              pbConflicts,
		CircuitBreaker:         &pb.SharedSpaceCircuitBreaker{Triggered: cb.Triggered, Reason: cb.Reason, DeletedCount: cb.DeletedCount, DeletedBytes: cb.DeletedBytes, TotalBefore: cb.TotalBefore},
		Peers:                  pbPeers,
		LastSyncUnix:           lastSync,
		NextSyncUnix:           nextSync,
		WatcherPollingFallback: e.watcher.PollingFallback(),
		TrashRetentionDays:     int32(cfg.EffectiveSharedSpaceTrashRetentionDays()),
		TrashMaxBytes:          cfg.EffectiveSharedSpaceTrashMaxBytes(),
		MaxFileBytes:           cfg.EffectiveSharedSpaceMaxFileBytes(),
		MaxFiles:               int32(cfg.EffectiveSharedSpaceMaxFiles()),
		ExcludedPeers:          slices.Clone(cfg.SharedSpaceExcludedPeers),
		Revision:               e.revision.Load(),
	}
}

func (e *Engine) countPendingRemote() int {
	e.mu.Lock()
	invalidMap := make(map[string]string, len(e.skippedInvalid))
	for k, v := range e.skippedInvalid {
		invalidMap[k] = v
	}
	e.mu.Unlock()
	return e.store.CountPendingRemote(invalidMap)
}

// DiagSnapshot 生成脱敏诊断摘要（不含任何文件名与文件内容），供 ExportDiagnostics 附加。
func (e *Engine) DiagSnapshot() string {
	st := e.Status()
	counts := e.store.StatusCounts()
	var b strings.Builder
	fmt.Fprintf(&b, "enabled=%v mode=%s interval=%dm state=%s error=%s files=%d dirs=%d bytes=%d pending=%d trash=%d conflicts=%d polling_fallback=%v max_seq=%d",
		st.Enabled, st.SyncMode, st.SyncIntervalMinutes, st.State, st.ErrorCode,
		st.TotalFiles, st.TotalDirs, st.TotalBytes, st.PendingRemoteCount,
		st.TrashCount, st.ConflictCount, st.WatcherPollingFallback, e.store.MaxLocalSeq())
	if len(counts) > 0 {
		keys := make([]string, 0, len(counts))
		for k := range counts {
			keys = append(keys, k)
		}
		sort.Strings(keys)
		b.WriteString(" statuses={")
		for i, k := range keys {
			if i > 0 {
				b.WriteByte(',')
			}
			fmt.Fprintf(&b, "%s:%d", k, counts[k])
		}
		b.WriteByte('}')
	}
	return b.String()
}

func (e *Engine) cleanupOrphanTempFiles() {
	now := time.Now()
	// 1. 清理 24 小时前遗留的断点续传暂存文件（保留活跃中及 24h 内可供断点续传的 .pasteferry-part）
	stagingDir := filepath.Join(e.opts.DataDir, "shared-staging")
	if entries, err := os.ReadDir(stagingDir); err == nil {
		e.mu.Lock()
		activeStagings := make(map[string]bool, len(e.activePulls))
		for _, ap := range e.activePulls {
			activeStagings[ap.staging] = true
		}
		e.mu.Unlock()
		for _, de := range entries {
			if de.IsDir() || !strings.HasSuffix(de.Name(), ".pasteferry-part") {
				continue
			}
			full := filepath.Join(stagingDir, de.Name())
			if activeStagings[full] {
				continue
			}
			if fi, err := de.Info(); err == nil && now.Sub(fi.ModTime()) > 24*time.Hour {
				_ = os.Remove(full)
			}
		}
	}
	// 2. 清理共享目录内超过 1 小时的原子替换临时残片（.pasteferry-tmp-*）
	root := e.activeRoot()
	if root == "" {
		return
	}
	_ = filepath.WalkDir(root, func(cur string, d fs.DirEntry, walkErr error) error {
		if walkErr != nil || cur == root || d.IsDir() {
			return nil
		}
		if strings.HasPrefix(strings.ToLower(d.Name()), TempFilePrefix) {
			if fi, err := d.Info(); err == nil && now.Sub(fi.ModTime()) > time.Hour {
				_ = os.Remove(cur)
			}
		}
		return nil
	})
}

func (e *Engine) isPeerExcluded(peerID string) bool {
	return slices.Contains(e.opts.LoadConfig().SharedSpaceExcludedPeers, peerID)
}

func (e *Engine) isPeerAllowed(peerID string) bool {
	cfg := e.opts.LoadConfig()
	if !cfg.SharedSpaceEnabled || e.isPeerExcluded(peerID) {
		return false
	}
	if e.opts.Peer != nil {
		p := e.opts.Peer(peerID)
		if p.ID == "" || !p.Supported || !p.Enabled {
			return false
		}
	}
	return true
}

func (e *Engine) peerDisplayName(deviceID string) string {
	if deviceID == "" {
		return ""
	}
	if deviceID == e.opts.DeviceID {
		return e.opts.LoadConfig().DeviceName
	}
	if e.opts.Peer != nil {
		if p := e.opts.Peer(deviceID); p.Name != "" {
			return p.Name
		}
	}
	return deviceID
}

func localToWireEntry(it *LocalEntry) *pb.SharedSpaceEntry {
	var mode uint32
	if it.ExecBit {
		mode = 0o755
	}
	return &pb.SharedSpaceEntry{
		RelPath:       it.RelPath,
		IsDir:         it.Kind == "dir",
		Size:          it.Size,
		MtimeUnix:     it.MTimeUnix,
		Mode:          mode,
		Sha256:        it.SHA256,
		Version:       map[string]uint64(it.Version),
		LastDeviceId:  it.LastDeviceID,
		LastModUnix:   it.LastModUnix,
		Deleted:       it.Deleted,
		DeletedAtUnix: it.DeletedAt,
		DeletedBy:     it.DeletedBy,
		Seq:           it.LocalSeq,
	}
}

func isDominatedByRemoteTombstone(rem *RemoteEntry, candidates []*RemoteEntry) bool {
	if rem == nil || rem.Deleted {
		return false
	}
	for _, other := range candidates {
		if other == nil || !other.Deleted || other.RelPath != rem.RelPath {
			continue
		}
		if CompareVersions(other.Version, rem.Version) == VersionGreater {
			return true
		}
	}
	return false
}

func samePath(a, b string) bool {
	a = filepath.Clean(a)
	b = filepath.Clean(b)
	if runtime.GOOS == "windows" || runtime.GOOS == "darwin" {
		return strings.EqualFold(a, b)
	}
	return a == b
}
