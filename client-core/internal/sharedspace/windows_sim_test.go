package sharedspace

import (
	"os"
	"path/filepath"
	"runtime"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/config"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

// 1. Windows 反斜杠、盘符、UNC、\\?\ 长路径前缀、混合斜杠、大小写保留与安全防穿越全覆盖
func TestWindowsBackslashAndSpecialPaths(t *testing.T) {
	// 1a. 线上协议路径（NormalizeRelPath）必须严格拒绝任何反斜杠、盘符、UNC、穿越与 NUL
	badWirePaths := []string{
		"",
		`sub\file.txt`,
		`a\b\c.md`,
		`\leading\slash.txt`,
		`C:\Users\Alice\doc.txt`,
		`C:/Users/Alice/doc.txt`,
		`c:relative.txt`,
		`\\server\share\doc.txt`,
		`//server/share/doc.txt`,
		`a\..\b.txt`,
		`../escape.txt`,
		`a/../../escape.txt`,
		"/abs/unix.txt",
		"null\x00byte.txt",
	}
	for _, raw := range badWirePaths {
		if got, err := NormalizeRelPath(raw); err == nil {
			t.Fatalf("NormalizeRelPath(%q) should fail, got %q", raw, got)
		}
	}

	// macOS NFD 分解字符（如 café 的 e + U+0301）应自动归并为 NFC，与 Windows 统一
	nfd := "docs/cafe\u0301.txt"
	nfc, err := NormalizeRelPath(nfd)
	if err != nil || nfc != "docs/café.txt" {
		t.Fatalf("expected NFC docs/café.txt, got %q err=%v", nfc, err)
	}

	// 1b. Windows 本地绝对路径（含反斜杠、盘符大小写差异、\\?\ 长路径前缀、UNC）→ 规范化 POSIX 相对路径
	validCases := []struct {
		name string
		root string
		abs  string
		want string
	}{
		{
			name: "standard backslash nested",
			root: `C:\Users\Alice\PasteFerry Shared`,
			abs:  `C:\Users\Alice\PasteFerry Shared\设计稿\v2\Poster.PNG`,
			want: "设计稿/v2/Poster.PNG",
		},
		{
			name: "drive and root case mismatch preserves rel case",
			root: `c:\users\alice\pasteferry shared`,
			abs:  `C:\Users\Alice\PasteFerry Shared\SubDir\ReadMe.MD`,
			want: "SubDir/ReadMe.MD",
		},
		{
			name: "mixed forward and backward slashes",
			root: `C:/Users/Alice/Shared`,
			abs:  `C:\Users\Alice\Shared\a/b\c.txt`,
			want: "a/b/c.txt",
		},
		{
			name: "extended length prefix on abs",
			root: `C:\Users\Alice\Shared`,
			abs:  `\\?\C:\Users\Alice\Shared\deep\nested\file.txt`,
			want: "deep/nested/file.txt",
		},
		{
			name: "extended length prefix on root",
			root: `\\?\D:\Work\Shared`,
			abs:  `d:\work\shared\Report.docx`,
			want: "Report.docx",
		},
		{
			name: "device prefix on abs",
			root: `C:\Shared`,
			abs:  `\\.\C:\Shared\sub\item.bin`,
			want: "sub/item.bin",
		},
		{
			name: "trailing backslash on root",
			root: `E:\Space\`,
			abs:  `E:\Space\hello.txt`,
			want: "hello.txt",
		},
		{
			name: "UNC share and extended UNC",
			root: `\\fileserver\team\Shared`,
			abs:  `\\?\UNC\fileserver\team\Shared\specs\v1.pdf`,
			want: "specs/v1.pdf",
		},
	}
	for _, tc := range validCases {
		t.Run(tc.name, func(t *testing.T) {
			got, err := RelFromLocalForOS("windows", tc.root, tc.abs)
			if err != nil {
				t.Fatalf("RelFromLocalForOS(%q, %q) unexpected err: %v", tc.root, tc.abs, err)
			}
			if got != tc.want {
				t.Fatalf("RelFromLocalForOS(%q, %q) = %q, want %q", tc.root, tc.abs, got, tc.want)
			}
		})
	}

	// 1c. Windows 非法/越界本地路径必须被 RelFromLocalForOS 拒绝
	rejectCases := []struct {
		name string
		root string
		abs  string
	}{
		{"root itself", `C:\Shared`, `C:\Shared`},
		{"root itself with trailing slash", `C:\Shared`, `C:\Shared\`},
		{"different drive", `C:\Shared`, `D:\Shared\a.txt`},
		{"sibling prefix collision", `C:\Shared`, `C:\Shared2\a.txt`},
		{"parent traversal via dotdot", `C:\Users\Alice\Shared`, `C:\Users\Alice\Shared\..\Secret\key.pem`},
		{"different UNC share", `\\srv\shareA\Space`, `\\srv\shareB\Space\a.txt`},
	}
	for _, tc := range rejectCases {
		t.Run("reject_"+tc.name, func(t *testing.T) {
			if got, err := RelFromLocalForOS("windows", tc.root, tc.abs); err == nil {
				t.Fatalf("expected error for (%q, %q), got %q", tc.root, tc.abs, got)
			}
		})
	}

	// 1d. SafeJoinWindows 反斜杠安全落盘拼接
	joined, err := SafeJoinWindows(`C:\Users\Alice\Shared`, "设计稿/v2/logo.png")
	if err != nil || joined != `C:\Users\Alice\Shared\设计稿\v2\logo.png` {
		t.Fatalf("SafeJoinWindows got %q err=%v", joined, err)
	}
	joinedDriveRoot, err := SafeJoinWindows(`D:\`, "a/b.txt")
	if err != nil || joinedDriveRoot != `D:\a\b.txt` {
		t.Fatalf("SafeJoinWindows drive root got %q err=%v", joinedDriveRoot, err)
	}
	joinedUNC, err := SafeJoinWindows(`\\fileserver\team\Shared`, "docs/a.txt")
	if err != nil || joinedUNC != `\\fileserver\team\Shared\docs\a.txt` {
		t.Fatalf("SafeJoinWindows UNC got %q err=%v", joinedUNC, err)
	}
	for _, evil := range []string{"../evil.txt", `sub\evil.txt`, `C:/evil.txt`, "/abs"} {
		if got, err := SafeJoinWindows(`C:\Users\Alice\Shared`, evil); err == nil {
			t.Fatalf("SafeJoinWindows(%q) should reject, got %q", evil, got)
		}
	}
}

// 2. Windows 系统目录拦截、云盘套娃检测、大小写不敏感嵌套检测与忽略规则
func TestWindowsDirCheckCloudDriveAndIgnoreRules(t *testing.T) {
	home := `C:\Users\Alice`
	dataDir := `C:\Users\Alice\AppData\Roaming\PasteFerry`

	forbidden := []string{
		`C:\`,
		`d:\`,
		`\\fileserver\share`,
		`C:\Windows`,
		`c:\windows\System32`,
		`\\?\C:\Windows\Temp`,
		`C:\Program Files`,
		`C:\Program Files\PasteFerry`,
		`C:\Program Files (x86)\Foo`,
		`C:\ProgramData\PasteFerry`,
		`C:\$Recycle.Bin`,
		`C:\System Volume Information`,
		`c:\users\alice`,
		`C:\Users\Alice\AppData\Roaming\PasteFerry`,
		`C:\Users\Alice\AppData\Roaming\PasteFerry\sub`,
	}
	for _, p := range forbidden {
		if !isForbiddenDirForOS("windows", p, dataDir, home) {
			t.Fatalf("expected Windows path %q to be forbidden", p)
		}
	}

	allowed := []string{
		`C:\Users\Alice\PasteFerry Shared`,
		`D:\MyDocs\Windows`,               // 普通用户目录叫 Windows 不能误伤
		`E:\Projects\Program Files Backup`, // 普通备份目录不能误伤
		`\\fileserver\team\PasteFerry`,
	}
	for _, p := range allowed {
		if isForbiddenDirForOS("windows", p, dataDir, home) {
			t.Fatalf("expected Windows path %q to be allowed", p)
		}
	}

	// 云盘套娃检测（含 Windows 反斜杠与 OneDrive 企业版）
	cloudCases := []struct {
		path string
		want string
	}{
		{`C:\Users\Alice\OneDrive\PasteFerry`, "OneDrive"},
		{`C:\Users\Alice\OneDrive - Contoso\Shared`, "OneDrive"},
		{`C:\Users\Alice\Dropbox\Sync`, "Dropbox"},
		{`C:\Users\Alice\Google Drive\Docs`, "Google Drive"},
		{`C:\Users\Alice\iCloudDrive\Space`, "iCloud Drive"},
		{`D:\BaiduNetdisk\Work`, "百度网盘"},
		{`D:\Nutstore\Notes`, "坚果云"},
		{`D:\LocalWork\PasteFerry Shared`, ""},
	}
	for _, tc := range cloudCases {
		if got := detectCloudDriveForOS("windows", tc.path); got != tc.want {
			t.Fatalf("detectCloudDriveForOS(%q) = %q, want %q", tc.path, got, tc.want)
		}
	}

	// Windows 大小写不敏感嵌套判定
	if !sameOrNestedForOS("windows", `C:\Users\Alice\Shared`, `c:\users\alice\shared\sub\dir`) {
		t.Fatal("expected case-insensitive Windows nesting to be true")
	}
	if !sameOrNestedForOS("windows", `\\?\C:\Users\Alice\Shared\Sub`, `C:\Users\Alice\Shared`) {
		t.Fatal("expected extended-prefix Windows nesting to be true")
	}
	if sameOrNestedForOS("windows", `C:\Users\Alice\Shared`, `C:\Users\Alice\Shared2`) {
		t.Fatal("expected sibling Shared2 NOT to be nested")
	}
	if sameOrNestedForOS("windows", `C:\Users\Alice\Shared`, `D:\Users\Alice\Shared`) {
		t.Fatal("expected different drive NOT to be nested")
	}

	// Windows 常见系统垃圾与 Office/浏览器临时文件忽略清单
	mustIgnore := []struct {
		rel   string
		isDir bool
	}{
		{"Thumbs.db", false},
		{"sub/ehthumbs.db", false},
		{"desktop.ini", false},
		{"$RECYCLE.BIN/S-1-5-21", false},
		{"System Volume Information/WPSettings.dat", false},
		{"~$Quarterly.docx", false},
		{"~WRL0001.tmp", false},
		{"download.crdownload", false},
		{"video.part", false},
		{"frontend/node_modules/pkg/index.js", false},
	}
	for _, tc := range mustIgnore {
		if !ShouldIgnore(tc.rel, tc.isDir) {
			t.Fatalf("expected ShouldIgnore(%q, %v) = true", tc.rel, tc.isDir)
		}
	}

	// Windows 非法文件名全维度校验
	badNames := []struct {
		rel    string
		reason string
	}{
		{"report:2026.txt", "illegal_char"},
		{"what?.md", "illegal_char"},
		{"star*.txt", "illegal_char"},
		{"pipe|name.txt", "illegal_char"},
		{"angle<1>.txt", "illegal_char"},
		{`quote"name.txt`, "illegal_char"},
		{"CON.txt", "reserved_name"},
		{"sub/nul", "reserved_name"},
		{"sub/COM1 .log", "reserved_name"},
		{"LPT9.tar.gz", "reserved_name"},
		{"trailing-dot.", "trailing_space_or_dot"},
		{"sub/trailing-space /ok.txt", "trailing_space_or_dot"},
		{"ctrl\x07bell.txt", "control_char"},
		{strings.Repeat("a", 256) + ".txt", "segment_too_long"},
	}
	for _, tc := range badNames {
		ok, reason := ValidateWindowsPath(tc.rel)
		if ok || reason != tc.reason {
			t.Fatalf("ValidateWindowsPath(%q) = (%v, %q), want (false, %q)", tc.rel, ok, reason, tc.reason)
		}
	}
}

// 3. Mac → Windows 跨平台端到端模拟：含 Windows 非法文件名时单条跳过、不阻塞队列、UI 标状态、不刷屏
func TestMacToWindowsIllegalFilenamesAndNonBlockingQueue(t *testing.T) {
	h := newAdvHarness(t)
	engMac, dirMac := h.addNode("devMac", "MacBook", config.SharedSpaceModeRealtime)
	engWin, dirWin := h.addNode("devWin", "WinPC", config.SharedSpaceModeRealtime)
	engMac.targetOS = "darwin"
	engWin.targetOS = "windows"

	// Mac 写入正常文件；POSIX 系统上直接在磁盘创建 Windows 非法文件名，在真实 Windows 宿主跑测试时通过协议清单注入模拟远端 Mac 发来非法名
	_ = os.MkdirAll(filepath.Join(dirMac, "good"), 0o755)
	_ = os.WriteFile(filepath.Join(dirMac, "good/before.txt"), []byte("ok-before"), 0o644)
	_ = os.WriteFile(filepath.Join(dirMac, "good/中文 空格.md"), []byte("ok-cjk"), 0o644)
	if runtime.GOOS != "windows" {
		_ = os.WriteFile(filepath.Join(dirMac, "CON.txt"), []byte("reserved"), 0o644)
		_ = os.WriteFile(filepath.Join(dirMac, "what?.md"), []byte("question"), 0o644)
		_ = os.WriteFile(filepath.Join(dirMac, "trailing-dot."), []byte("dot"), 0o644)
		_ = os.WriteFile(filepath.Join(dirMac, "trailing-space "), []byte("space"), 0o644)
	}
	_ = os.WriteFile(filepath.Join(dirMac, "good/after.txt"), []byte("ok-after"), 0o644)

	engMac.Start()
	defer engMac.Close()
	engWin.Start()
	defer engWin.Close()

	// 验证所有合法文件均不受非法文件名阻塞，顺利同步到 WinPC
	waitUntil(t, 6*time.Second, "all valid files synced to simulated Windows", func() bool {
		b1, e1 := os.ReadFile(filepath.Join(dirWin, "good/before.txt"))
		b2, e2 := os.ReadFile(filepath.Join(dirWin, "good/中文 空格.md"))
		b3, e3 := os.ReadFile(filepath.Join(dirWin, "good/after.txt"))
		return e1 == nil && string(b1) == "ok-before" &&
			e2 == nil && string(b2) == "ok-cjk" &&
			e3 == nil && string(b3) == "ok-after"
	})

	// 通过协议注入 Mac 发来的 Windows 非法文件名（确保在 Windows 真实宿主跑测试时同样完整覆盖每一种非法名）
	injectBad := []string{"report:2026.txt"}
	if runtime.GOOS == "windows" {
		injectBad = append(injectBad, "CON.txt", "what?.md", "trailing-dot.", "trailing-space ")
	}
	var injected []*pb.SharedSpaceEntry
	for i, name := range injectBad {
		injected = append(injected, &pb.SharedSpaceEntry{
			RelPath:      name,
			Size:         5,
			Sha256:       []byte("12345678901234567890123456789012"),
			Version:      map[string]uint64{"devMac": 1},
			LastDeviceId: "devMac",
			LastModUnix:  time.Now().Unix(),
			Seq:          uint64(990 + i),
		})
	}
	engWin.handleManifest("devMac", &pb.SharedSpaceManifest{
		IsDelta:    true,
		Entries:    injected,
		ThroughSeq: uint64(990 + len(injected)),
	})

	// 通过 os.ReadDir 验证 WinPC 磁盘上绝不落盘非法文件（注：Windows 下 os.Lstat("CON.txt") 会命中 Win32 控制台设备而非普通文件）
	dirEntries, err := os.ReadDir(dirWin)
	if err != nil {
		t.Fatalf("ReadDir(dirWin) failed: %v", err)
	}
	onDisk := map[string]bool{}
	for _, de := range dirEntries {
		onDisk[strings.ToLower(de.Name())] = true
	}
	for _, bad := range []string{"CON.txt", "what?.md", "trailing-dot.", "trailing-space ", "report:2026.txt"} {
		if onDisk[strings.ToLower(bad)] {
			t.Fatalf("Windows peer must NOT materialize illegal filename %q", bad)
		}
	}

	// 验证 ListEntries 把它们标为 skipped_invalid_name（而非卡在 pending_sync），且 PendingRemoteCount == 0
	listResp, err := engWin.ListEntries("", "")
	if err != nil {
		t.Fatalf("ListEntries failed: %v", err)
	}
	foundSkipped := map[string]bool{}
	for _, it := range listResp.GetEntries() {
		if it.GetSyncStatus() == StatusSkippedInvalidName {
			foundSkipped[it.GetRelPath()] = true
		}
	}
	for _, bad := range []string{"CON.txt", "what?.md", "trailing-dot.", "trailing-space ", "report:2026.txt"} {
		if !foundSkipped[bad] {
			t.Fatalf("expected %q to appear as %s in ListEntries, got map=%v", bad, StatusSkippedInvalidName, foundSkipped)
		}
	}
	if pending := engWin.Status().GetPendingRemoteCount(); pending != 0 {
		t.Fatalf("skipped Windows-illegal files should not stick PendingRemoteCount, got %d", pending)
	}

	// 多次 reconcile 不得重复刷屏 skipped 日志
	evBefore, _ := engWin.ListEvents(200)
	engWin.reconcilePeer("devMac", false)
	engWin.reconcilePeer("devMac", false)
	evAfter, _ := engWin.ListEvents(200)
	if len(evAfter.GetEvents()) != len(evBefore.GetEvents()) {
		t.Fatalf("reconcilePeer should not spam duplicate skipped events: before=%d after=%d", len(evBefore.GetEvents()), len(evAfter.GetEvents()))
	}
}

// 4. Linux → Windows 大小写冲突端到端模拟（Report.md vs report.md 两份全保留、不覆盖、不重复建冲突）
func TestLinuxToWindowsCaseCollisionPreservesBothFiles(t *testing.T) {
	h := newAdvHarness(t)
	engLinux, dirLinux := h.addNode("devLinux", "Ubuntu", config.SharedSpaceModeRealtime)
	engWin, dirWin := h.addNode("devWin", "WinPC", config.SharedSpaceModeRealtime)
	engLinux.targetOS = "linux"
	engWin.targetOS = "windows"

	// 第一步：Linux 创建 Report.md，同步到 WinPC
	_ = os.WriteFile(filepath.Join(dirLinux, "Report.md"), []byte("UPPER-REPORT"), 0o644)
	engLinux.Start()
	defer engLinux.Close()
	engWin.Start()
	defer engWin.Close()

	waitUntil(t, 6*time.Second, "Report.md synced to WinPC", func() bool {
		b, err := os.ReadFile(filepath.Join(dirWin, "Report.md"))
		return err == nil && string(b) == "UPPER-REPORT"
	})

	// 第二步：模拟 Linux 上同时存在不同大小写的 report.md（在 macOS 大小写不敏感宿主盘上通过独立源目录模拟）
	// 在 Linux 节点写入 lower 内容并登记为 report.md，推送给 WinPC
	lowerData := []byte("LOWER-REPORT-FROM-LINUX")
	_ = os.WriteFile(filepath.Join(dirLinux, "report.md"), lowerData, 0o644)
	lowerSum, _ := hashFile(filepath.Join(dirLinux, "report.md"))
	lowerEntry := &LocalEntry{
		RelPath:      "report.md",
		ParentDir:    "",
		FoldPath:     "report.md",
		Kind:         "file",
		Size:         int64(len(lowerData)),
		MTimeUnix:    time.Now().Unix(),
		LocalMTimeNS: time.Now().UnixNano(),
		SHA256:       lowerSum,
		Version:      VersionVector{"devLinux": 1},
		LastDeviceID: "devLinux",
		LastModUnix:  time.Now().Unix(),
		LocalStatus:  StatusNormal,
	}
	_ = engLinux.store.UpsertLocal(lowerEntry)
	engLinux.broadcastLocalDelta([]*LocalEntry{lowerEntry}, "")

	// 验证 WinPC：原 Report.md 未被覆盖，同时拉取到了 report.conflict-Ubuntu-*.md 且内容为 LOWER-REPORT-FROM-LINUX
	waitUntil(t, 6*time.Second, "WinPC saves case-colliding file as conflict copy", func() bool {
		if engWin.Status().GetConflictCount() != 1 {
			return false
		}
		entries, _ := os.ReadDir(dirWin)
		for _, e := range entries {
			if strings.HasPrefix(e.Name(), "report.conflict-") {
				b, err := os.ReadFile(filepath.Join(dirWin, e.Name()))
				return err == nil && string(b) == "LOWER-REPORT-FROM-LINUX"
			}
		}
		return false
	})

	origBytes, err := os.ReadFile(filepath.Join(dirWin, "Report.md"))
	if err != nil || string(origBytes) != "UPPER-REPORT" {
		t.Fatalf("original Report.md was corrupted on case collision: %q err=%v", string(origBytes), err)
	}

	// 再次 reconcile 不得重复生成冲突条目
	engWin.reconcilePeer("devLinux", false)
	if got := engWin.Status().GetConflictCount(); got != 1 {
		t.Fatalf("expected exactly 1 case conflict, got %d", got)
	}
}

// 5. Windows Office/WPS 独占写锁退避（不阻塞其他文件）+ 监听到 ~$ 锁文件消失后立刻提前唤醒
func TestWindowsOfficeWriteLockRetryAndLockFileEarlyWakeup(t *testing.T) {
	h := newAdvHarness(t)
	engMac, dirMac := h.addNode("devMac", "MacBook", config.SharedSpaceModeRealtime)
	engWin, dirWin := h.addNode("devWin", "WinPC", config.SharedSpaceModeRealtime)
	engMac.targetOS = "darwin"
	engWin.targetOS = "windows"

	_ = os.WriteFile(filepath.Join(dirMac, "budget.xlsx"), []byte("v1-budget"), 0o644)
	engMac.Start()
	defer engMac.Close()
	engWin.Start()
	defer engWin.Close()

	waitUntil(t, 6*time.Second, "v1 budget synced to WinPC", func() bool {
		b, err := os.ReadFile(filepath.Join(dirWin, "budget.xlsx"))
		return err == nil && string(b) == "v1-budget"
	})

	// 模拟 Windows Excel 独占写锁占用 budget.xlsx
	var locked atomic.Bool
	locked.Store(true)
	engWin.mu.Lock()
	engWin.writeLockCheck = func(abs string) bool {
		return locked.Load() && strings.EqualFold(filepath.Base(abs), "budget.xlsx")
	}
	engWin.mu.Unlock()

	// Mac 同时更新 budget.xlsx 并新增独立文件 readme.txt
	_ = os.WriteFile(filepath.Join(dirMac, "budget.xlsx"), []byte("v2-budget-updated"), 0o644)
	_ = os.WriteFile(filepath.Join(dirMac, "readme.txt"), []byte("not-blocked"), 0o644)
	engMac.scanAndBroadcast(false)

	// 验证：readme.txt 立刻同步，完全不被被锁住的 budget.xlsx 阻塞
	waitUntil(t, 5*time.Second, "unblocked readme.txt synced while budget.xlsx is locked", func() bool {
		b, err := os.ReadFile(filepath.Join(dirWin, "readme.txt"))
		return err == nil && string(b) == "not-blocked"
	})
	// 验证：budget.xlsx 进入 locked_retry 状态，且磁盘仍保持 v1
	waitUntil(t, 5*time.Second, "budget.xlsx enters locked_retry", func() bool {
		le, err := engWin.store.GetLocal("budget.xlsx")
		return err == nil && le.LocalStatus == StatusLockedRetry
	})
	if b, _ := os.ReadFile(filepath.Join(dirWin, "budget.xlsx")); string(b) != "v1-budget" {
		t.Fatalf("locked file should remain v1 while locked, got %q", string(b))
	}

	// 模拟用户关闭 Excel：写锁释放 + Windows watcher 上报反斜杠路径的 ~$budget.xlsx 删除事件
	locked.Store(false)
	engWin.onWatchEvent(WatchEvent{
		AbsPath:  `C:\Users\WinPC\PasteFerry Shared\~$budget.xlsx`,
		IsRemove: true,
	})

	// 应无需等待 5 秒退避定时器，立刻被 ~$ 锁文件消失唤醒并完成 v2 落盘！
	waitUntil(t, 3*time.Second, "budget.xlsx woken up immediately on ~$ lock removal", func() bool {
		b, err := os.ReadFile(filepath.Join(dirWin, "budget.xlsx"))
		le, lErr := engWin.store.GetLocal("budget.xlsx")
		return err == nil && string(b) == "v2-budget-updated" && lErr == nil && le.LocalStatus == StatusNormal
	})
}

// 6. Edit-vs-Edit 并发冲突：验证 sourceRelPath 修复后双方都能完整拿到两份文件（零丢数据）
func TestEditVsEditConflictBothSidesKeepBothContents(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeManual)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeManual)

	_ = os.WriteFile(filepath.Join(dirA, "spec.txt"), []byte("baseline-v1"), 0o644)
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	engA.runExplicitSync()
	time.Sleep(100 * time.Millisecond)
	engB.runExplicitSync()
	waitUntil(t, 5*time.Second, "baseline spec.txt synced", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "spec.txt"))
		return err == nil && string(b) == "baseline-v1"
	})

	// 断网两边各改不同内容
	h.setLink("devA", "devB", false, false, false)
	_ = os.WriteFile(filepath.Join(dirA, "spec.txt"), []byte("content-from-MacA"), 0o644)
	_ = os.WriteFile(filepath.Join(dirB, "spec.txt"), []byte("content-from-WinB"), 0o644)
	engA.scanAndBroadcast(false)
	engB.scanAndBroadcast(false)

	// 重连后同步
	h.setLink("devA", "devB", true, false, false)
	engA.runExplicitSync()
	engB.runExplicitSync()

	hasBothContents := func(dir string) bool {
		entries, err := os.ReadDir(dir)
		if err != nil {
			return false
		}
		var gotA, gotB bool
		for _, e := range entries {
			if e.IsDir() || !strings.HasPrefix(e.Name(), "spec") {
				continue
			}
			b, err := os.ReadFile(filepath.Join(dir, e.Name()))
			if err != nil {
				continue
			}
			if string(b) == "content-from-MacA" {
				gotA = true
			}
			if string(b) == "content-from-WinB" {
				gotB = true
			}
		}
		return gotA && gotB
	}

	waitUntil(t, 6*time.Second, "Node A keeps both conflicting versions", func() bool { return hasBothContents(dirA) })
	waitUntil(t, 6*time.Second, "Node B keeps both conflicting versions", func() bool { return hasBothContents(dirB) })
}

