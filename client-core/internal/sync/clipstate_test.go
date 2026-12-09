package sync

import (
	"bytes"
	"context"
	"image"
	"image/color"
	"image/png"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/baiyuze/pasteferry/client-core/internal/clipboard"
	"github.com/baiyuze/pasteferry/client-core/internal/config"
	"github.com/baiyuze/pasteferry/client-core/internal/store"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

func TestClipboardStateSameContentIsNotANewCopy(t *testing.T) {
	var s clipboardState
	text := clipboard.Content{Kind: clipboard.KindText, Text: "pnpm install"}
	if !s.claim(text) {
		t.Fatal("first copy was not new")
	}
	// 同一次复制让剪贴板变了好几次；或者过了很久，复制它的程序退出、剪贴板被接管
	for i := 0; i < 3; i++ {
		if s.claim(text) {
			t.Fatalf("same content again (%d) was a new copy", i)
		}
	}
	// 换成别的内容，再复制原来的：是新的复制
	if !s.claim(clipboard.Content{Kind: clipboard.KindText, Text: "go test ./..."}) || !s.claim(text) {
		t.Fatal("content after a different one was not new")
	}
	// 剪贴板换成了没读的内容（敏感内容等）之后也是
	s.forget()
	if !s.claim(text) {
		t.Fatal("content after forget was not new")
	}
	// 写进剪贴板的内容被别的程序再放一遍
	written := clipboard.Content{Kind: clipboard.KindText, Text: "来自对端"}
	s.set(written)
	if s.claim(written) || !s.holds(written) {
		t.Fatal("written content put back was a new copy")
	}
}

func TestClipboardStateRestoredAsPlainText(t *testing.T) {
	var s clipboardState
	html := clipboard.Content{Kind: clipboard.KindHTML, HTML: "<b>粗体</b> 文字", Text: "粗体 文字"}
	s.claim(html)
	// GNOME 等在复制的程序退出后接管剪贴板，只留下纯文字
	if s.claim(clipboard.Content{Kind: clipboard.KindText, Text: "粗体 文字\n"}) {
		t.Fatal("plain text of the same HTML was a new copy")
	}

	files := clipboard.Content{Kind: clipboard.KindFile, Files: []string{"/home/u/a.txt", "/home/u/b c.bin"}}
	s.claim(files)
	if s.claim(clipboard.Content{Kind: clipboard.KindText, Text: "/home/u/a.txt\n/home/u/b c.bin"}) {
		t.Fatal("paths of the same files were a new copy")
	}

	// 文字之间按原样比较，内容不同就是新的
	s.claim(clipboard.Content{Kind: clipboard.KindText, Text: "pnpm install"})
	for _, c := range []clipboard.Content{
		{Kind: clipboard.KindText, Text: "pnpm install "},
		{Kind: clipboard.KindHTML, Text: "pnpm install ", HTML: "<b>pnpm install</b>"},
		{Kind: clipboard.KindFile, Files: []string{"/tmp/a"}},
		{Kind: clipboard.KindFile, Files: []string{"/tmp/a", "/tmp/b"}},
		{Kind: clipboard.KindText, Text: "/tmp/a"},
		{Kind: clipboard.KindImage, Image: []byte{1, 2, 3}},
		{Kind: clipboard.KindImage, Image: []byte{1, 2, 4}},
	} {
		if !s.claim(c) {
			t.Fatalf("%+v was taken for the previous content", c)
		}
	}
}

func TestClipboardStateReencodedImage(t *testing.T) {
	encode := func(img image.Image, level png.CompressionLevel) []byte {
		var buf bytes.Buffer
		if err := (&png.Encoder{CompressionLevel: level}).Encode(&buf, img); err != nil {
			t.Fatal(err)
		}
		return buf.Bytes()
	}
	opaque := image.NewRGBA(image.Rect(0, 0, 64, 48))
	clear := image.NewNRGBA(opaque.Rect)
	for y := 0; y < 48; y++ {
		for x := 0; x < 64; x++ {
			opaque.Set(x, y, color.RGBA{uint8(x * 4), uint8(y * 5), 77, 255})
			clear.Set(x, y, color.NRGBA{uint8(x * 4), uint8(y * 5), 77, uint8(x * 3)})
		}
	}
	for name, img := range map[string]image.Image{"opaque": opaque, "translucent": clear} {
		var s clipboardState
		original := encode(img, png.BestSpeed)
		s.claim(clipboard.Content{Kind: clipboard.KindImage, Image: original})
		reencoded := encode(img, png.BestCompression)
		if bytes.Equal(original, reencoded) {
			t.Fatal("test images should differ in bytes")
		}
		// 剪贴板管理器重新编码后放回去的同一张图
		if s.claim(clipboard.Content{Kind: clipboard.KindImage, Image: reencoded}) {
			t.Fatalf("%s: re-encoded image was a new copy", name)
		}
	}

	var s clipboardState
	s.claim(clipboard.Content{Kind: clipboard.KindImage, Image: encode(opaque, png.BestSpeed)})
	changed := image.NewRGBA(opaque.Rect)
	copy(changed.Pix, opaque.Pix)
	changed.Set(10, 10, color.RGBA{1, 2, 3, 255})
	if !s.claim(clipboard.Content{Kind: clipboard.KindImage, Image: encode(changed, png.BestSpeed)}) {
		t.Fatal("image with a different pixel was taken for the previous one")
	}
	if !s.claim(clipboard.Content{Kind: clipboard.KindImage, Image: encode(opaque.SubImage(image.Rect(0, 0, 32, 48)), png.BestSpeed)}) {
		t.Fatal("image of another size was taken for the previous one")
	}
}

// copyLocally 模拟本机剪贴板换成 c，并交给引擎处理。
func copyLocally(e *Engine, cb *receiveClipboard, c clipboard.Content) {
	cb.mu.Lock()
	cb.content = c
	cb.revision++
	rev := cb.revision
	cb.mu.Unlock()
	e.HandleClipboardChange(context.Background(), clipboard.Snapshot{Kind: c.Kind, ChangeCount: rev})
}

func outgoingTexts(t *testing.T, e *Engine) []string {
	t.Helper()
	list, err := e.store.ListClips(50, time.Time{}, store.KindUnspecified)
	if err != nil {
		t.Fatal(err)
	}
	var out []string
	for _, r := range list {
		if r.Outgoing {
			out = append(out, r.TextPreview)
		}
	}
	return out
}

// 声明了格式却读不出数据时（Linux 上持有者拒绝转换），不能记一条空记录再发给对端。
func TestEmptyClipboardContentIsNotRecorded(t *testing.T) {
	e, cb, peers := localFixture(t, config.Default())
	for _, c := range []clipboard.Content{
		{Kind: clipboard.KindText},
		{Kind: clipboard.KindHTML, HTML: ""},
		{Kind: clipboard.KindImage},
		{Kind: clipboard.KindFile},
	} {
		copyLocally(e, cb, c)
	}
	if got := outgoingTexts(t, e); len(got) != 0 {
		t.Fatalf("空内容进了记录：%q", got)
	}
	if offers := peers.received("office"); len(offers) != 0 {
		t.Fatalf("空内容发给了对端：%d 条", len(offers))
	}
	// 网页格式是空的、只有文字：按文字记
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindHTML, HTML: " ", Text: "只有文字"})
	list, _ := e.store.ListClips(10, time.Time{}, store.KindUnspecified)
	if len(list) != 1 || list[0].Kind != store.KindText || list[0].TextPreview != "只有文字" {
		t.Fatalf("记录 = %v", list)
	}
}

