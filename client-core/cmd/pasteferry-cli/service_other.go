//go:build !linux

package main

import "errors"

func serviceCommand(string, []string) error {
	return errors.New("service 命令仅用于 Linux 无桌面客户端；macOS 与 Windows 请在应用设置中管理后台服务")
}

func restartManagedServiceIfRunning(string) (bool, error) {
	return false, nil
}
