//go:build android

package imagepreview

import "errors"

func init() {
	// Android 9+（本项目最低版本）的系统 ImageDecoder / Skia 原生支持 HEIF/HEIC 解码。
	native[".heic"] = true
	native[".heif"] = true
}

var converted = map[string]bool{}

func convert(string, string, int) error {
	return errors.New("不支持预览这种图片格式")
}
