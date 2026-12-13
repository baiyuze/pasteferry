package sharedspace

import (
	"path"
	"strings"
)

const (
	// SpaceIDFile 是根目录内标识正确挂载卷的隐藏文件，永远不同步给对端。
	SpaceIDFile = ".pasteferry-space-id"
	// ProbeFile 是选目录测试写权限的临时探针文件。
	ProbeFile = ".pasteferry-probe"
	// TempFilePrefix 是跨盘原子替换时在目标目录使用的隐藏临时前缀。
	TempFilePrefix = ".pasteferry-tmp-"
)

var ignoredExactNames = map[string]bool{
	".ds_store":                  true,
	".localized":                 true,
	".appledouble":               true,
	".spotlight-v100":            true,
	".trashes":                   true,
	".fseventsd":                 true,
	".temporaryitems":            true,
	".documentrevisions-v100":    true,
	".volumeicon.icns":           true,
	".pkinstallsandboxmanager":   true,
	"icon\r":                     true,
	"thumbs.db":                  true,
	"ehthumbs.db":                true,
	"desktop.ini":                true,
	"$recycle.bin":               true,
	"system volume information":  true,
	SpaceIDFile:                  true,
	ProbeFile:                    true,
	".stfolder":                  true,
}

var ignoredDirs = map[string]bool{
	".git":         true,
	".svn":         true,
	".hg":          true,
	"node_modules": true,
	".venv":        true,
	"__pycache__":  true,
	".next":        true,
	".nuxt":        true,
	".idea":        true,
}

var ignoredExts = map[string]bool{
	".tmp":        true,
	".temp":       true,
	".part":       true,
	".crdownload": true,
	".download":   true,
	".swp":        true,
	".swo":        true,
	".wal":        true,
	".shm":        true,
	".journal":    true,
	".lock":       true,
	".icloud":     true,
}

// ShouldIgnore 判断规范化后的相对路径是否命中 V1 内置忽略清单。
// 任意父目录命中忽略规则时，其所有子项也一并忽略。
func ShouldIgnore(rel string, isDir bool) bool {
	if rel == "" {
		return true
	}
	segs := strings.Split(rel, "/")
	for i, seg := range segs {
		segIsDir := isDir || i < len(segs)-1
		if ignoreSegment(seg, segIsDir) {
			return true
		}
	}
	return false
}

func ignoreSegment(name string, isDir bool) bool {
	if name == "" {
		return true
	}
	lower := strings.ToLower(name)
	if ignoredExactNames[lower] {
		return true
	}
	if strings.HasPrefix(lower, TempFilePrefix) {
		return true
	}
	if strings.HasPrefix(name, "._") || strings.HasPrefix(name, "~$") {
		return true
	}
	if strings.HasPrefix(name, "~WRL") && strings.HasSuffix(lower, ".tmp") {
		return true
	}
	if strings.HasPrefix(name, ".~lock.") && strings.HasSuffix(name, "#") {
		return true
	}
	if strings.HasPrefix(name, "#") && strings.HasSuffix(name, "#") && len(name) > 2 {
		return true
	}
	if strings.HasSuffix(name, "~") {
		return true
	}
	if isDir && ignoredDirs[lower] {
		return true
	}
	ext := strings.ToLower(path.Ext(name))
	if ignoredExts[ext] {
		return true
	}
	return false
}

// IsOfficeLockFile 判断文件名是否为 Office/WPS 生成的 ~$ 锁文件。
// 监听到它消失时，可提前唤醒对应的 locked_retry 队列。
func IsOfficeLockFile(base string) bool {
	return strings.HasPrefix(base, "~$") && len(base) > 2
}
