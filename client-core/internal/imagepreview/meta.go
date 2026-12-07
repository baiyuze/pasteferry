package imagepreview

import (
	"encoding/binary"
	"image"
	_ "image/gif"
	_ "image/jpeg"
	_ "image/png"
	"io"
	"os"
	"path/filepath"
	"strings"
)

// Meta 是图片的文件头元信息（不解码整张图像）。
type Meta struct {
	Width  int
	Height int
	Format string
}

// ProbeMeta 仅读取图片文件头获取分辨率与格式。
// 支持 PNG、JPEG、GIF（标准库）、WebP、BMP（轻量纯 Go 头解析），以及可转换格式（如 Mac 上的 HEIC/TIFF）。
func ProbeMeta(path string) (Meta, bool) {
	if path == "" {
		return Meta{}, false
	}
	ext := strings.TrimPrefix(strings.ToLower(filepath.Ext(path)), ".")
	if ext == "jpg" {
		ext = "jpeg"
	}
	if ext == "tif" {
		ext = "tiff"
	}

	if m, ok := probeDirect(path); ok {
		if m.Format == "" {
			m.Format = ext
		}
		return m, true
	}

	// 可由平台转换的格式（如 Mac 上的 HEIC / TIFF）：读取转换后的预览图尺寸，但保留原始格式名
	if converted["."+ext] || converted[strings.ToLower(filepath.Ext(path))] {
		prepared, err := Prepare(path)
		if err == nil && prepared != "" && prepared != path {
			if m, ok := probeDirect(prepared); ok {
				if ext != "" {
					m.Format = ext
				}
				return m, true
			}
		}
	}
	return Meta{}, false
}

func probeDirect(path string) (Meta, bool) {
	f, err := os.Open(path)
	if err != nil {
		return Meta{}, false
	}
	defer f.Close()

	var hdr [64]byte
	n, _ := io.ReadFull(f, hdr[:])
	head := hdr[:n]

	if w, h, ok := probeBMP(head); ok {
		return Meta{Width: w, Height: h, Format: "bmp"}, true
	}
	if w, h, ok := probeWebP(head); ok {
		return Meta{Width: w, Height: h, Format: "webp"}, true
	}

	if _, err := f.Seek(0, io.SeekStart); err != nil {
		return Meta{}, false
	}
	cfg, format, err := image.DecodeConfig(f)
	if err != nil || cfg.Width <= 0 || cfg.Height <= 0 {
		return Meta{}, false
	}
	return Meta{Width: cfg.Width, Height: cfg.Height, Format: format}, true
}

func probeBMP(b []byte) (int, int, bool) {
	if len(b) < 26 || b[0] != 'B' || b[1] != 'M' {
		return 0, 0, false
	}
	dibSize := binary.LittleEndian.Uint32(b[14:18])
	if dibSize == 12 {
		w := int(binary.LittleEndian.Uint16(b[18:20]))
		h := int(binary.LittleEndian.Uint16(b[20:22]))
		return w, h, w > 0 && h > 0
	}
	if dibSize >= 40 {
		w := int(int32(binary.LittleEndian.Uint32(b[18:22])))
		h := int(int32(binary.LittleEndian.Uint32(b[22:26])))
		if h < 0 {
			h = -h
		}
		return w, h, w > 0 && h > 0
	}
	return 0, 0, false
}

func probeWebP(b []byte) (int, int, bool) {
	if len(b) < 30 || string(b[0:4]) != "RIFF" || string(b[8:12]) != "WEBP" {
		return 0, 0, false
	}
	chunk := string(b[12:16])
	switch chunk {
	case "VP8X":
		if len(b) < 30 {
			return 0, 0, false
		}
		w := 1 + int(b[24]) | (int(b[25]) << 8) | (int(b[26]) << 16)
		h := 1 + int(b[27]) | (int(b[28]) << 8) | (int(b[29]) << 16)
		return w, h, w > 0 && h > 0
	case "VP8 ":
		if len(b) < 30 || b[23] != 0x9d || b[24] != 0x01 || b[25] != 0x2a {
			return 0, 0, false
		}
		w := int(binary.LittleEndian.Uint16(b[26:28]) & 0x3fff)
		h := int(binary.LittleEndian.Uint16(b[28:30]) & 0x3fff)
		return w, h, w > 0 && h > 0
	case "VP8L":
		if len(b) < 25 || b[20] != 0x2f {
			return 0, 0, false
		}
		bits := binary.LittleEndian.Uint32(b[21:25])
		w := int(bits&0x3fff) + 1
		h := int((bits>>14)&0x3fff) + 1
		return w, h, w > 0 && h > 0
	}
	return 0, 0, false
}
