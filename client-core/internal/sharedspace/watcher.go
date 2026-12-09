//go:build !android && !ios

package sharedspace

import (
	"errors"
	"path/filepath"
	"sync"
	"syscall"
	"time"

	"github.com/syncthing/notify"
)

// WatchEvent 是统一封装的跨平台目录变更事件。
type WatchEvent struct {
	AbsPath  string
	IsRemove bool
	IsRename bool
}

// dirWatcher 统一基于 github.com/syncthing/notify 实现 macOS(FSEvents)/Windows/Linux 递归监听。
// Linux 触及 inotify 上限（ENOSPC）时自动降级为 10 秒轮询。
type dirWatcher struct {
	mu              sync.Mutex
	root            string
	ch              chan notify.EventInfo
	stop            chan struct{}
	pollingFallback bool
	onEvent         func(WatchEvent)
	onPoll          func()
}

func newDirWatcher(onEvent func(WatchEvent), onPoll func()) *dirWatcher {
	return &dirWatcher{onEvent: onEvent, onPoll: onPoll}
}

func (w *dirWatcher) Start(root string) (pollingFallback bool, err error) {
	w.Stop()

	w.mu.Lock()
	defer w.mu.Unlock()
	w.root = root
	w.stop = make(chan struct{})
	ch := make(chan notify.EventInfo, 4096)
	pattern := filepath.Join(root, "...")
	if err := notify.Watch(pattern, ch, notify.All); err != nil {
		// Linux inotify 监控数上限（ENOSPC）时平滑降级为 10 秒轮询
		if errors.Is(err, syscall.ENOSPC) {
			w.pollingFallback = true
			stopCh := w.stop
			go w.pollLoop(stopCh)
			return true, nil
		}
		return false, err
	}
	w.ch = ch
	w.pollingFallback = false
	stopCh := w.stop
	go w.readLoop(ch, stopCh)
	return false, nil
}

func (w *dirWatcher) Stop() {
	w.mu.Lock()
	ch := w.ch
	stopCh := w.stop
	w.ch = nil
	w.stop = nil
	w.pollingFallback = false
	w.mu.Unlock()

	if ch != nil {
		notify.Stop(ch)
	}
	if stopCh != nil {
		close(stopCh)
	}
}

func (w *dirWatcher) PollingFallback() bool {
	w.mu.Lock()
	defer w.mu.Unlock()
	return w.pollingFallback
}

func (w *dirWatcher) readLoop(ch chan notify.EventInfo, stopCh chan struct{}) {
	for {
		select {
		case <-stopCh:
			return
		case ei, ok := <-ch:
			if !ok {
				return
			}
			ev := ei.Event()
			if w.onEvent != nil {
				w.onEvent(WatchEvent{
					AbsPath:  ei.Path(),
					IsRemove: ev == notify.Remove,
					IsRename: ev == notify.Rename,
				})
			}
		}
	}
}

func (w *dirWatcher) pollLoop(stopCh chan struct{}) {
	t := time.NewTicker(10 * time.Second)
	defer t.Stop()
	for {
		select {
		case <-stopCh:
			return
		case <-t.C:
			if w.onPoll != nil {
				w.onPoll()
			}
		}
	}
}
