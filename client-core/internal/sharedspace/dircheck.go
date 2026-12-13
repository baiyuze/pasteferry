package sharedspace

import (
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"runtime"
	"strings"

	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

// ValidateDir 校验候选共享目录的合法性、权限、云盘套娃、可移动盘与已有内容统计。
// 若目录已存在，在用户看着屏幕时立刻做一次 .pasteferry-probe 写删探针（触发 macOS TCC 弹窗）。
func ValidateDir(rawPath, receiveDir, dataDir string) *pb.ValidateSharedSpaceDirResponse {
	resp := &pb.ValidateSharedSpaceDirResponse{}
	p := strings.TrimSpace(rawPath)
	if p == "" {
		resp.ErrorCode = "forbidden_path"
		resp.ErrorMessage = "路径不能为空"
		return resp
	}
	abs, err := filepath.Abs(p)
	if err != nil {
		resp.ErrorCode = "forbidden_path"
		resp.ErrorMessage = err.Error()
		return resp
	}
	abs = filepath.Clean(abs)
	resp.ResolvedPath = abs

	if isForbiddenDir(abs, dataDir) {
		resp.ErrorCode = "forbidden_path"
		resp.ErrorMessage = "不能选择系统目录、主目录根目录或隔空贴数据目录"
		return resp
	}
	if receiveDir != "" {
		if rAbs, err := filepath.Abs(receiveDir); err == nil {
			rAbs = filepath.Clean(rAbs)
			if sameOrNested(abs, rAbs) {
				resp.ErrorCode = "same_as_receive_dir"
				resp.ErrorMessage = "不能与「隔空传送」保存目录相同或嵌套"
				return resp
			}
		}
	}

	if cloudName := detectCloudDrive(abs); cloudName != "" {
		resp.CloudDriveWarning = true
		resp.CloudDriveName = cloudName
	}
	resp.StandardFolderWarning = isStandardHomeSubdir(abs)

	info, err := os.Stat(abs)
	if err != nil {
		if os.IsNotExist(err) {
			resp.Exists = false
			// 检查父目录是否可写
			parent := filepath.Dir(abs)
			if pInfo, pErr := os.Stat(parent); pErr != nil || !pInfo.IsDir() {
				resp.ErrorCode = "permission_denied"
				resp.ErrorMessage = "上级目录不存在或不可访问"
				return resp
			}
			if free, fErr := freeSpace(parent); fErr == nil {
				resp.FreeBytes = free
			}
			resp.RemovableWarning = isRemovableOrNetwork(parent)
			resp.Ok = true
			return resp
		}
		resp.ErrorCode = "permission_denied"
		resp.ErrorMessage = err.Error()
		return resp
	}
	if !info.IsDir() {
		resp.ErrorCode = "not_a_dir"
		resp.ErrorMessage = "所选路径不是文件夹"
		return resp
	}
	resp.Exists = true
	resp.RemovableWarning = isRemovableOrNetwork(abs)
	if free, fErr := freeSpace(abs); fErr == nil {
		resp.FreeBytes = free
	}

	// 写删探针：立刻验证写权限并在 macOS 上触发 TCC 授权弹窗
	probe := filepath.Join(abs, ProbeFile)
	if err := os.WriteFile(probe, []byte("probe"), 0o600); err != nil {
		resp.ErrorCode = "permission_denied"
		resp.ErrorMessage = fmt.Sprintf("目录不可写: %v", err)
		return resp
	}
	_ = os.Remove(probe)

	// 统计现有文件数与总大小（上限 6000 快速封顶避免卡住 UI）
	var count int32
	var total int64
	_ = filepath.WalkDir(abs, func(cur string, d fs.DirEntry, walkErr error) error {
		if walkErr != nil || cur == abs {
			return nil
		}
		rel, rErr := RelFromLocal(abs, cur)
		if rErr != nil || ShouldIgnore(rel, d.IsDir()) {
			if d.IsDir() {
				return fs.SkipDir
			}
			return nil
		}
		if d.Type()&os.ModeSymlink != 0 {
			return nil
		}
		if !d.IsDir() {
			count++
			if fi, sErr := d.Info(); sErr == nil {
				total += fi.Size()
			}
			if count >= 6000 {
				return fs.SkipAll
			}
		}
		return nil
	})
	resp.ExistingFiles = count
	resp.ExistingBytes = total
	resp.NonEmpty = count > 0
	resp.Ok = true
	return resp
}

func isForbiddenDir(abs, dataDir string) bool {
	home, _ := os.UserHomeDir()
	dAbs := ""
	if dataDir != "" {
		if a, err := filepath.Abs(dataDir); err == nil {
			dAbs = filepath.Clean(a)
		}
	}
	return isForbiddenDirForOS(runtime.GOOS, abs, dAbs, home)
}

func isForbiddenDirForOS(goos, abs, dataDir, home string) bool {
	if goos == "windows" {
		norm := cleanWindowsSlash(abs)
		lower := strings.ToLower(norm)
		// 拦截盘符根目录（如 C:\）与 UNC 共享根（如 \\server\share）
		if len(lower) == 3 && lower[1] == ':' && lower[2] == '/' {
			return true
		}
		if strings.HasPrefix(lower, "//") {
			parts := strings.Split(strings.TrimPrefix(lower, "//"), "/")
			if len(parts) <= 2 {
				return true
			}
		}
		if home != "" && strings.EqualFold(cleanWindowsSlash(home), norm) {
			return true
		}
		if dataDir != "" && sameOrNestedForOS("windows", abs, dataDir) {
			return true
		}
		// 仅拦截卷根目录下的系统目录（如 C:\Windows），不误伤 D:\MyDocs\Windows
		if len(lower) >= 3 && lower[1] == ':' && lower[2] == '/' {
			sub := lower[2:] // 以 '/' 开头，例如 "/windows/system32"
			for _, p := range []string{
				"/windows",
				"/program files",
				"/program files (x86)",
				"/programdata",
				"/$recycle.bin",
				"/system volume information",
			} {
				if sub == p || strings.HasPrefix(sub, p+"/") {
					return true
				}
			}
		}
		return false
	}

	if abs == "/" || abs == string(filepath.Separator) {
		return true
	}
	if home != "" {
		if goos == "darwin" {
			if strings.EqualFold(filepath.Clean(home), abs) {
				return true
			}
		} else if filepath.Clean(home) == abs {
			return true
		}
	}
	if dataDir != "" && sameOrNestedForOS(goos, abs, dataDir) {
		return true
	}
	lower := strings.ToLower(abs)
	switch goos {
	case "darwin":
		for _, p := range []string{"/system", "/library", "/applications", "/usr", "/bin", "/sbin", "/etc", "/private/etc", "/private/var/db", "/private/var/root"} {
			if lower == p || strings.HasPrefix(lower, p+"/") {
				return true
			}
		}
	default:
		for _, p := range []string{"/etc", "/usr", "/bin", "/sbin", "/lib", "/proc", "/sys", "/dev", "/boot"} {
			if lower == p || strings.HasPrefix(lower, p+"/") {
				return true
			}
		}
	}
	return false
}

func isStandardHomeSubdir(abs string) bool {
	home, err := os.UserHomeDir()
	if err != nil || home == "" {
		return false
	}
	for _, sub := range []string{"Desktop", "Documents", "Downloads"} {
		if strings.EqualFold(filepath.Join(home, sub), abs) {
			return true
		}
	}
	return false
}

func detectCloudDrive(abs string) string {
	return detectCloudDriveForOS(runtime.GOOS, abs)
}

func detectCloudDriveForOS(goos, abs string) string {
	normalized := strings.ReplaceAll(abs, `\`, "/")
	if goos == "windows" {
		normalized = cleanWindowsSlash(abs)
	}
	lower := strings.ToLower(normalized)
	checks := []struct {
		needle string
		label  string
	}{
		{"/library/mobile documents", "iCloud Drive"},
		{"/library/cloudstorage/icloud", "iCloud Drive"},
		{"/library/cloudstorage/onedrive", "OneDrive"},
		{"/library/cloudstorage/dropbox", "Dropbox"},
		{"/library/cloudstorage/googledrive", "Google Drive"},
		{"/iclouddrive", "iCloud Drive"},
		{"/onedrive", "OneDrive"},
		{"/dropbox", "Dropbox"},
		{"/google drive", "Google Drive"},
		{"/nutstore", "坚果云"},
		{"/坚果云", "坚果云"},
		{"/baidunetdisk", "百度网盘"},
	}
	for _, c := range checks {
		if strings.Contains(lower, c.needle) {
			return c.label
		}
	}
	if _, err := os.Stat(filepath.Join(abs, ".stfolder")); err == nil {
		return "Syncthing"
	}
	return ""
}

func sameOrNested(a, b string) bool {
	return sameOrNestedForOS(runtime.GOOS, a, b)
}

func sameOrNestedForOS(goos, a, b string) bool {
	if goos == "windows" {
		na := strings.ToLower(cleanWindowsSlash(a))
		nb := strings.ToLower(cleanWindowsSlash(b))
		pa := na
		if !strings.HasSuffix(pa, "/") {
			pa += "/"
		}
		pb := nb
		if !strings.HasSuffix(pb, "/") {
			pb += "/"
		}
		return na == nb || strings.HasPrefix(na, pb) || strings.HasPrefix(nb, pa)
	}
	a = filepath.Clean(a)
	b = filepath.Clean(b)
	sep := string(filepath.Separator)
	if goos == "darwin" {
		la, lb := strings.ToLower(a), strings.ToLower(b)
		return la == lb || strings.HasPrefix(la, lb+sep) || strings.HasPrefix(lb, la+sep)
	}
	return a == b || strings.HasPrefix(a, b+sep) || strings.HasPrefix(b, a+sep)
}
