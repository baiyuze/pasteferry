//go:build linux

package main

import (
	"bufio"
	"context"
	"errors"
	"fmt"
	"io"
	"os"
	"os/exec"
	"os/user"
	"path/filepath"
	"strconv"
	"strings"
	"syscall"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	"github.com/baiyuze/pasteferry/client-core/internal/rpc"
	"google.golang.org/grpc"
	"google.golang.org/grpc/credentials/insecure"
	"google.golang.org/grpc/metadata"

	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

const (
	systemdUnitName   = "pasteferryd.service"
	systemServicePath = "/etc/systemd/system/" + systemdUnitName
)

func serviceCommand(dataDir string, args []string) error {
	if len(args) == 0 {
		return errors.New("用法: pasteferry-cli service <install|uninstall|start|stop|restart|status|logs>")
	}
	sub := args[0]
	rest := args[1:]
	switch sub {
	case "install":
		return serviceInstall(dataDir, rest)
	case "uninstall", "remove":
		return serviceUninstall(dataDir)
	case "start":
		return serviceStart(dataDir)
	case "stop":
		return serviceStop(dataDir)
	case "restart":
		return serviceRestart(dataDir)
	case "status":
		return serviceStatus(dataDir)
	case "logs", "log":
		return serviceLogs(dataDir, rest)
	default:
		return fmt.Errorf("未知的 service 子命令 %q（支持 install、uninstall、start、stop、restart、status、logs）", sub)
	}
}

type serviceMode int

const (
	modeDaemonOnly serviceMode = iota
	modeSystemdSystem
	modeSystemdUser
)

func detectServiceMode() serviceMode {
	if os.Getenv("PASTEFERRY_NO_SYSTEMD") == "1" {
		return modeDaemonOnly
	}
	if _, err := exec.LookPath("systemctl"); err != nil {
		return modeDaemonOnly
	}
	if _, err := os.Stat("/run/systemd/system"); err != nil {
		return modeDaemonOnly
	}
	if os.Geteuid() == 0 {
		return modeSystemdSystem
	}
	if exec.Command("systemctl", "--user", "show-environment").Run() == nil {
		return modeSystemdUser
	}
	return modeDaemonOnly
}

func userServicePath() (string, error) {
	cfgDir := os.Getenv("XDG_CONFIG_HOME")
	if !filepath.IsAbs(cfgDir) {
		home, err := os.UserHomeDir()
		if err != nil {
			return "", err
		}
		cfgDir = filepath.Join(home, ".config")
	}
	return filepath.Join(cfgDir, "systemd", "user", systemdUnitName), nil
}

func findDaemonBinary() (string, error) {
	if self, err := os.Executable(); err == nil {
		if resolved, err := filepath.EvalSymlinks(self); err == nil {
			self = resolved
		}
		candidate := filepath.Join(filepath.Dir(self), "pasteferryd")
		if st, err := os.Stat(candidate); err == nil && !st.IsDir() {
			return candidate, nil
		}
	}
	if p, err := exec.LookPath("pasteferryd"); err == nil {
		return filepath.Abs(p)
	}
	return "", errors.New("找不到 pasteferryd 二进制（请确认 pasteferryd 与 pasteferry-cli 在同一目录或在 PATH 中）")
}

func serviceInstall(dataDir string, args []string) error {
	targetUser := ""
	for i := 0; i < len(args); i++ {
		switch args[i] {
		case "--user", "-user":
			if i+1 >= len(args) {
				return errors.New("用法: pasteferry-cli service install [--user 用户名]")
			}
			targetUser = args[i+1]
			i++
		default:
			return fmt.Errorf("未知选项 %q（用法: pasteferry-cli service install [--user 用户名]）", args[i])
		}
	}

	daemonExe, err := findDaemonBinary()
	if err != nil {
		return err
	}
	var absDataDir string
	if dataDir != "" {
		if absDataDir, err = filepath.Abs(dataDir); err != nil {
			return err
		}
	}

	switch detectServiceMode() {
	case modeSystemdSystem:
		if targetUser == "" {
			targetUser = "root"
		}
		u, err := user.Lookup(targetUser)
		if err != nil {
			return fmt.Errorf("找不到系统用户 %q: %w", targetUser, err)
		}
		execLine := quoteSystemdArg(daemonExe) + " -headless"
		if absDataDir != "" {
			execLine += " -data-dir " + quoteSystemdArg(absDataDir)
		}
		unit := fmt.Sprintf(`[Unit]
Description=PasteFerry Headless Client Daemon
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=%s
WorkingDirectory=%s
Environment="HOME=%s"
ExecStart=%s
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
`, u.Username, u.HomeDir, u.HomeDir, execLine)

		if err := os.WriteFile(systemServicePath, []byte(unit), 0o644); err != nil {
			return fmt.Errorf("写入 %s: %w", systemServicePath, err)
		}
		if err := runSystemctl(false, "daemon-reload"); err != nil {
			return err
		}
		if err := runSystemctl(false, "enable", systemdUnitName); err != nil {
			return err
		}
		if err := runSystemctl(false, "restart", systemdUnitName); err != nil {
			return err
		}
		if err := waitForServiceEndpoint(dataDir, 5*time.Second); err != nil {
			return err
		}
		fmt.Printf("✓ 已注册并启动 systemd 系统服务（运行用户：%s）\n", u.Username)
		return nil

	case modeSystemdUser:
		if targetUser != "" {
			return errors.New("--user 仅在 root 安装系统级服务时可用")
		}
		unitPath, err := userServicePath()
		if err != nil {
			return err
		}
		if err := os.MkdirAll(filepath.Dir(unitPath), 0o755); err != nil {
			return err
		}
		execLine := quoteSystemdArg(daemonExe) + " -headless"
		if absDataDir != "" {
			execLine += " -data-dir " + quoteSystemdArg(absDataDir)
		}
		unit := fmt.Sprintf(`[Unit]
Description=PasteFerry Headless Client Daemon
After=network-online.target

[Service]
Type=simple
ExecStart=%s
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
`, execLine)

		if err := os.WriteFile(unitPath, []byte(unit), 0o644); err != nil {
			return fmt.Errorf("写入 %s: %w", unitPath, err)
		}
		if err := runSystemctl(true, "daemon-reload"); err != nil {
			return err
		}
		if err := runSystemctl(true, "enable", systemdUnitName); err != nil {
			return err
		}
		if err := runSystemctl(true, "restart", systemdUnitName); err != nil {
			return err
		}
		if err := waitForServiceEndpoint(dataDir, 5*time.Second); err != nil {
			return err
		}
		fmt.Printf("✓ 已注册并启动 systemd 用户服务（%s）\n", unitPath)
		checkUserLinger()
		return nil

	default:
		if err := startDetachedSupervisor(daemonExe, absDataDir); err != nil {
			return err
		}
		fmt.Println("✓ 当前环境未检测到 systemd，已在后台启动 pasteferryd 守护进程")
		return nil
	}
}

func checkUserLinger() {
	u, err := user.Current()
	if err != nil || u.Username == "" {
		return
	}
	if out, err := exec.Command("loginctl", "show-user", u.Username, "-p", "Linger").Output(); err == nil {
		if strings.Contains(string(out), "Linger=yes") {
			return
		}
	}
	if exec.Command("loginctl", "enable-linger", u.Username).Run() == nil {
		return
	}
	fmt.Printf("  提示：建议执行 sudo loginctl enable-linger %s，确保退出 SSH 后后台服务继续常驻\n", u.Username)
}

func serviceUninstall(dataDir string) error {
	paths, _ := resolveServicePaths(dataDir)
	removed := false
	if dataDir == "" {
		if _, err := os.Stat(systemServicePath); err == nil {
			if os.Geteuid() != 0 {
				return errors.New("当前注册的是系统级 systemd 服务，请使用 sudo 卸载：sudo pasteferry-cli service uninstall")
			}
			_ = exec.Command("systemctl", "disable", "--now", systemdUnitName).Run()
			_ = os.Remove(systemServicePath)
			_ = exec.Command("systemctl", "daemon-reload").Run()
			removed = true
		}
		if unitPath, err := userServicePath(); err == nil {
			if _, err := os.Stat(unitPath); err == nil {
				_ = exec.Command("systemctl", "--user", "disable", "--now", systemdUnitName).Run()
				_ = os.Remove(unitPath)
				_ = exec.Command("systemctl", "--user", "daemon-reload").Run()
				removed = true
			}
		}
	}
	if paths.Root != "" {
		_ = stopDetachedDaemon(paths.Root)
	} else {
		_ = stopDetachedDaemon(dataDir)
	}
	if removed {
		fmt.Println("✓ 已停止并移除 systemd 服务（配对与数据目录已保留）")
	} else {
		fmt.Println("✓ 已停止后台服务（配对与数据目录已保留）")
	}
	return nil
}

func serviceStart(dataDir string) error {
	if mode, ok := installedSystemdMode(dataDir); ok {
		if mode == modeSystemdSystem && os.Geteuid() != 0 {
			return errors.New("当前已注册为系统级 systemd 服务，请使用 sudo pasteferry-cli service start")
		}
		if err := runSystemctl(mode == modeSystemdUser, "start", systemdUnitName); err != nil {
			return err
		}
		if err := waitForServiceEndpoint(dataDir, 5*time.Second); err != nil {
			return err
		}
		fmt.Println("✓ 后台服务已启动")
		return nil
	}
	daemonExe, err := findDaemonBinary()
	if err != nil {
		return err
	}
	absDataDir := ""
	if dataDir != "" {
		if absDataDir, err = filepath.Abs(dataDir); err != nil {
			return err
		}
	}
	if err := startDetachedSupervisor(daemonExe, absDataDir); err != nil {
		return err
	}
	fmt.Println("✓ 后台守护进程已启动")
	return nil
}

func serviceStop(dataDir string) error {
	if mode, ok := installedSystemdMode(dataDir); ok {
		if mode == modeSystemdSystem && os.Geteuid() != 0 {
			return errors.New("当前已注册为系统级 systemd 服务，请使用 sudo pasteferry-cli service stop")
		}
		if err := runSystemctl(mode == modeSystemdUser, "stop", systemdUnitName); err != nil {
			return err
		}
	}
	if err := stopDetachedDaemon(dataDir); err != nil {
		return err
	}
	fmt.Println("✓ 后台服务已停止")
	return nil
}

func serviceRestart(dataDir string) error {
	if mode, ok := installedSystemdMode(dataDir); ok {
		if mode == modeSystemdSystem && os.Geteuid() != 0 {
			return errors.New("当前已注册为系统级 systemd 服务，请使用 sudo pasteferry-cli service restart")
		}
		if err := runSystemctl(mode == modeSystemdUser, "restart", systemdUnitName); err != nil {
			return err
		}
		if err := waitForServiceEndpoint(dataDir, 5*time.Second); err != nil {
			return err
		}
		fmt.Println("✓ 后台服务已重启")
		return nil
	}
	_ = stopDetachedDaemon(dataDir)
	return serviceStart(dataDir)
}

func restartManagedServiceIfRunning(dataDir string) (bool, error) {
	if mode, ok := installedSystemdMode(dataDir); ok {
		args := []string{"is-active", "--quiet", systemdUnitName}
		if mode == modeSystemdUser {
			args = append([]string{"--user"}, args...)
		}
		if exec.Command("systemctl", args...).Run() == nil {
			if mode == modeSystemdSystem && os.Geteuid() != 0 {
				return false, errors.New("系统级 systemd 服务需要 root 权限重启（请使用 sudo pasteferry-cli service restart）")
			}
			if err := runSystemctl(mode == modeSystemdUser, "restart", systemdUnitName); err != nil {
				return false, err
			}
			return true, waitForServiceEndpoint(dataDir, 5*time.Second)
		}
	}
	paths, err := resolveServicePaths(dataDir)
	if err != nil {
		return false, nil
	}
	if _, alive := endpointAlive(paths); !alive {
		return false, nil
	}
	if err := stopDetachedDaemon(paths.Root); err != nil {
		return false, err
	}
	daemonExe, err := findDaemonBinary()
	if err != nil {
		return false, err
	}
	absDataDir := ""
	if dataDir != "" {
		absDataDir, _ = filepath.Abs(dataDir)
	}
	return true, startDetachedSupervisor(daemonExe, absDataDir)
}

func serviceStatus(dataDir string) error {
	paths, err := resolveServicePaths(dataDir)
	if err != nil {
		return err
	}
	modeLabel := "未注册 systemd 服务（按需后台守护模式）"
	if mode, ok := installedSystemdMode(dataDir); ok {
		if mode == modeSystemdSystem {
			state := systemctlOutput(false, "is-active", systemdUnitName)
			enabled := systemctlOutput(false, "is-enabled", systemdUnitName)
			modeLabel = fmt.Sprintf("systemd 系统服务（状态: %s，开机自启: %s）", state, enabled)
		} else {
			state := systemctlOutput(true, "is-active", systemdUnitName)
			enabled := systemctlOutput(true, "is-enabled", systemdUnitName)
			modeLabel = fmt.Sprintf("systemd 用户服务（状态: %s，开机自启: %s）", state, enabled)
		}
	}
	fmt.Printf("服务管理    %s\n", modeLabel)
	fmt.Printf("数据目录    %s\n", paths.Root)

	ep, alive := endpointAlive(paths)
	if !alive {
		fmt.Println("进程状态    未运行")
		return nil
	}
	fmt.Printf("进程状态    运行中（PID %d，gRPC 端口 %d，版本 %s）\n", ep.PID, ep.Port, ep.Version)
	return nil
}

func serviceLogs(dataDir string, args []string) error {
	follow := false
	lines := 50
	for i := 0; i < len(args); i++ {
		switch args[i] {
		case "-f", "--follow":
			follow = true
		case "-n", "--lines":
			if i+1 >= len(args) {
				return errors.New("用法: pasteferry-cli service logs [-f] [-n 行数]")
			}
			n, err := strconv.Atoi(args[i+1])
			if err != nil || n <= 0 {
				return fmt.Errorf("无效的行数 %q", args[i+1])
			}
			lines = n
			i++
		default:
			return fmt.Errorf("未知选项 %q（用法: pasteferry-cli service logs [-f] [-n 行数]）", args[i])
		}
	}

	paths, err := resolveServicePaths(dataDir)
	if err == nil {
		logPath := filepath.Join(paths.Root, "logs", "daemon.log")
		if _, statErr := os.Stat(logPath); statErr == nil {
			if follow {
				if tailExe, lookErr := exec.LookPath("tail"); lookErr == nil {
					cmd := exec.Command(tailExe, "-n", strconv.Itoa(lines), "-f", logPath)
					cmd.Stdout, cmd.Stderr = os.Stdout, os.Stderr
					return cmd.Run()
				}
			}
			return printLastLines(logPath, lines)
		}
	}

	if mode, ok := installedSystemdMode(dataDir); ok {
		jArgs := []string{"-u", systemdUnitName, "-n", strconv.Itoa(lines), "--no-pager"}
		if mode == modeSystemdUser {
			jArgs = append([]string{"--user"}, jArgs...)
		}
		if follow {
			jArgs = append(jArgs, "-f")
		}
		cmd := exec.Command("journalctl", jArgs...)
		cmd.Stdout, cmd.Stderr, cmd.Stdin = os.Stdout, os.Stderr, os.Stdin
		return cmd.Run()
	}

	if err != nil {
		return err
	}
	return fmt.Errorf("找不到日志文件 %s（服务可能尚未启动）", filepath.Join(paths.Root, "logs", "daemon.log"))
}

func printLastLines(path string, n int) error {
	f, err := os.Open(path)
	if err != nil {
		return err
	}
	defer f.Close()
	ring := make([]string, 0, n)
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		if len(ring) == n {
			copy(ring, ring[1:])
			ring[n-1] = sc.Text()
		} else {
			ring = append(ring, sc.Text())
		}
	}
	for _, line := range ring {
		fmt.Println(line)
	}
	return sc.Err()
}

