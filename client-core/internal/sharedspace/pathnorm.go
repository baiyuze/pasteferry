// Package sharedspace 实现已配对电脑之间的共享空间实时/周期/手动双向同步，见 design/shared-space.md。
package sharedspace

import (
	"errors"
	"os"
	"path"
	"path/filepath"
	"runtime"
	"strings"
	"unicode/utf8"

	"golang.org/x/text/unicode/norm"
)

var (
	ErrInvalidPath     = errors.New("invalid_path")
	ErrForbiddenPath   = errors.New("forbidden_path")
	ErrRootUnavailable = errors.New("root_unavailable")
)

// NormalizeRelPath 将相对路径统一为 UTF-8 NFC、正斜杠分隔、无前导或尾随斜杠的形式。
// 严格拒绝路径穿越（..）、反斜杠、盘符、NUL 字符与绝对路径。
func NormalizeRelPath(rel string) (string, error) {
	if rel == "" {
		return "", ErrInvalidPath
	}
	if !utf8.ValidString(rel) || strings.ContainsRune(rel, 0) || strings.ContainsRune(rel, '\\') {
		return "", ErrInvalidPath
	}
	if strings.HasPrefix(rel, "/") || (len(rel) >= 2 && rel[1] == ':') {
		return "", ErrInvalidPath
	}
	nfc := norm.NFC.String(rel)
	cleaned := path.Clean(nfc)
	if cleaned == "." || cleaned == ".." || cleaned == "/" ||
		strings.HasPrefix(cleaned, "/") ||
		strings.HasPrefix(cleaned, "../") ||
		strings.Contains("/"+cleaned+"/", "/../") {
		return "", ErrInvalidPath
	}
	for _, seg := range strings.Split(cleaned, "/") {
		if seg == "" || seg == "." || seg == ".." {
			return "", ErrInvalidPath
		}
	}
	return cleaned, nil
}

// ParentDir 返回规范化相对路径的父目录；顶层条目返回 ""。
func ParentDir(rel string) string {
	dir := path.Dir(rel)
	if dir == "." || dir == "/" {
		return ""
	}
	return dir
}

// FoldPath 返回用于大小写冲突检测的小写折叠路径。
func FoldPath(rel string) string {
	return strings.ToLower(rel)
}

