package main

import (
	"errors"
	"os"

	"github.com/baiyuze/pasteferry/client-core/internal/clipboard"
	"github.com/baiyuze/pasteferry/client-core/internal/config"
)

var errHeadlessClipboard = errors.New("当前以无桌面（-headless）模式运行，未启用系统剪贴板")

// headlessClipboard 是无桌面模式下的空剪贴板实现：不连接 X11/桌面会话，只提供设备配对与文件收发。
type headlessClipboard struct{}

func (headlessClipboard) Peek() (clipboard.Snapshot, error) { return clipboard.Snapshot{}, nil }
func (headlessClipboard) Read() (clipboard.Content, error) {
	return clipboard.Content{}, errHeadlessClipboard
}
func (headlessClipboard) Write(clipboard.Content) error    { return errHeadlessClipboard }
func (headlessClipboard) Permission() clipboard.Permission { return clipboard.PermissionNotApplicable }
func (headlessClipboard) OpenPermissionSettings() error    { return errHeadlessClipboard }

// ensureHeadlessDefaults 在首次无桌面启动（配置文件尚不存在）时，
// 默认关闭剪贴板自动同步、自动写入、快捷粘贴与桌面通知。已有配置文件则保持用户设置不变。
func ensureHeadlessDefaults(paths config.Paths) error {
	if _, err := os.Stat(paths.Config); err == nil || !os.IsNotExist(err) {
		return nil
	}
	c := config.Default()
	c.ServiceMode = "lan"
	c.RealtimeSyncDisabled = true
	c.AutoApplyToClipboard = false
	c.QuickPasteDisabled = true
	c.ReceiveNotifyDisabled = true
	c.Validate()
	return config.Save(paths, c)
}
