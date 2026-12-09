package main

import (
	"context"
	"errors"
	"fmt"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

func configCommand(ctx context.Context, c pb.DaemonServiceClient, args []string) error {
	if len(args) == 0 || (len(args) == 1 && args[0] == "get") {
		return showConfig(ctx, c)
	}
	if args[0] == "get" {
		return errors.New("用法: pasteferry-cli config [get]")
	}
	if args[0] == "set" {
		return setConfigItem(ctx, c, args[1:])
	}
	return fmt.Errorf("未知的 config 子命令 %q（用法: pasteferry-cli config [get | set <项> <值>]）", args[0])
}

func showConfig(ctx context.Context, c pb.DaemonServiceClient) error {
	ctx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()

	cfg, err := c.GetConfig(ctx, &pb.Empty{})
	if err != nil {
		return err
	}
	fmt.Printf("设备名称      %s\n", cfg.GetDeviceName())
	fmt.Printf("连接服务      %s\n", formatServiceMode(cfg))
	fmt.Printf("局域网发现    %s\n", boolText(!cfg.GetLanDisabled(), "开启", "关闭"))
	fmt.Printf("接收配对文件  %s\n", boolText(!cfg.GetReceiveDisabled(), "开启", "关闭"))
	recvDir := cfg.GetReceiveDir()
	if recvDir == "" {
		recvDir = config.DownloadsDir() + "（默认）"
	}
	fmt.Printf("收件目录      %s\n", recvDir)
	recvFrom := cfg.GetReceiveFrom()
	if recvFrom == "" {
		recvFrom = "friends"
	}
	fmt.Printf("允许谁发文件  %s\n", recvFrom)
	fmt.Printf("仅用自建STUN  %v\n", cfg.GetOnlyOwnStun())
	fmt.Printf("自动检查更新  %s\n", boolText(!cfg.GetUpdateCheckDisabled(), "开启", "关闭"))
	ch := "正式版 (stable)"
	if strings.EqualFold(cfg.GetUpdateChannel(), "beta") {
		ch = "内测版 (beta)"
	}
	fmt.Printf("更新通道      %s\n", ch)
	fmt.Printf("剪贴板同步    %s（自动写入本机剪贴板：%v）\n",
		boolText(!cfg.GetRealtimeSyncDisabled(), "开启", "关闭"), cfg.GetAutoApplyToClipboard())
	fmt.Printf("自动同步阈值  %s\n", humanBytes(cfg.GetAutoSyncThresholdBytes()))
	fmt.Printf("历史保留      %s\n", time.Duration(cfg.GetHistoryTtlSeconds())*time.Second)
	fmt.Printf("缓存保留      %s\n", time.Duration(cfg.GetCacheTtlSeconds())*time.Second)
	return nil
}

func formatServiceMode(cfg *pb.Config) string {
	switch cfg.GetServiceMode() {
	case pb.ServiceMode_SERVICE_MODE_OFFICIAL:
		return "官方服务（跨网打洞 + 加密中转）"
	case pb.ServiceMode_SERVICE_MODE_CUSTOM:
		u := cfg.GetCustomSignalingUrl()
		if u == "" {
			u = cfg.GetSignalingUrl()
		}
		return "自建服务器 " + u
	case pb.ServiceMode_SERVICE_MODE_LAN:
		return "仅局域网 / Tailscale（未启用服务器）"
	default:
		if cfg.GetSignalingUrl() != "" {
			return cfg.GetSignalingUrl()
		}
		return "仅局域网 / Tailscale（未启用服务器）"
	}
}

func setConfigItem(ctx context.Context, c pb.DaemonServiceClient, args []string) error {
	if len(args) < 2 {
		return errors.New("用法: pasteferry-cli config set <name|service|receive-dir|receive|receive-from|lan|only-own-stun|update-check|update-channel> <值>")
	}
	key := strings.ToLower(strings.TrimSpace(args[0]))
	val := strings.TrimSpace(strings.Join(args[1:], " "))

	ctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()

	cfg, err := c.GetConfig(ctx, &pb.Empty{})
	if err != nil {
		return err
	}

	switch key {
	case "name", "device-name", "device_name":
		if val == "" {
			return errors.New("设备名称不能为空")
		}
		cfg.DeviceName = val

	case "service", "server", "signaling-url":
		switch strings.ToLower(val) {
		case "lan", "off", "none":
			cfg.ServiceMode = pb.ServiceMode_SERVICE_MODE_LAN
			cfg.SignalingUrl = ""
		case "official", "on":
			cfg.ServiceMode = pb.ServiceMode_SERVICE_MODE_OFFICIAL
			cfg.SignalingUrl = ""
			if cfg.OfficialNoticeAck == "" {
				cfg.OfficialNoticeAck = "cli"
			}
		default:
			u, err := url.Parse(val)
			if err != nil || (u.Scheme != "ws" && u.Scheme != "wss") || u.Host == "" {
				return fmt.Errorf("无效的服务值 %q：应为 lan、official，或以 ws:// / wss:// 开头的信令服务器地址", val)
			}
			cfg.ServiceMode = pb.ServiceMode_SERVICE_MODE_CUSTOM
			cfg.CustomSignalingUrl = val
			cfg.SignalingUrl = val
		}

	case "receive-dir", "receive_dir":
		if strings.EqualFold(val, "default") || strings.EqualFold(val, "reset") {
			cfg.ReceiveDir = ""
		} else {
			abs, err := filepath.Abs(val)
			if err != nil {
				return err
			}
			if err := os.MkdirAll(abs, 0o755); err != nil {
				return fmt.Errorf("创建目录 %s 失败: %w", abs, err)
			}
			chk, err := c.CheckReceiveDir(ctx, &pb.CheckReceiveDirRequest{Path: abs})
			if err != nil {
				return err
			}
			if !chk.GetOk() {
				msg := chk.GetError()
				if msg == "" {
					msg = "后台服务没有该目录的写入权限"
				}
				return fmt.Errorf("收件目录 %s 不可写: %s", abs, msg)
			}
			cfg.ReceiveDir = abs
		}

	case "receive":
		on, err := parseOnOff(val)
		if err != nil {
			return err
		}
		cfg.ReceiveDisabled = !on

	case "receive-from", "receive_from":
		switch strings.ToLower(val) {
		case "off", "friends", "everyone":
			cfg.ReceiveFrom = strings.ToLower(val)
		default:
			return fmt.Errorf("receive-from 仅支持 off、friends 或 everyone（当前输入 %q）", val)
		}

	case "lan":
		on, err := parseOnOff(val)
		if err != nil {
			return err
		}
		cfg.LanDisabled = !on

	case "only-own-stun", "only_own_stun":
		on, err := parseOnOff(val)
		if err != nil {
			return err
		}
		cfg.OnlyOwnStun = on

	case "update-check", "auto-update-check", "update_check":
		on, err := parseOnOff(val)
		if err != nil {
			return err
		}
		cfg.UpdateCheckDisabled = !on

	case "update-channel", "update_channel", "channel":
		switch strings.ToLower(val) {
		case "stable", "off", "release":
			cfg.UpdateChannel = ""
		case "beta", "on":
			cfg.UpdateChannel = "beta"
		default:
			return fmt.Errorf("无效的更新通道 %q：应为 stable 或 beta", val)
		}

	default:
		return fmt.Errorf("不支持的配置项 %q（运行 pasteferry-cli config --help 查看可配置项）", key)
	}

	updated, err := c.UpdateConfig(ctx, cfg)
	if err != nil {
		return err
	}
	switch key {
	case "name", "device-name", "device_name":
		fmt.Printf("✓ 设备名称已更新为：%s\n", updated.GetDeviceName())
	case "service", "server", "signaling-url":
		fmt.Printf("✓ 连接服务已更新为：%s\n", formatServiceMode(updated))
	case "receive-dir", "receive_dir":
		dir := updated.GetReceiveDir()
		if dir == "" {
			dir = config.DownloadsDir() + "（默认）"
		}
		fmt.Printf("✓ 收件目录已更新为：%s\n", dir)
	case "receive":
		fmt.Printf("✓ 接收配对设备文件：%s\n", boolText(!updated.GetReceiveDisabled(), "开启", "关闭"))
	case "receive-from", "receive_from":
		fmt.Printf("✓ 允许谁发文件：%s\n", updated.GetReceiveFrom())
	case "lan":
		fmt.Printf("✓ 局域网发现：%s\n", boolText(!updated.GetLanDisabled(), "开启", "关闭"))
	case "only-own-stun", "only_own_stun":
		fmt.Printf("✓ 仅用自建 STUN：%v\n", updated.GetOnlyOwnStun())
	case "update-check", "auto-update-check", "update_check":
		fmt.Printf("✓ 自动检查更新：%s\n", boolText(!updated.GetUpdateCheckDisabled(), "开启", "关闭"))
	case "update-channel", "update_channel", "channel":
		label := "正式版 (stable)"
		if strings.EqualFold(updated.GetUpdateChannel(), "beta") {
			label = "内测版 (beta)"
		}
		fmt.Printf("✓ 更新通道：%s\n", label)
	}
	return nil
}

func parseOnOff(s string) (bool, error) {
	switch strings.ToLower(strings.TrimSpace(s)) {
	case "on", "true", "1", "yes":
		return true, nil
	case "off", "false", "0", "no":
		return false, nil
	default:
		return false, fmt.Errorf("期望 on 或 off，收到 %q", s)
	}
}
