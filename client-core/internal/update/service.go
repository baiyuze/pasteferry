package update

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"
)

// 自动检查的节奏：启动一分钟后查一次，之后每 24 小时一次。
const (
	firstCheckDelay = time.Minute
	checkInterval   = 24 * time.Hour
	// resultFresh 内界面显示「已更新到 X」，之后不再提
	resultFresh = 15 * time.Minute
)

// Service 是后台服务里的更新功能：定时检查、下载、交给更新助手安装。
type Service struct {
	Current     Version
	Root        string // 数据目录；下载放在 Root/updates/<版本>/ 里
	Target      Target
	Checker     *Checker
	BetaChecker *Checker
	HTTP        *http.Client
	// AutoCheck 为 false 时不自动检查（设置里关掉了）；Skipped 是用户选择跳过的版本；
	// Channel 返回 "beta" 或 "stable"
	AutoCheck func() bool
	Skipped   func() string
	Channel   func() string
	// Changed 在检查结果变化时调用，让界面刷新状态
	Changed func()
	Log     *slog.Logger

	mu          sync.Mutex
	found       *Found // 最近一次按当前通道选出的有效清单（兼容旧调用）
	stableFound *Found
	betaFound   *Found
	checkedAt   time.Time
	lastAuto    time.Time
	files       map[string]string // 版本 → 已下载并校验过的安装包
	result      *Result
	resultMod   time.Time
}

// CheckResult 是按指定通道检查更新的结果。
type CheckResult struct {
	Channel          string
	Found            *Found
	AlternateVersion string
}

// NewService 读出上一次安装的结果（如果有）。
func NewService(current, root string, log *slog.Logger) (*Service, error) {
	v, err := ParseVersion(current)
	if err != nil {
		return nil, err
	}
	client := NewHTTPClient()
	target := DetectTarget()
	stamp := &Stamp{Path: filepath.Join(root, "update-state.json"), Identity: filepath.Join(root, "identity.json"), Version: v.String(), Target: target}
	sources := LoadSources(root)
	betaSources := BetaSourcesFor(sources)
	var betaChecker *Checker
	if len(betaSources) > 0 {
		betaChecker = &Checker{HTTP: client, Sources: betaSources, Keys: PublicKeys()}
	}
	s := &Service{
		Current:     v,
		Root:        root,
		Target:      target,
		HTTP:        client,
		Log:         log,
		Checker:     &Checker{HTTP: client, Sources: sources, Keys: PublicKeys()},
		BetaChecker: betaChecker,
		files:       map[string]string{},
	}
	s.Checker.Stamp = stamp
	s.result = ReadResult(root)
	return s, nil
}

// Run 按节奏自动检查，直到 ctx 结束。
func (s *Service) Run(ctx context.Context) {
	timer := time.NewTimer(firstCheckDelay)
	defer timer.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-timer.C:
		}
		s.cleanup()
		if s.AutoCheck == nil || s.AutoCheck() {
			s.mu.Lock()
			due := time.Since(s.lastAuto) >= checkInterval
			s.mu.Unlock()
			if due {
				if _, err := s.Check(ctx); err != nil {
					s.Log.Info("自动检查更新失败", "err", err)
				}
				s.mu.Lock()
				s.lastAuto = time.Now()
				s.mu.Unlock()
			}
		}
		timer.Reset(time.Hour)
	}
}

func (s *Service) activeChannel() string {
	if s.Channel != nil {
		return NormalizeChannel(s.Channel())
	}
	return ChannelStable
}

// Check 立即检查一次（并行检查正式版与测试版清单；测试版清单不存在时静默忽略）。
func (s *Service) Check(ctx context.Context) (*Found, error) {
	res, err := s.CheckChannel(ctx, "")
	if err != nil {
		return nil, err
	}
	return res.Found, nil
}

