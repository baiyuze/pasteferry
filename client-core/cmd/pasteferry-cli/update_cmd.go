package main

import (
	"bufio"
	"context"
	"crypto/ed25519"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"runtime"
	"strings"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	"github.com/baiyuze/pasteferry/client-core/internal/update"
)

type cliUpdateOptions struct {
	CurrentVersion string
	DataRoot       string
	InstallDir     string
	AssetKey       string
	ArchiveSubdir  string
	CheckOnly      bool
	AssumeYes      bool
	Channel        string // "stable" 或 "beta"
	AllowDowngrade bool
	Lang           string
	HTTP           *http.Client
	Sources        []update.Source
	BetaSources    []update.Source
	Keys           []ed25519.PublicKey
	Stdin          io.Reader
	Stdout         io.Writer
	RestartService func() (bool, error)
}

func updateCommand(ctx context.Context, dataDir string, args []string) error {
	checkOnly := false
	assumeYes := false
	explicitChannel := ""
	for _, a := range args {
		switch a {
		case "-check", "--check":
			checkOnly = true
		case "-y", "-yes", "--yes":
			assumeYes = true
		case "-beta", "--beta":
			explicitChannel = update.ChannelBeta
		case "-stable", "--stable":
			explicitChannel = update.ChannelStable
		default:
			return fmt.Errorf("未知选项 %q（用法: pasteferry-cli update [-check] [-y] [-beta|-stable]）", a)
		}
	}

	paths, err := resolvePaths(dataDir)
	if err != nil {
		return err
	}
	channel := explicitChannel
	if channel == "" {
		if cfg, err := config.Load(paths); err == nil {
			channel = update.NormalizeChannel(cfg.UpdateChannel)
		} else {
			channel = update.ChannelStable
		}
	}

	self, err := os.Executable()
	if err != nil {
		return err
	}
	if resolved, err := filepath.EvalSymlinks(self); err == nil {
		self = resolved
	}
	installDir := filepath.Dir(self)
	assetKey := ""
	archiveSubdir := ""
	if runtime.GOOS == "linux" && (runtime.GOARCH == "amd64" || runtime.GOARCH == "arm64") {
		assetKey = "linux-" + runtime.GOARCH + "-cli"
		archiveSubdir = "pasteferry-cli-linux-" + runtime.GOARCH
	}

	sources := update.LoadSources(paths.Root)
	return runCLIUpdate(ctx, cliUpdateOptions{
		CurrentVersion: version,
		DataRoot:       paths.Root,
		InstallDir:     installDir,
		AssetKey:       assetKey,
		ArchiveSubdir:  archiveSubdir,
		CheckOnly:      checkOnly,
		AssumeYes:      assumeYes,
		Channel:        channel,
		AllowDowngrade: explicitChannel == update.ChannelStable,
		Lang:           detectTerminalLanguage(),
		HTTP:           update.NewHTTPClient(),
		Sources:        sources,
		BetaSources:    update.BetaSourcesFor(sources),
		Keys:           update.PublicKeys(),
		Stdin:          os.Stdin,
		Stdout:         os.Stdout,
		RestartService: func() (bool, error) {
			return restartManagedServiceIfRunning(dataDir)
		},
	})
}