// 复制的程序退出后，桌面环境把同样的内容放回剪贴板（常常只剩文字）：不是新的复制，不再发一遍。
func TestRestoredClipboardIsNotSentAgain(t *testing.T) {
	e, cb, peers := localFixture(t, config.Default())
	dir := t.TempDir()
	a, b := filepath.Join(dir, "a.txt"), filepath.Join(dir, "b c.txt")
	for _, p := range []string{a, b} {
		if err := os.WriteFile(p, []byte("x"), 0o600); err != nil {
			t.Fatal(err)
		}
	}

	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindHTML, HTML: "<p>一段网页</p>", Text: "一段网页"})
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindText, Text: "一段网页"})
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindFile, Files: []string{a, b}})
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindText, Text: a + "\n" + b})
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindFile, Files: []string{a, b}})

	if got := outgoingTexts(t, e); len(got) != 2 {
		t.Fatalf("记录 = %q，应当只有网页和文件两条", got)
	}
	if offers := peers.received("office"); len(offers) != 2 {
		t.Fatalf("发给对端 %d 次，应为 2", len(offers))
	}
	// 之后真的复制了别的内容，再复制回来：照常记录、同步
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindText, Text: "别的"})
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindText, Text: "一段网页"})
	if offers := peers.received("office"); len(offers) != 4 {
		t.Fatalf("发给对端 %d 次，应为 4", len(offers))
	}
	// 中间是没读的敏感内容（密码）也一样
	e.HandleSensitiveClipboardChange()
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindText, Text: "一段网页"})
	if offers := peers.received("office"); len(offers) != 5 {
		t.Fatalf("发给对端 %d 次，应为 5", len(offers))
	}
}