// installedSystemdMode 判断默认实例是否已注册为 systemd 服务。
// 显式传入 -data-dir 时表示管理独立实例，不接管全局 systemd 单元。
func installedSystemdMode(dataDir string) (serviceMode, bool) {
	if dataDir != "" || os.Getenv("PASTEFERRY_NO_SYSTEMD") == "1" {
		return modeDaemonOnly, false
	}
	if _, err := exec.LookPath("systemctl"); err != nil {
		return modeDaemonOnly, false
	}
	if _, err := os.Stat("/run/systemd/system"); err != nil {
		return modeDaemonOnly, false
	}
	if unitPath, err := userServicePath(); err == nil && os.Geteuid() != 0 {
		if _, err := os.Stat(unitPath); err == nil {
			return modeSystemdUser, true
		}
	}
	if _, err := os.Stat(systemServicePath); err == nil {
		return modeSystemdSystem, true
	}
	return modeDaemonOnly, false
}

// resolveServicePaths 在未传 -data-dir 且存在系统级 systemd 服务时，
// 从单元文件的 Environment="HOME=..." 解析实际服务用户的数据目录，确保 root 与普通用户看到同一个实例。
func resolveServicePaths(dataDir string) (config.Paths, error) {
	if dataDir != "" {
		return resolvePaths(dataDir)
	}
	if mode, ok := installedSystemdMode(""); ok && mode == modeSystemdSystem {
		if raw, err := os.ReadFile(systemServicePath); err == nil {
			for _, line := range strings.Split(string(raw), "\n") {
				line = strings.TrimSpace(line)
				if v, found := strings.CutPrefix(line, `Environment="HOME=`); found {
					home := strings.TrimSuffix(v, `"`)
					if filepath.IsAbs(home) {
						return config.PathsUnder(filepath.Join(home, ".local", "share", "pasteferry")), nil
					}
				}
			}
		}
	}
	return resolvePaths("")
}

