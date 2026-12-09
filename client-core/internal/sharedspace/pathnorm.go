// Package sharedspace 实现已配对电脑之间的共享空间实时/周期/手动双向同步，见 design/shared-space.md。
package sharedspace

import (
	"errors"
	"path"
	"path/filepath"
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

// RelFromLocal 将共享根目录下的本地绝对路径转为规范化相对路径。
func RelFromLocal(root, abs string) (string, error) {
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
	if joined == rootClean || !strings.HasPrefix(joined, rootClean+string(filepath.Separator)) {
		return "", ErrForbiddenPath
	}
	return joined, nil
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
		if windowsReservedNames[strings.ToUpper(base)] {
			return false, "reserved_name"
		}
	}
	return true, ""
}