// 7. ImportPaths 防自我嵌套/祖先目录无限递归拷贝保护
func TestImportPathsRejectsSelfChildAndAncestor(t *testing.T) {
	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	_ = os.WriteFile(filepath.Join(dirA, "inside.txt"), []byte("already-inside"), 0o644)

	extDir := t.TempDir()
	extFile := filepath.Join(extDir, "external.txt")
	_ = os.WriteFile(extFile, []byte("from-outside"), 0o644)

	engA.Start()
	defer engA.Close()
	time.Sleep(150 * time.Millisecond)

	parentOfRoot := filepath.Dir(dirA)
	resp, err := engA.ImportPaths([]string{
		dirA,                              // 目录本身
		filepath.Join(dirA, "inside.txt"), // 目录内已有文件
		parentOfRoot,                      // 包含共享目录的祖先目录
		extFile,                           // 合法外部文件
	}, "", "overwrite")
	if err != nil {
		t.Fatalf("ImportPaths failed: %v", err)
	}
	if resp.GetImportedCount() != 1 {
		t.Fatalf("expected only 1 external file imported, got %d (skipped=%v)", resp.GetImportedCount(), resp.GetSkippedNames())
	}
	if len(resp.GetSkippedNames()) != 3 {
		t.Fatalf("expected 3 self/child/ancestor paths skipped, got %v", resp.GetSkippedNames())
	}
	b, err := os.ReadFile(filepath.Join(dirA, "external.txt"))
	if err != nil || string(b) != "from-outside" {
		t.Fatalf("expected external.txt copied cleanly, got %q err=%v", string(b), err)
	}
}