func runCLIUpdate(ctx context.Context, opts cliUpdateOptions) error {
	current, err := update.ParseVersion(opts.CurrentVersion)
	if err != nil {
		return fmt.Errorf("当前构建版本为 %q（开发构建），不支持在线升级", opts.CurrentVersion)
	}
	checker := &update.Checker{
		HTTP:    opts.HTTP,
		Sources: opts.Sources,
		Keys:    opts.Keys,
	}
	found, err := checker.Check(ctx)
	if update.NormalizeChannel(opts.Channel) == update.ChannelBeta {
		betaSources := opts.BetaSources
		if len(betaSources) == 0 {
			betaSources = update.BetaSourcesFor(opts.Sources)
		}
		if len(betaSources) > 0 {
			betaChecker := &update.Checker{HTTP: opts.HTTP, Sources: betaSources, Keys: opts.Keys}
			if bf, berr := betaChecker.Check(ctx); berr == nil {
				if found == nil {
					found, err = bf, nil
				} else {
					sv, _ := update.ParseVersion(found.Manifest.Latest)
					bv, _ := update.ParseVersion(bf.Manifest.Latest)
					if bv.Compare(sv) > 0 {
						found = bf
					}
				}
			}
		}
	}
	if err != nil {
		return fmt.Errorf("检查更新失败: %w", err)
	}
	manifest := found.Manifest
	latest, err := update.ParseVersion(manifest.Latest)
	if err != nil {
		return fmt.Errorf("更新清单中的版本号无效: %w", err)
	}
	cmp := latest.Compare(current)
	isDowngrade := cmp < 0 && opts.AllowDowngrade && current.IsPrerelease()
	if cmp <= 0 && !isDowngrade {
		fmt.Fprintf(opts.Stdout, "当前已是最新版本 %s（更新源：%s）\n", current.String(), found.Source)
		return nil
	}

	dateNote := ""
	if manifest.Date != "" {
		dateNote = "，发布于 " + manifest.Date
	}
	fmt.Fprintf(opts.Stdout, "发现新版本：%s → %s（来源：%s%s）\n", current.String(), latest.String(), found.Source, dateNote)
	for _, rel := range manifest.Newer(current) {
		notes := rel.Localized(opts.Lang)
		if len(notes.Changes) == 0 && len(notes.Fixes) == 0 {
			continue
		}
		fmt.Fprintf(opts.Stdout, "\n[%s]\n", rel.Version)
		for _, item := range notes.Changes {
			fmt.Fprintf(opts.Stdout, "  • %s\n", item)
		}
		for _, item := range notes.Fixes {
			fmt.Fprintf(opts.Stdout, "  • 修复：%s\n", item)
		}
	}

	if opts.CheckOnly {
		if opts.AssetKey != "" {
			if a, ok := manifest.Assets[opts.AssetKey]; ok {
				fmt.Fprintf(opts.Stdout, "\n可下载安装包：%s（%s），运行 pasteferry-cli update 即可升级。\n", a.Name, humanBytes(a.Size))
			}
		}
		return nil
	}

	if opts.AssetKey == "" {
		return errors.New("命令行直接覆盖升级仅用于 Linux (amd64/arm64) 无桌面客户端；当前平台请在应用内检查更新或使用对应系统安装包升级")
	}
	if opts.InstallDir == "/opt/PasteFerry" || fileExists(filepath.Join(opts.InstallDir, "pasteferry")) {
		return fmt.Errorf("检测到当前目录（%s）安装的是桌面图形版，请在桌面应用「设置 › 关于」中更新，或安装对应的桌面更新包", opts.InstallDir)
	}

	asset, ok := manifest.Assets[opts.AssetKey]
	if !ok {
		return fmt.Errorf("更新清单中尚未提供 %s 安装包，请前往下载页手动升级", opts.AssetKey)
	}
	if !dirWritable(opts.InstallDir) {
		return fmt.Errorf("没有安装目录 %s 的写权限（如安装在系统目录，请运行 sudo pasteferry-cli update）", opts.InstallDir)
	}

	if !opts.AssumeYes {
		fmt.Fprintf(opts.Stdout, "\n确认下载并升级到 %s（%s）？[Y/n] ", latest.String(), humanBytes(asset.Size))
		line, _ := bufio.NewReader(opts.Stdin).ReadString('\n')
		ans := strings.TrimSpace(line)
		if ans != "" && !strings.EqualFold(ans, "y") && !strings.EqualFold(ans, "yes") {
			fmt.Fprintln(opts.Stdout, "已取消升级")
			return nil
		}
	}

	workRoot := opts.DataRoot
	if workRoot == "" {
		workRoot = os.TempDir()
	}
	workDir := filepath.Join(workRoot, "updates", latest.String())
	defer os.RemoveAll(workDir)

	fmt.Fprintf(opts.Stdout, "正在下载 %s（%s）…\n", asset.Name, humanBytes(asset.Size))
	pkgPath, err := update.Download(ctx, opts.HTTP, manifest, found.Source, asset, workDir, func(done, total int64) {
		if total > 0 && opts.Stdout == os.Stdout {
			pct := float64(done) * 100 / float64(total)
			fmt.Fprintf(opts.Stdout, "\r  %5.1f%%  %s / %s", pct, humanBytes(done), humanBytes(total))
		}
	})
	if opts.Stdout == os.Stdout {
		fmt.Fprintln(opts.Stdout)
	}
	if err != nil {
		return fmt.Errorf("下载更新包失败: %w", err)
	}

	extractDir := filepath.Join(workDir, "extracted")
	_ = os.RemoveAll(extractDir)
	if err := update.Untar(pkgPath, extractDir); err != nil {
		return fmt.Errorf("解压更新包失败: %w", err)
	}

	srcDir := filepath.Join(extractDir, opts.ArchiveSubdir)
	for _, bin := range []string{"pasteferryd", "pasteferry-cli"} {
		if !fileExists(filepath.Join(srcDir, bin)) {
			return fmt.Errorf("更新包内缺少 %s", bin)
		}
	}
	for _, bin := range []string{"pasteferryd", "pasteferry-cli"} {
		if err := update.ReplaceExecutable(filepath.Join(srcDir, bin), filepath.Join(opts.InstallDir, bin)); err != nil {
			return fmt.Errorf("替换 %s 失败: %w", bin, err)
		}
	}

	if opts.RestartService != nil {
		restarted, err := opts.RestartService()
		if err != nil {
			return fmt.Errorf("二进制已升级到 %s，但重启后台服务失败: %w（请手动执行 pasteferry-cli service restart）", latest.String(), err)
		}
		if restarted {
			fmt.Fprintf(opts.Stdout, "✓ 已升级到 %s 并重启后台服务\n", latest.String())
			return nil
		}
	}
	fmt.Fprintf(opts.Stdout, "✓ 已升级到 %s\n", latest.String())
	return nil
}

func detectTerminalLanguage() string {
	for _, k := range []string{"LC_ALL", "LC_MESSAGES", "LANG"} {
		if v := os.Getenv(k); v != "" {
			v = strings.Split(v, ".")[0]
			return strings.ReplaceAll(v, "_", "-")
		}
	}
	return "zh-Hans"
}

func fileExists(path string) bool {
	st, err := os.Stat(path)
	return err == nil && !st.IsDir()
}

func dirWritable(dir string) bool {
	f, err := os.CreateTemp(dir, ".pasteferry-cli-write-test-*")
	if err != nil {
		return false
	}
	name := f.Name()
	f.Close()
	return os.Remove(name) == nil
}
