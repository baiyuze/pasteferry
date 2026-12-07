package update

import (
	"errors"
	"fmt"
	"log/slog"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
)

func prepare(p *Plan, work string) error {
	switch p.Kind {
	case KindLinuxTar:
		return stageFolder(p, untar, "pasteferry", "pasteferryd")
	case KindLinuxCLI:
		sub := "pasteferry-cli-linux-" + runtime.GOARCH
		root := filepath.Join(work, "extracted")
		_ = os.RemoveAll(root)
		if err := untar(p.Package, root); err != nil {
			return fmt.Errorf("解压新版本: %w", err)
		}
		staged := filepath.Join(root, sub)
		for _, name := range []string{"pasteferryd", "pasteferry-cli"} {
			if st, err := os.Stat(filepath.Join(staged, name)); err != nil || st.IsDir() {
				return fmt.Errorf("新版本里缺少 %s", name)
			}
		}
		p.Staged = staged
	}
	return nil
}

func apply(p *Plan, log *slog.Logger) error {
	switch p.Kind {
	case KindLinuxDeb:
		// /opt 要管理员权限：pkexec 会弹出系统的密码框
		out, err := exec.Command("pkexec", "dpkg", "-i", p.Package).CombinedOutput()
		// 126：用户关掉了密码框。127：没拿到授权，常见的是系统根本没弹密码框——
		// 后台服务不在桌面会话里（比如从 SSH 启动），找不到桌面的认证代理
		var exit *exec.ExitError
		if errors.As(err, &exit) && exit.ExitCode() == 126 {
			return errors.New("没有获得管理员授权，已取消安装")
		}
		if errors.As(err, &exit) && exit.ExitCode() == 127 {
			log.Warn("pkexec 没有获得授权", "out", strings.TrimSpace(string(out)))
			return errors.New("系统没有弹出密码框：后台服务不是在桌面里启动的（比如从 SSH 启动）。请退出 PasteFerry，从应用菜单重新打开，在「设置 › 后台服务」里重新启动后再试，或者下载 .deb 手动安装")
		}
		if err != nil {
			return fmt.Errorf("安装 .deb 失败: %v %s", err, strings.TrimSpace(string(out)))
		}
		stopDaemons(p, log)
		return nil
	case KindLinuxTar:
		stopDaemons(p, log)
		return swapDir(p.App, p.Staged, oldFolder(p))
	case KindLinuxCLI:
		for _, name := range []string{"pasteferryd", "pasteferry-cli"} {
			if err := ReplaceExecutable(filepath.Join(p.Staged, name), filepath.Join(p.App, name)); err != nil {
				return fmt.Errorf("更新 %s: %w", name, err)
			}
		}
		stopDaemons(p, log)
		return nil
	}
	return fmt.Errorf("不支持的安装方式 %s", p.Kind)
}

// relaunch 按开机自启的方式重新拉起后台服务（原先在运行、现在没在运行时），再打开界面。
func relaunch(p *Plan, log *slog.Logger) error {
	if p.Kind == KindLinuxCLI {
		if p.Staged != "" {
			defer os.RemoveAll(filepath.Dir(p.Staged))
		}
		if len(p.Daemons) > 0 && !anyAlive(p.Daemons) {
			if err := startDetached(filepath.Join(p.App, "pasteferryd"), "-supervise", "-headless"); err != nil {
				log.Warn("启动后台服务失败", "err", err)
			}
		}
		return nil
	}
	if len(p.Daemons) > 0 && !anyAlive(p.Daemons) {
		if err := startDetached(filepath.Join(p.App, "pasteferryd"), "-supervise"); err != nil {
			log.Warn("启动后台服务失败", "err", err)
		}
	}
	if p.Kind == KindLinuxTar {
		defer os.RemoveAll(oldFolder(p))
		if p.Staged != "" {
			defer os.RemoveAll(stagingRoot(p))
		}
	}
	return startDetached(filepath.Join(p.App, "pasteferry"))
}

func anyAlive(pids []int) bool {
	for _, pid := range pids {
		if pid > 0 && alive(pid) {
			return true
		}
	}
	return false
}
