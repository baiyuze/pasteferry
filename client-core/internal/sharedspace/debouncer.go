package sharedspace

import (
	"os"
	"strings"
	"sync"
	"time"
)

const (
	defaultDebounceWindow   = 1000 * time.Millisecond
	defaultStabilityDelay   = 300 * time.Millisecond
	defaultHotWindow        = 10 * time.Second
	defaultHotEventCount    = 3
	defaultHotQuietDuration = 5 * time.Second
	defaultHotLargeDefer    = 5 << 20 // 5 MiB 以上持续写入时暂缓直至停写
	defaultEchoTTL          = 10 * time.Second
	defaultAVGuardDuration  = 30 * time.Second
)

type echoRecord struct {
	size     int64
	mtimeNS  int64
	expires  time.Time
}

type hotState struct {
	times       []time.Time
	hot         bool
	step        int // 0 -> 15s, 1 -> 30s, 2 -> 60s
	lastSyncAt  time.Time
	quietTimer  *time.Timer
	coolTimer   *time.Timer
}

// debouncer 管理单路径写入防抖、Office Safe-Save 归并、持续写入（.log）阶梯冷却、
// 回环抑制表与 30 秒杀软防反向误删保护期。
type debouncer struct {
	mu             sync.Mutex
	debounceWindow time.Duration
	stabilityDelay time.Duration
	hotQuiet       time.Duration
	avGuard        time.Duration

	pending  map[string]*time.Timer
	hot      map[string]*hotState
	echo     map[string]echoRecord
	avLanded map[string]time.Time
	closed   bool

	onReady    func(relPath string, fromHotSnapshot bool)
	onHotState func(relPath string, hot bool)
}

func newDebouncer(onReady func(relPath string, fromHotSnapshot bool), onHotState func(relPath string, hot bool)) *debouncer {
	return &debouncer{
		debounceWindow: defaultDebounceWindow,
		stabilityDelay: defaultStabilityDelay,
		hotQuiet:       defaultHotQuietDuration,
		avGuard:        defaultAVGuardDuration,
		pending:        make(map[string]*time.Timer),
		hot:            make(map[string]*hotState),
		echo:           make(map[string]echoRecord),
		avLanded:       make(map[string]time.Time),
		onReady:        onReady,
		onHotState:     onHotState,
	}
}

func (d *debouncer) Close() {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.closed = true
	for k, t := range d.pending {
		t.Stop()
		delete(d.pending, k)
	}
	for k, hs := range d.hot {
		if hs.quietTimer != nil {
			hs.quietTimer.Stop()
		}
		if hs.coolTimer != nil {
			hs.coolTimer.Stop()
		}
		delete(d.hot, k)
	}
}

// Suppress 注册远端刚刚落盘的文件指纹，防止 Watcher 把本地落盘回传给对端。
func (d *debouncer) Suppress(relPath string, size, mtimeNS int64) {
	d.mu.Lock()
	defer d.mu.Unlock()
	now := time.Now()
	d.echo[relPath] = echoRecord{size: size, mtimeNS: mtimeNS, expires: now.Add(defaultEchoTTL)}
	d.avLanded[relPath] = now.Add(d.avGuard)
}

// MatchEcho 检查磁盘最新状态是否命中回环抑制表。
func (d *debouncer) MatchEcho(relPath string, size, mtimeNS int64) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	rec, ok := d.echo[relPath]
	if !ok {
		return false
	}
	if time.Now().After(rec.expires) {
		delete(d.echo, relPath)
		return false
	}
	if rec.size == size && rec.mtimeNS == mtimeNS {
		return true
	}
	return false
}

// IsWithinAVGuard 报告某路径是否处于远端刚落盘后的 30 秒杀软防反向误删保护期内。
func (d *debouncer) IsWithinAVGuard(relPath string) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	exp, ok := d.avLanded[relPath]
	if !ok {
		return false
	}
	if time.Now().After(exp) {
		delete(d.avLanded, relPath)
		return false
	}
	return true
}

// ClearAVGuard 在用户在 App 界面内主动删除该条目时清除保护期，允许正常同步删除。
func (d *debouncer) ClearAVGuard(relPath string) {
	d.mu.Lock()
	defer d.mu.Unlock()
	delete(d.avLanded, relPath)
	delete(d.echo, relPath)
}

// ClearEchoPrefix 在删除或还原目录时清除该路径及其所有子路径的回环抑制指纹，
// 防止 10 秒内删除并还原的目录/文件被误当成回环事件而跳过同步。
func (d *debouncer) ClearEchoPrefix(relPath string) {
	d.mu.Lock()
	defer d.mu.Unlock()
	prefix := relPath + "/"
	for k := range d.echo {
		if k == relPath || strings.HasPrefix(k, prefix) {
			delete(d.echo, k)
		}
	}
	for k := range d.avLanded {
		if k == relPath || strings.HasPrefix(k, prefix) {
			delete(d.avLanded, k)
		}
	}
}

