package sync

import (
	"bytes"
	"crypto/sha256"
	"fmt"
	"image"
	"image/color"
	_ "image/png" // 剪贴板图片在各平台读出来都是 PNG
	"os"
	"slices"
	"strings"
	"sync"

	"github.com/baiyuze/pasteferry/client-core/internal/clipboard"
)

// clipboardState 记着本机剪贴板上现在是什么内容（就引擎所知）：最近一次本机复制，或最近一次写进去的内容。
//
// 剪贴板变了不等于用户复制了新东西：
//   - 同一次复制会让剪贴板变好几次（PowerShell 的 Set-Clipboard、先放 OLE 数据对象再 OleFlushClipboard 的程序）；
//   - 复制的程序退出后，系统或剪贴板管理器会把同样的内容重新放回剪贴板，常常只留下文字或图片一种格式：
//     GNOME（Mutter）自带这个行为，KDE 的 Klipper 和各种剪贴板管理器也会；
//   - 写进来的对端内容，又被剪贴板管理器、远程桌面或虚拟机的剪贴板共享重新放了一遍。
//
// 这些都不是新的复制。当成新复制的话会多记一条，还会把旧内容再发给对端、覆盖对端的剪贴板；
// 对端那边也有这样的程序时，两台设备之间就来回发个不停。
//
// 不按时间算：程序可能复制完几个小时才退出。剪贴板换成别的内容后（包括没读的敏感内容），
// 再复制原来的内容就是一次新的复制。
type clipboardState struct {
	mu  sync.Mutex
	cur knownContent
}

type knownContent struct {
	known bool
	sum   [32]byte
	kind  clipboard.Kind
	// text 是内容的纯文字形式：文字本身、网页的纯文字、文件路径（一行一个）。
	// 程序退出后剪贴板常常只剩这一种格式，据此认出它
	text string
	// files 是文件类内容的路径列表，用于识别指向同一磁盘文件的路径别名（如 /tmp 与 /private/tmp）
	files []string
	// 图片：同一张图被剪贴板管理器重新编码、或从位图转成 PNG 后字节不同，按像素认出它。
	// 像素摘要用到时才算，算完就不再留着图片数据
	image      []byte
	imageSize  image.Point
	pixels     [32]byte
	pixelsDone bool
	pixelsOK   bool
}

// maxComparePixels 是按像素比较的图片大小上限（约 5K 屏幕截图）。再大就只按字节比较
const maxComparePixels = 5120 * 3200

// claim 判断 c 是不是剪贴板上已有的内容。不是就把它记为当前内容，返回 true：这是一次新复制。
// 判断与记录在同一把锁里：剪贴板变化在各自的 goroutine 里处理，同一次复制的几次通知可能同时到。
func (s *clipboardState) claim(c clipboard.Content) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.cur.matches(c) {
		return false
	}
	s.cur = newKnownContent(c)
	return true
}

// set 记下刚写进剪贴板的内容。
func (s *clipboardState) set(c clipboard.Content) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.cur = newKnownContent(c)
}

// holds 判断 c 是不是剪贴板上现在的内容，不改变记录。
func (s *clipboardState) holds(c clipboard.Content) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.cur.matches(c)
}

// forget 在剪贴板换成了没读到的内容（敏感内容、关掉同步的类型、读取失败）时调用。
func (s *clipboardState) forget() {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.cur = knownContent{}
}

func newKnownContent(c clipboard.Content) knownContent {
	k := knownContent{known: true, sum: contentDigest(c), kind: c.Kind, text: plainForm(c)}
	if c.Kind == clipboard.KindFile {
		k.files = slices.Clone(c.Files)
	}
	if c.Kind == clipboard.KindImage {
		if cfg, _, err := image.DecodeConfig(bytes.NewReader(c.Image)); err == nil {
			k.image, k.imageSize = c.Image, image.Pt(cfg.Width, cfg.Height)
		}
	}
	return k
}

// matches 判断 c 是不是这份内容。调用方持有 clipboardState 的锁。
func (s *knownContent) matches(c clipboard.Content) bool {
	if !s.known {
		return false
	}
	if contentDigest(c) == s.sum {
		return true
	}
	switch {
	case c.Kind == clipboard.KindText && s.kind != clipboard.KindText:
		// 网页、文件被放回剪贴板时只剩下文字
		t := normalizeText(c.Text)
		return t != "" && t == normalizeText(s.text)
	case c.Kind == clipboard.KindImage && s.kind == clipboard.KindImage:
		return s.samePixels(c.Image)
	case c.Kind == clipboard.KindFile && s.kind == clipboard.KindFile:
		return s.sameFiles(c.Files)
	}
	return false
}

