//go:build android || ios

package sharedspace

type WatchEvent struct {
	AbsPath  string
	IsRemove bool
	IsRename bool
}

type dirWatcher struct{}

func newDirWatcher(func(WatchEvent), func()) *dirWatcher { return &dirWatcher{} }
func (w *dirWatcher) Start(string) (bool, error)          { return false, nil }
func (w *dirWatcher) Stop()                               {}
func (w *dirWatcher) PollingFallback() bool               { return false }