// Prune 清理已过期的回环抑制表与杀软保护期条目，防止长期运行内存累积。
func (d *debouncer) Prune() {
	d.mu.Lock()
	defer d.mu.Unlock()
	now := time.Now()
	for k, rec := range d.echo {
		if now.After(rec.expires) {
			delete(d.echo, k)
		}
	}
	for k, exp := range d.avLanded {
		if now.After(exp) {
			delete(d.avLanded, k)
		}
	}
}

// Push 提交一条路径变更事件。同路径 1 秒内的 Remove+Create 自动归并成一次最终状态检查。
func (d *debouncer) Push(relPath string) {
	d.mu.Lock()
	defer d.mu.Unlock()
	if d.closed {
		return
	}
	now := time.Now()
	hs := d.hot[relPath]
	if hs == nil {
		hs = &hotState{}
		d.hot[relPath] = hs
	}
	// 裁剪 10 秒窗口外的历史事件
	cutoff := now.Add(-defaultHotWindow)
	kept := hs.times[:0]
	for _, ts := range hs.times {
		if ts.After(cutoff) {
			kept = append(kept, ts)
		}
	}
	hs.times = append(kept, now)

	// 10 秒内触发 >= 3 次 → 进入持续写入限流态（如 .log）
	if !hs.hot && len(hs.times) >= defaultHotEventCount {
		hs.hot = true
		hs.step = 0
		if t, ok := d.pending[relPath]; ok {
			t.Stop()
			delete(d.pending, relPath)
		}
		if d.onHotState != nil {
			go d.onHotState(relPath, true)
		}
		d.scheduleCooldownLocked(relPath, hs)
	}

	if hs.hot {
		// 重置“停写 5 秒后补发终态”计时器
		if hs.quietTimer != nil {
			hs.quietTimer.Stop()
		}
		hs.quietTimer = time.AfterFunc(d.hotQuiet, func() {
			d.exitHot(relPath)
		})
		return
	}

	// 普通单次防抖（1.0s）
	if t, ok := d.pending[relPath]; ok {
		t.Stop()
	}
	d.pending[relPath] = time.AfterFunc(d.debounceWindow, func() {
		d.mu.Lock()
		delete(d.pending, relPath)
		closed := d.closed
		d.mu.Unlock()
		if !closed && d.onReady != nil {
			d.onReady(relPath, false)
		}
	})
}

func (d *debouncer) scheduleCooldownLocked(relPath string, hs *hotState) {
	if hs.coolTimer != nil {
		return
	}
	intervals := []time.Duration{15 * time.Second, 30 * time.Second, 60 * time.Second}
	idx := hs.step
	if idx >= len(intervals) {
		idx = len(intervals) - 1
	}
	delay := intervals[idx]
	hs.coolTimer = time.AfterFunc(delay, func() {
		d.mu.Lock()
		cur := d.hot[relPath]
		if d.closed || cur == nil || !cur.hot {
			d.mu.Unlock()
			return
		}
		cur.coolTimer = nil
		if cur.step < len(intervals)-1 {
			cur.step++
		}
		cur.lastSyncAt = time.Now()
		d.scheduleCooldownLocked(relPath, cur)
		d.mu.Unlock()
		if d.onReady != nil {
			d.onReady(relPath, true)
		}
	})
}

func (d *debouncer) exitHot(relPath string) {
	d.mu.Lock()
	hs := d.hot[relPath]
	if d.closed || hs == nil || !hs.hot {
		d.mu.Unlock()
		return
	}
	hs.hot = false
	hs.times = nil
	hs.step = 0
	if hs.coolTimer != nil {
		hs.coolTimer.Stop()
		hs.coolTimer = nil
	}
	hs.quietTimer = nil
	delete(d.hot, relPath)
	d.mu.Unlock()

	if d.onHotState != nil {
		d.onHotState(relPath, false)
	}
	if d.onReady != nil {
		d.onReady(relPath, false)
	}
}

// IsHot 报告某路径此刻是否处于持续写入限流态。
func (d *debouncer) IsHot(relPath string) bool {
	d.mu.Lock()
	defer d.mu.Unlock()
	hs := d.hot[relPath]
	return hs != nil && hs.hot
}

// waitFileStable 复检文件大小与 mtime 是否稳定且无独占写锁（防大文件拷贝半成品）。
func waitFileStable(absPath string, delay time.Duration, lockCheck func(string) bool) (os.FileInfo, bool) {
	if lockCheck == nil {
		lockCheck = isFileWriteLocked
	}
	fi1, err := os.Lstat(absPath)
	if err != nil {
		return nil, false
	}
	if fi1.IsDir() || fi1.Mode()&os.ModeSymlink != 0 {
		return fi1, true
	}
	if lockCheck(absPath) {
		return fi1, false
	}
	if delay > 0 {
		time.Sleep(delay)
	}
	fi2, err := os.Lstat(absPath)
	if err != nil {
		return nil, false
	}
	if fi2.Size() != fi1.Size() || fi2.ModTime().UnixNano() != fi1.ModTime().UnixNano() {
		return fi2, false
	}
	if lockCheck(absPath) {
		return fi2, false
	}
	return fi2, true
}