// sameFiles 判断两组路径是否逐一指向磁盘上的同一文件（如 macOS 上 /var 与 /private/var 别名）。
func (s *knownContent) sameFiles(paths []string) bool {
	if len(paths) == 0 || len(paths) != len(s.files) {
		return false
	}
	for i := range paths {
		if paths[i] == s.files[i] {
			continue
		}
		a, errA := os.Stat(s.files[i])
		b, errB := os.Stat(paths[i])
		if errA != nil || errB != nil || !os.SameFile(a, b) {
			return false
		}
	}
	return true
}

func (s *knownContent) samePixels(data []byte) bool {
	if s.imageSize == (image.Point{}) {
		return false
	}
	cfg, _, err := image.DecodeConfig(bytes.NewReader(data))
	if err != nil || image.Pt(cfg.Width, cfg.Height) != s.imageSize {
		return false // 尺寸不同一定不是同一张图：多数情况到这里就有结论，不用解码
	}
	if !s.pixelsDone {
		s.pixels, s.pixelsOK = pixelDigest(s.image)
		s.pixelsDone, s.image = true, nil
	}
	if !s.pixelsOK {
		return false
	}
	sum, ok := pixelDigest(data)
	return ok && sum == s.pixels
}

// pixelDigest 是图片像素的摘要，与编码方式无关。图片太大或解不开时 ok 为 false。
func pixelDigest(data []byte) (sum [32]byte, ok bool) {
	cfg, _, err := image.DecodeConfig(bytes.NewReader(data))
	if err != nil || cfg.Width*cfg.Height > maxComparePixels {
		return sum, false
	}
	img, _, err := image.Decode(bytes.NewReader(data))
	if err != nil {
		return sum, false
	}
	b := img.Bounds()
	h := sha256.New()
	fmt.Fprintf(h, "%dx%d\x00", b.Dx(), b.Dy())
	row := make([]byte, 4*b.Dx())
	for y := b.Min.Y; y < b.Max.Y; y++ {
		switch m := img.(type) {
		case *image.NRGBA:
			copy(row, m.Pix[m.PixOffset(b.Min.X, y):])
		case *image.RGBA:
			// PNG 不透明时解出 RGBA，带透明度时解出 NRGBA：统一成不预乘的形式再比
			copy(row, m.Pix[m.PixOffset(b.Min.X, y):])
			for i := 0; i < len(row); i += 4 {
				if a := row[i+3]; a != 0xff && a != 0 {
					c := color.NRGBAModel.Convert(color.RGBA{row[i], row[i+1], row[i+2], a}).(color.NRGBA)
					row[i], row[i+1], row[i+2] = c.R, c.G, c.B
				}
			}
		default:
			for x := 0; x < b.Dx(); x++ {
				c := color.NRGBAModel.Convert(img.At(b.Min.X+x, y)).(color.NRGBA)
				row[4*x], row[4*x+1], row[4*x+2], row[4*x+3] = c.R, c.G, c.B, c.A
			}
		}
		for i := 0; i < len(row); i += 4 {
			if row[i+3] == 0 {
				row[i], row[i+1], row[i+2] = 0, 0, 0 // 全透明的像素颜色没有意义
			}
		}
		h.Write(row)
	}
	return [32]byte(h.Sum(nil)), true
}

// plainForm 是内容的纯文字形式。
func plainForm(c clipboard.Content) string {
	switch c.Kind {
	case clipboard.KindText, clipboard.KindHTML:
		return c.Text
	case clipboard.KindFile:
		return strings.Join(c.Files, "\n")
	}
	return ""
}

func normalizeText(s string) string {
	return strings.TrimSpace(strings.ReplaceAll(s, "\r\n", "\n"))
}

func contentDigest(c clipboard.Content) [32]byte {
	h := sha256.New()
	fmt.Fprintf(h, "%d\x00%d:%s\x00%d:%s\x00%d:", c.Kind, len(c.Text), c.Text, len(c.HTML), c.HTML, len(c.Image))
	h.Write(c.Image)
	for _, f := range c.Files {
		fmt.Fprintf(h, "\x00%d:%s", len(f), f)
	}
	return [32]byte(h.Sum(nil))
}
