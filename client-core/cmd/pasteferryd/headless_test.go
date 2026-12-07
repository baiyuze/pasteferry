package main

import (
	"os"
	"testing"

	"github.com/baiyuze/pasteferry/client-core/internal/clipboard"
	"github.com/baiyuze/pasteferry/client-core/internal/config"
)

func TestEnsureHeadlessDefaultsFreshAndPreserved(t *testing.T) {
	dir := t.TempDir()
	paths := config.PathsUnder(dir)
	if err := paths.EnsureDirs(); err != nil {
		t.Fatal(err)
	}
	if err := ensureHeadlessDefaults(paths); err != nil {
		t.Fatal(err)
	}
	cfg, err := config.Load(paths)
	if err != nil {
		t.Fatal(err)
	}
	if !cfg.RealtimeSyncDisabled || cfg.AutoApplyToClipboard || !cfg.QuickPasteDisabled || !cfg.ReceiveNotifyDisabled {
		t.Fatalf("unexpected headless defaults: %+v", cfg)
	}

	// 用户已有配置时不能被下次 -headless 启动覆盖
	cfg.DeviceName = "my-nas"
	cfg.ServiceMode = "official"
	cfg.ReceiveDir = "/data/inbox"
	if err := config.Save(paths, cfg); err != nil {
		t.Fatal(err)
	}
	if err := ensureHeadlessDefaults(paths); err != nil {
		t.Fatal(err)
	}
	reloaded, err := config.Load(paths)
	if err != nil {
		t.Fatal(err)
	}
	if reloaded.DeviceName != "my-nas" || reloaded.ServiceMode != "official" || reloaded.ReceiveDir != "/data/inbox" {
		t.Fatalf("existing config overwritten: %+v", reloaded)
	}
}

func TestHeadlessClipboardNoop(t *testing.T) {
	var cb clipboard.Clipboard = headlessClipboard{}
	if cb.Permission() != clipboard.PermissionNotApplicable {
		t.Fatalf("unexpected permission: %v", cb.Permission())
	}
	if snap, err := cb.Peek(); err != nil || snap.ChangeCount != 0 {
		t.Fatalf("unexpected peek: %+v, %v", snap, err)
	}
	if _, err := cb.Read(); err == nil {
		t.Fatal("expected Read to fail in headless mode")
	}
	if err := cb.Write(clipboard.Content{Kind: clipboard.KindText, Text: "hi"}); err == nil {
		t.Fatal("expected Write to fail in headless mode")
	}
	if _, err := os.Stat(t.TempDir()); err != nil {
		t.Fatal(err)
	}
}