// CheckChannel 按指定通道（空则跟随配置）检查更新，同时尽力刷新另一通道的清单以便弹窗切换与退回。
func (s *Service) CheckChannel(ctx context.Context, channel string) (*CheckResult, error) {
	ch := s.activeChannel()
	if strings.TrimSpace(channel) != "" {
		ch = NormalizeChannel(channel)
	}

	var (
		stableFound *Found
		stableErr   error
		betaFound   *Found
		betaErr     error
		wg          sync.WaitGroup
	)
	wg.Add(1)
	go func() {
		defer wg.Done()
		stableFound, stableErr = s.Checker.Check(ctx)
	}()
	if s.BetaChecker != nil && len(s.BetaChecker.Sources) > 0 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			betaFound, betaErr = s.BetaChecker.Check(ctx)
		}()
	}
	wg.Wait()

	if stableErr != nil && (ch != ChannelBeta || betaFound == nil) {
		return nil, stableErr
	}

	s.mu.Lock()
	prevNotice := s.noticeLocked()
	if stableFound != nil {
		s.stableFound = stableFound
	}
	if betaFound != nil {
		s.betaFound = betaFound
	} else if betaErr != nil && s.BetaChecker != nil {
		// 线上尚无 beta.json 时保持 nil，不保留过期缓存
		s.betaFound = nil
	}
	s.found = s.effectiveLocked(s.activeChannel())
	s.checkedAt = time.Now()
	newNotice := s.noticeLocked()
	curStable := s.stableFound
	curBeta := s.betaFound
	s.mu.Unlock()

	if newNotice != prevNotice && s.Changed != nil {
		s.Changed()
	}

	selected := pickFound(ch, curStable, curBeta)
	if selected == nil {
		if stableErr != nil {
			return nil, stableErr
		}
		if betaErr != nil {
			return nil, betaErr
		}
		return nil, errors.New("没有可用的更新清单")
	}

	alt := alternateVersion(ch, s.Current, curStable, curBeta, selected)
	return &CheckResult{
		Channel:          ch,
		Found:            selected,
		AlternateVersion: alt,
	}, nil
}

func pickFound(channel string, stable, beta *Found) *Found {
	if channel != ChannelBeta {
		return stable
	}
	if beta == nil {
		return stable
	}
	if stable == nil {
		return beta
	}
	sv, errS := ParseVersion(stable.Manifest.Latest)
	bv, errB := ParseVersion(beta.Manifest.Latest)
	if errS == nil && errB == nil && sv.Compare(bv) > 0 {
		return stable
	}
	return beta
}

func alternateVersion(channel string, current Version, stable, beta, selected *Found) string {
	switch channel {
	case ChannelStable:
		if beta == nil {
			return ""
		}
		bv, err := ParseVersion(beta.Manifest.Latest)
		if err != nil || bv.Compare(current) <= 0 {
			return ""
		}
		if stable != nil {
			if sv, err := ParseVersion(stable.Manifest.Latest); err == nil && bv.Compare(sv) <= 0 {
				return ""
			}
		}
		return bv.String()
	case ChannelBeta:
		if stable == nil {
			return ""
		}
		if selected != nil && stable.Manifest.Latest == selected.Manifest.Latest {
			return ""
		}
		return stable.Manifest.Latest
	default:
		return ""
	}
}

func (s *Service) effectiveLocked(channel string) *Found {
	return pickFound(channel, s.stableFound, s.betaFound)
}

// Latest 是最近一次检查拿到的清单与检查时间。
func (s *Service) Latest() (*Found, time.Time) {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.found, s.checkedAt
}

// Notice 是要在界面侧边栏提示的新版本：按当前配置通道取比当前新、没被跳过、且自动检查开着的版本。
func (s *Service) Notice() string {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.noticeLocked()
}

func (s *Service) noticeLocked() string {
	if s.AutoCheck != nil && !s.AutoCheck() {
		return ""
	}
	found := s.effectiveLocked(s.activeChannel())
	if found == nil {
		return ""
	}
	v, err := ParseVersion(found.Manifest.Latest)
	if err != nil || v.Compare(s.Current) <= 0 {
		return ""
	}
	if s.Skipped != nil && s.Skipped() == v.String() {
		return ""
	}
	return v.String()
}

func (s *Service) findManifest(version string) *Found {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.stableFound != nil && s.stableFound.Manifest.Latest == version {
		return s.stableFound
	}
	if s.betaFound != nil && s.betaFound.Manifest.Latest == version {
		return s.betaFound
	}
	if s.found != nil && s.found.Manifest.Latest == version {
		return s.found
	}
	return nil
}

// LastResult 是刚完成的那次安装的结果，过了 resultFresh 就不再提。
// 安装失败时后台服务可能根本没被重启（比如没有获得管理员授权），所以结果文件变了就重新读。
func (s *Service) LastResult() *Result {
	s.mu.Lock()
	defer s.mu.Unlock()
	if st, err := os.Stat(filepath.Join(s.Root, "updates", "result.json")); err == nil && !st.ModTime().Equal(s.resultMod) {
		s.result, s.resultMod = ReadResult(s.Root), st.ModTime()
		// 安装失败时后台服务没被重启，启动时的那条日志不会有：在这里记下来，诊断报告里才看得到
		if r := s.result; r != nil && s.Log != nil {
			s.Log.Info("更新助手的结果", "from", r.From, "to", r.To, "ok", r.OK, "err", r.Error)
		}
	}
	if s.result == nil || time.Since(time.Unix(s.result.At, 0)) > resultFresh {
		return nil
	}
	return s.result
}