// stripWindowsExtendedPrefix 剥离 Windows 长路径前缀（\\?\C:\...、\\?\UNC\server\share\...、\\.\C:\...）。
func stripWindowsExtendedPrefix(p string) string {
	switch {
	case strings.HasPrefix(p, `\\?\UNC\`):
		return `\\` + strings.TrimPrefix(p, `\\?\UNC\`)
	case strings.HasPrefix(p, `\\?\unc\`):
		return `\\` + strings.TrimPrefix(p, `\\?\unc\`)
	case strings.HasPrefix(p, `\\?\`):
		return strings.TrimPrefix(p, `\\?\`)
	case strings.HasPrefix(p, `\\.\`):
		return strings.TrimPrefix(p, `\\.\`)
	default:
		return p
	}
}

// cleanWindowsSlash 将 Windows 路径（支持反斜杠、盘符、UNC、\\?\ 长路径前缀）规范为 '/' 分隔的清洗路径。
func cleanWindowsSlash(p string) string {
	p = stripWindowsExtendedPrefix(strings.TrimSpace(p))
	p = strings.ReplaceAll(p, `\`, "/")
	if strings.HasPrefix(p, "//") {
		rest := path.Clean("/" + strings.TrimLeft(p, "/"))
		return "/" + rest
	}
	if len(p) >= 2 && p[1] == ':' {
		drive := strings.ToUpper(p[:2])
		rest := p[2:]
		if rest == "" || rest == "/" {
			return drive + "/"
		}
		cleaned := path.Clean("/" + rest)
		return drive + cleaned
	}
	return path.Clean(p)
}

// RelFromLocal 将共享根目录下的本地绝对路径转为规范化相对路径。
func RelFromLocal(root, abs string) (string, error) {
	return RelFromLocalForOS(runtime.GOOS, root, abs)
}

// RelFromLocalForOS 按指定操作系统规则将本地绝对路径转为规范化 POSIX 相对路径（便于在非 Windows 平台模拟测试 Windows 路径）。
func RelFromLocalForOS(goos, root, abs string) (string, error) {
	if goos == "windows" {
		r := cleanWindowsSlash(root)
		a := cleanWindowsSlash(abs)
		if r == "" || a == "" {
			return "", ErrInvalidPath
		}
		prefix := r
		if !strings.HasSuffix(prefix, "/") {
			prefix += "/"
		}
		if len(a) <= len(prefix) || !strings.EqualFold(a[:len(prefix)], prefix) {
			return "", ErrInvalidPath
		}
		// 严格保留相对路径部分原有的大小写，仅盘符与根目录前缀不区分大小写
		rel := a[len(prefix):]
		return NormalizeRelPath(rel)
	}
	rel, err := filepath.Rel(root, abs)
	if err != nil {
		return "", err
	}
	if rel == "." {
		return "", ErrInvalidPath
	}
	slash := filepath.ToSlash(rel)
	return NormalizeRelPath(slash)
}

// SafeJoin 将规范化相对路径拼接到 root 下，确保结果严格位于 root 内。
func SafeJoin(root, rel string) (string, error) {
	normRel, err := NormalizeRelPath(rel)
	if err != nil {
		return "", err
	}
	rootClean := filepath.Clean(root)
	joined := filepath.Join(rootClean, filepath.FromSlash(normRel))
	sep := string(filepath.Separator)
	prefix := rootClean
	if !strings.HasSuffix(prefix, sep) {
		prefix += sep
	}
	if joined == rootClean || !strings.HasPrefix(joined, prefix) {
		return "", ErrForbiddenPath
	}
	return joined, nil
}

// ResolveDiskPath 将 NFC 规范化相对路径解析为本地磁盘实际存在的绝对路径。
// 先走零开销 SafeJoin + os.Lstat 快路径；在 Linux ext4 等不自动归一化 NFD/NFC 的文件系统上，
// 若 NFC 路径不存在且该路径含可分解组合字符，回退按 NFC 等价逐段匹配磁盘真实文件名。
func ResolveDiskPath(root, rel string) (string, os.FileInfo, error) {
	abs, err := SafeJoin(root, rel)
	if err != nil {
		return "", nil, err
	}
	fi, statErr := os.Lstat(abs)
	if statErr == nil || !os.IsNotExist(statErr) {
		return abs, fi, statErr
	}
	nfd := norm.NFD.String(rel)
	if nfd == rel {
		return abs, nil, statErr
	}
	// 先尝试整体 NFD 路径
	if nfdAbs := filepath.Join(filepath.Clean(root), filepath.FromSlash(nfd)); strings.HasPrefix(nfdAbs, filepath.Clean(root)+string(filepath.Separator)) {
		if fi2, err2 := os.Lstat(nfdAbs); err2 == nil {
			return nfdAbs, fi2, nil
		}
	}
	// 回退逐段按 NFC 等价匹配目录项（处理混合 NFC/NFD 嵌套目录）
	cur := filepath.Clean(root)
	segs := strings.Split(rel, "/")
	for _, seg := range segs {
		entries, rErr := os.ReadDir(cur)
		if rErr != nil {
			return abs, nil, statErr
		}
		matched := ""
		for _, de := range entries {
			if norm.NFC.String(de.Name()) == seg {
				matched = de.Name()
				break
			}
		}
		if matched == "" {
			return abs, nil, statErr
		}
		cur = filepath.Join(cur, matched)
	}
	fi3, err3 := os.Lstat(cur)
	if err3 != nil {
		return abs, nil, statErr
	}
	return cur, fi3, nil
}

// SafeJoinWindows 使用 Windows 反斜杠语义拼接并校验防穿越（用于在任意 OS 上模拟测试 Windows 路径落盘）。
func SafeJoinWindows(root, rel string) (string, error) {
	normRel, err := NormalizeRelPath(rel)
	if err != nil {
		return "", err
	}
	r := cleanWindowsSlash(root)
	if r == "" || r == "." {
		return "", ErrForbiddenPath
	}
	prefix := r
	if !strings.HasSuffix(prefix, "/") {
		prefix += "/"
	}
	joined := prefix + normRel
	if joined == r || !strings.EqualFold(joined[:len(prefix)], prefix) {
		return "", ErrForbiddenPath
	}
	return strings.ReplaceAll(joined, "/", `\`), nil
}

var windowsReservedNames = map[string]bool{
	"CON": true, "PRN": true, "AUX": true, "NUL": true,
	"COM1": true, "COM2": true, "COM3": true, "COM4": true, "COM5": true,
	"COM6": true, "COM7": true, "COM8": true, "COM9": true,
	"LPT1": true, "LPT2": true, "LPT3": true, "LPT4": true, "LPT5": true,
	"LPT6": true, "LPT7": true, "LPT8": true, "LPT9": true,
}

// ValidateWindowsPath 检查相对路径的每一段是否能在 Windows 文件系统上合法落盘。
func ValidateWindowsPath(rel string) (bool, string) {
	for _, seg := range strings.Split(rel, "/") {
		if seg == "" {
			return false, "empty_segment"
		}
		if len(seg) > 255 {
			return false, "segment_too_long"
		}
		if strings.HasSuffix(seg, " ") || strings.HasSuffix(seg, ".") {
			return false, "trailing_space_or_dot"
		}
		for _, r := range seg {
			if r < 0x20 {
				return false, "control_char"
			}
			switch r {
			case '<', '>', ':', '"', '/', '\\', '|', '?', '*':
				return false, "illegal_char"
			}
		}
		base := seg
		if dot := strings.IndexByte(seg, '.'); dot >= 0 {
			base = seg[:dot]
		}
		base = strings.TrimRight(base, " ")
		if windowsReservedNames[strings.ToUpper(base)] {
			return false, "reserved_name"
		}
	}
	return true, ""
}