// 写进剪贴板的对端内容被剪贴板管理器等再放一遍：不能当成本机复制发回去，否则两台设备之间来回发。
func TestWrittenRemoteContentIsNotSentBack(t *testing.T) {
	e, cb, peers := localFixture(t, config.Default())
	e.handleOffer(context.Background(), "office", &pb.ClipOffer{
		ClipId: "from-office", Kind: pb.ClipKind(store.KindText), TextContent: "对端复制的", TotalSize: 15,
	})
	if cb.writes != 1 {
		t.Fatalf("写了 %d 次剪贴板，应为 1", cb.writes)
	}
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindText, Text: "对端复制的"})
	if got := outgoingTexts(t, e); len(got) != 0 {
		t.Fatalf("对端的内容被当成本机复制：%q", got)
	}
	if offers := peers.received("office"); len(offers) != 0 {
		t.Fatalf("对端的内容又发了回去：%d 条", len(offers))
	}
}

// 旧版本的对端可能把刚收到的内容当成新复制发回来：与本机剪贴板相同就不再记一条。
func TestEchoedOfferIsNotRecorded(t *testing.T) {
	e, cb, peers := localFixture(t, config.Default())
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindHTML, HTML: "<i>本机</i>", Text: "本机"})
	if len(peers.received("office")) != 1 {
		t.Fatal("本机复制没有发出去")
	}
	writes := cb.writes
	for _, o := range []*pb.ClipOffer{
		{ClipId: "echo-html", Kind: pb.ClipKind(store.KindHTML), TextContent: "<i>本机</i>", PlainText: "本机"},
		{ClipId: "echo-text", Kind: pb.ClipKind(store.KindText), TextContent: "本机"},
	} {
		e.handleOffer(context.Background(), "office", o)
		if _, err := e.store.GetClip(o.GetClipId()); err == nil {
			t.Errorf("%s：发回来的同样内容又记了一条", o.GetClipId())
		}
	}
	if cb.writes != writes {
		t.Errorf("写了 %d 次剪贴板，应为 %d", cb.writes, writes)
	}
	// 对端发来不同的内容：照常记录、写入
	e.handleOffer(context.Background(), "office", &pb.ClipOffer{ClipId: "new", Kind: pb.ClipKind(store.KindText), TextContent: "对端的新内容"})
	if got, err := e.store.GetClip("new"); err != nil || !strings.Contains(got.TextContent, "新内容") {
		t.Fatalf("新内容没有记录：%v", err)
	}
}