// 8. macOS 系统隐藏文件（.DS_Store / .localized / ._* / .AppleDouble 等）既不同步，拖入导入时也不拷贝垃圾文件
func TestMacOSHiddenJunkFilteredOnSyncAndImport(t *testing.T) {
	for _, junk := range []string{
		".DS_Store",
		"sub/.DS_Store",
		"sub/.localized",
		"sub/._photo.jpg",
		".AppleDouble/meta",
		".DocumentRevisions-V100/x",
		".VolumeIcon.icns",
		".Spotlight-V100/idx",
		".Trashes/501",
		".fseventsd/00000001",
	} {
		if !ShouldIgnore(junk, false) {
			t.Fatalf("expected macOS system hidden path %q to be ignored", junk)
		}
	}
	// 开发者主动放的普通隐藏配置文件（如 .env / .gitignore）仍允许同步
	for _, keep := range []string{".env", ".gitignore", "config/.editorconfig"} {
		if ShouldIgnore(keep, false) {
			t.Fatalf("expected user dotfile %q NOT to be ignored", keep)
		}
	}

	h := newAdvHarness(t)
	engA, dirA := h.addNode("devA", "MacA", config.SharedSpaceModeRealtime)
	engB, dirB := h.addNode("devB", "WinB", config.SharedSpaceModeRealtime)
	engA.Start()
	defer engA.Close()
	engB.Start()
	defer engB.Close()

	// 准备一个外部文件夹，里面混有 macOS 隐藏垃圾与 node_modules，测试拖入导入是否自动过滤
	extRoot := t.TempDir()
	proj := filepath.Join(extRoot, "design-pack")
	_ = os.MkdirAll(filepath.Join(proj, "node_modules/pkg"), 0o755)
	_ = os.WriteFile(filepath.Join(proj, ".DS_Store"), []byte("finder-junk"), 0o644)
	_ = os.WriteFile(filepath.Join(proj, ".localized"), []byte(""), 0o644)
	_ = os.WriteFile(filepath.Join(proj, "._banner.png"), []byte("appledouble"), 0o644)
	_ = os.WriteFile(filepath.Join(proj, "node_modules/pkg/index.js"), []byte("huge"), 0o644)
	_ = os.WriteFile(filepath.Join(proj, "banner.png"), []byte("real-image"), 0o644)

	resp, err := engA.ImportPaths([]string{proj}, "", "overwrite")
	if err != nil || resp.GetImportedCount() != 1 {
		t.Fatalf("ImportPaths failed: resp=%+v err=%v", resp, err)
	}
	// 导入后的本地共享目录与对端目录都不应出现 .DS_Store / .localized / ._banner.png / node_modules
	for _, forbidden := range []string{
		"design-pack/.DS_Store",
		"design-pack/.localized",
		"design-pack/._banner.png",
		"design-pack/node_modules",
	} {
		if _, err := os.Lstat(filepath.Join(dirA, forbidden)); !os.IsNotExist(err) {
			t.Fatalf("imported folder should skip junk %q on local disk", forbidden)
		}
	}
	waitUntil(t, 6*time.Second, "clean banner.png synced to B", func() bool {
		b, err := os.ReadFile(filepath.Join(dirB, "design-pack/banner.png"))
		return err == nil && string(b) == "real-image"
	})
	if _, err := os.Lstat(filepath.Join(dirB, "design-pack/.DS_Store")); !os.IsNotExist(err) {
		t.Fatal(".DS_Store must never sync to peer")
	}
}