// HelperLog 是最近一次更新助手的日志（<data>/updates/<版本>/updater.log），没有就返回空字符串。
func (s *Service) HelperLog() string {
	logs, _ := filepath.Glob(filepath.Join(s.Root, "updates", "*", "updater.log"))
	var newest string
	var at time.Time
	for _, l := range logs {
		if st, err := os.Stat(l); err == nil && st.ModTime().After(at) {
			newest, at = l, st.ModTime()
		}
	}
	return newest
}

// Asset 是这台电脑要下载的安装包。
func (s *Service) Asset(m *Manifest) (Asset, bool) {
	a, ok := m.Assets[s.Target.Asset]
	return a, ok && s.Target.Asset != ""
}

func (s *Service) workDir(version string) string {
	return filepath.Join(s.Root, "updates", version)
}

// Download 下载并校验 version 的安装包。支持下载最近一次检查到的正式版或测试版（含退回正式版）。
func (s *Service) Download(ctx context.Context, version string, progress func(done, total int64)) error {
	found := s.findManifest(version)
	if found == nil {
		return errors.New("先检查更新")
	}
	if s.Target.Blocker != "" {
		return fmt.Errorf("这种安装方式不能自动更新（%s）", s.Target.Blocker)
	}
	a, ok := s.Asset(found.Manifest)
	if !ok {
		return errors.New("没有这台电脑可用的安装包")
	}
	s.removeOtherDownloads(version)
	path, err := Download(ctx, s.HTTP, found.Manifest, found.Source, a, s.workDir(version), progress)
	if err != nil {
		return err
	}
	s.mu.Lock()
	s.files[version] = path
	s.mu.Unlock()
	return nil
}

// Install 准备好新版本并启动更新助手。返回 nil 后界面应当立即退出，助手等它退出后替换文件并重新打开。
func (s *Service) Install(version string, uiPID int) error {
	s.mu.Lock()
	path := s.files[version]
	s.mu.Unlock()
	if path == "" {
		return errors.New("安装包还没有下载好")
	}
	work := s.workDir(version)
	p, err := Prepare(s.Target, path, s.Current.String(), version, work, uiPID)
	if err != nil {
		return err
	}
	p.Daemons = []int{os.Getpid(), os.Getppid()}
	if err := Start(p, work); err != nil {
		return err
	}
	s.Log.Info("已启动更新助手", "from", p.From, "to", p.To, "kind", p.Kind)
	return nil
}

// removeOtherDownloads 只保留正在下载的版本，旧的安装包不占地方。
func (s *Service) removeOtherDownloads(keep string) {
	entries, _ := os.ReadDir(filepath.Join(s.Root, "updates"))
	for _, e := range entries {
		if e.IsDir() && e.Name() != keep {
			_ = os.RemoveAll(filepath.Join(s.Root, "updates", e.Name()))
		}
	}
}

// cleanup 删掉已经装上的版本的下载，以及上次替换时没删干净的旧程序。
func (s *Service) cleanup() {
	entries, _ := os.ReadDir(filepath.Join(s.Root, "updates"))
	for _, e := range entries {
		if v, err := ParseVersion(e.Name()); err == nil && e.IsDir() && v.Compare(s.Current) <= 0 {
			_ = os.RemoveAll(filepath.Join(s.Root, "updates", e.Name()))
		}
	}
	if s.Target.App == "" {
		return
	}
	leftovers, _ := filepath.Glob(filepath.Join(filepath.Dir(s.Target.App), ".PasteFerry-*"))
	for _, l := range leftovers {
		// 刚准备好、正等界面退出的新版本不能动
		if st, err := os.Stat(l); err != nil || time.Since(st.ModTime()) < 10*time.Minute {
			continue
		}
		name := filepath.Base(l)
		if strings.HasSuffix(name, ".old") || strings.HasSuffix(name, ".app.old") ||
			strings.HasPrefix(name, ".PasteFerry-update-") || strings.HasSuffix(name, ".app") {
			_ = os.RemoveAll(l)
		}
	}
}