func TestClipboardStateSameFileAlias(t *testing.T) {
	dir := t.TempDir()
	realDir := filepath.Join(dir, "real")
	linkDir := filepath.Join(dir, "link")
	otherDir := filepath.Join(dir, "other")
	for _, d := range []string{realDir, otherDir} {
		if err := os.MkdirAll(d, 0o700); err != nil {
			t.Fatal(err)
		}
	}
	if err := os.Symlink(realDir, linkDir); err != nil {
		t.Fatal(err)
	}
	realFile := filepath.Join(realDir, "a.dmg")
	linkFile := filepath.Join(linkDir, "a.dmg")
	otherFile := filepath.Join(otherDir, "a.dmg")
	for _, p := range []string{realFile, otherFile} {
		if err := os.WriteFile(p, []byte("same-bytes"), 0o600); err != nil {
			t.Fatal(err)
		}
	}

	var s clipboardState
	if !s.claim(clipboard.Content{Kind: clipboard.KindFile, Files: []string{realFile}}) {
		t.Fatal("first file copy was not new")
	}
	if s.claim(clipboard.Content{Kind: clipboard.KindFile, Files: []string{linkFile}}) {
		t.Fatal("alias path to same file was treated as a new copy")
	}
	if !s.claim(clipboard.Content{Kind: clipboard.KindFile, Files: []string{otherFile}}) {
		t.Fatal("distinct file with same basename/size was not treated as a new copy")
	}
}

func TestHandoffTempFileIsSkippedWithoutClobberingState(t *testing.T) {
	e, cb, peers := localFixture(t, config.Default())
	dir := t.TempDir()
	realFile := filepath.Join(dir, "PasteFerry.dmg")
	if err := os.WriteFile(realFile, []byte("dmg"), 0o600); err != nil {
		t.Fatal(err)
	}
	handoffDir := filepath.Join(dir, "Library", "Group Containers", "group.com.apple.coreservices.useractivityd", "shared-pasteboard", "items", "4C9BA5F5-02FD-4B81-BC2C-C33BEB93D5EB")
	if err := os.MkdirAll(handoffDir, 0o700); err != nil {
		t.Fatal(err)
	}
	handoffFile := filepath.Join(handoffDir, "PasteFerry.dmg")
	if err := os.WriteFile(handoffFile, []byte("dmg"), 0o600); err != nil {
		t.Fatal(err)
	}

	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindFile, Files: []string{realFile}})
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindFile, Files: []string{handoffFile}})
	// Because the Handoff temp file did not clobber clipNow, re-seeing the real file is still deduped.
	copyLocally(e, cb, clipboard.Content{Kind: clipboard.KindFile, Files: []string{realFile}})

	if got := outgoingTexts(t, e); len(got) != 1 {
		t.Fatalf("records = %q, want 1", got)
	}
	if offers := peers.received("office"); len(offers) != 1 {
		t.Fatalf("offers = %d, want 1", len(offers))
	}
}

func TestWriteClipboardLocalOnlyFlag(t *testing.T) {
	e, cb, _ := localFixture(t, config.Default())

	// 1. Remote offer auto-applied to clipboard must set LocalOnly=true (prevents Handoff bounce).
	e.handleOffer(context.Background(), "office", &pb.ClipOffer{
		ClipId: "remote-1", Kind: pb.ClipKind(store.KindText), TextContent: "from peer", TotalSize: 9,
	})
	if len(cb.written) != 1 || !cb.written[0].LocalOnly {
		t.Fatalf("remote auto-apply LocalOnly = %+v, want true", cb.written)
	}

	// 2. Manual ApplyToClipboard (user clicks Copy in UI/Quick Paste) must keep LocalOnly=false
	// so macOS Handoff can still forward it to iPhone/iPad.
	if err := e.ApplyToClipboard(context.Background(), "remote-1"); err != nil {
		t.Fatal(err)
	}
	if len(cb.written) != 2 || cb.written[1].LocalOnly {
		t.Fatalf("manual ApplyToClipboard LocalOnly = %+v, want false", cb.written[1])
	}

	// 3. SubmitLocal (e.g. phone web) with applyLocal=true keeps LocalOnly=false.
	if _, err := e.SubmitLocal(context.Background(), clipboard.Content{Kind: clipboard.KindText, Text: "from phone"}, "Phone", true); err != nil {
		t.Fatal(err)
	}
	if len(cb.written) != 3 || cb.written[2].LocalOnly {
		t.Fatalf("SubmitLocal LocalOnly = %+v, want false", cb.written[2])
	}
}