func runSystemctl(userMode bool, args ...string) error {
	if userMode {
		args = append([]string{"--user"}, args...)
	}
	out, err := exec.Command("systemctl", args...).CombinedOutput()
	if err != nil {
		return fmt.Errorf("systemctl %s: %v %s", strings.Join(args, " "), err, strings.TrimSpace(string(out)))
	}
	return nil
}

func systemctlOutput(userMode bool, args ...string) string {
	if userMode {
		args = append([]string{"--user"}, args...)
	}
	out, _ := exec.Command("systemctl", args...).Output()
	s := strings.TrimSpace(string(out))
	if s == "" {
		return "unknown"
	}
	return s
}

func quoteSystemdArg(s string) string {
	if !strings.ContainsAny(s, " \t\"\\") {
		return s
	}
	escaped := strings.ReplaceAll(s, `\`, `\\`)
	escaped = strings.ReplaceAll(escaped, `"`, `\"`)
	return `"` + escaped + `"`
}

func startDetachedSupervisor(daemonExe, absDataDir string) error {
	paths, err := resolvePaths(absDataDir)
	if err != nil {
		return err
	}
	if _, alive := endpointAlive(paths); alive {
		return nil
	}
	var args []string
	if absDataDir != "" {
		args = append(args, "-data-dir", absDataDir)
	}
	args = append(args, "-supervise", "-headless")

	devNull, err := os.OpenFile(os.DevNull, os.O_RDWR, 0)
	if err != nil {
		return err
	}
	defer devNull.Close()

	cmd := exec.Command(daemonExe, args...)
	cmd.Stdin, cmd.Stdout, cmd.Stderr = devNull, devNull, devNull
	cmd.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
	if err := cmd.Start(); err != nil {
		return fmt.Errorf("启动 pasteferryd: %w", err)
	}
	_ = cmd.Process.Release()

	deadline := time.Now().Add(5 * time.Second)
	for time.Now().Before(deadline) {
		if _, alive := endpointAlive(paths); alive {
			return nil
		}
		time.Sleep(100 * time.Millisecond)
	}
	return fmt.Errorf("pasteferryd 已启动但未在 5 秒内就绪，请检查日志 %s", filepath.Join(paths.Root, "logs", "daemon.log"))
}

func stopDetachedDaemon(dataDir string) error {
	paths, err := resolvePaths(dataDir)
	if err != nil {
		return err
	}
	ep, err := rpc.ReadEndpoint(paths.Endpoint)
	if err != nil {
		if os.IsNotExist(err) {
			return nil
		}
		return nil
	}
	var pids []int
	if ppid := parentPID(ep.PID); ppid > 1 && isPasteFerryDaemonProcess(ppid) {
		pids = append(pids, ppid)
	}
	if ep.PID > 1 {
		pids = append(pids, ep.PID)
	}
	for _, pid := range pids {
		_ = syscall.Kill(pid, syscall.SIGTERM)
	}
	deadline := time.Now().Add(5 * time.Second)
	for time.Now().Before(deadline) {
		anyAlive := false
		for _, pid := range pids {
			if pid > 1 && syscall.Kill(pid, 0) == nil {
				anyAlive = true
			}
		}
		if !anyAlive {
			_ = os.Remove(paths.Endpoint)
			return nil
		}
		time.Sleep(100 * time.Millisecond)
	}
	for _, pid := range pids {
		if pid > 1 {
			_ = syscall.Kill(pid, syscall.SIGKILL)
		}
	}
	_ = os.Remove(paths.Endpoint)
	return nil
}

func parentPID(pid int) int {
	if pid <= 1 {
		return 0
	}
	raw, err := os.ReadFile(fmt.Sprintf("/proc/%d/stat", pid))
	if err != nil {
		return 0
	}
	idx := strings.LastIndexByte(string(raw), ')')
	if idx < 0 || idx+2 >= len(raw) {
		return 0
	}
	fields := strings.Fields(string(raw[idx+2:]))
	if len(fields) < 2 {
		return 0
	}
	ppid, _ := strconv.Atoi(fields[1])
	return ppid
}

func isPasteFerryDaemonProcess(pid int) bool {
	raw, err := os.ReadFile(fmt.Sprintf("/proc/%d/cmdline", pid))
	if err != nil {
		return false
	}
	return strings.Contains(string(raw), "pasteferryd")
}

func waitForServiceEndpoint(dataDir string, timeout time.Duration) error {
	paths, err := resolveServicePaths(dataDir)
	if err != nil {
		return nil
	}
	deadline := time.Now().Add(timeout)
	for time.Now().Before(deadline) {
		if _, alive := endpointAlive(paths); alive {
			return nil
		}
		time.Sleep(80 * time.Millisecond)
	}
	return fmt.Errorf("后台服务已拉起，但未在 %s 内就绪（可用 pasteferry-cli service logs 查看日志）", timeout)
}

func endpointAlive(paths config.Paths) (rpc.Endpoint, bool) {
	ep, err := rpc.ReadEndpoint(paths.Endpoint)
	if err != nil {
		return rpc.Endpoint{}, false
	}
	ctx, cancel := context.WithTimeout(context.Background(), 800*time.Millisecond)
	defer cancel()
	conn, err := grpc.NewClient(fmt.Sprintf("127.0.0.1:%d", ep.Port),
		grpc.WithTransportCredentials(insecure.NewCredentials()))
	if err != nil {
		return rpc.Endpoint{}, false
	}
	defer conn.Close()
	client := pb.NewDaemonServiceClient(conn)
	callCtx := metadata.AppendToOutgoingContext(ctx, "x-pasteferry-token", ep.Token)
	if _, err := client.GetStatus(callCtx, &pb.Empty{}); err != nil {
		var _ = io.EOF
		return rpc.Endpoint{}, false
	}
	return ep, true
}
