package docpreview

import (
	"archive/zip"
	"bytes"
	"image"
	"image/color"
	"image/png"
	"os"
	"path/filepath"
	"strings"
	"testing"

	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

func TestResolveUnderRootsSecurity(t *testing.T) {
	tmp := t.TempDir()
	allowed := filepath.Join(tmp, "docs")
	secret := filepath.Join(tmp, "secret.txt")
	if err := os.MkdirAll(allowed, 0o755); err != nil {
		t.Fatal(err)
	}
	inFile := filepath.Join(allowed, "readme.txt")
	if err := os.WriteFile(inFile, []byte("hello"), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(secret, []byte("top-secret"), 0o644); err != nil {
		t.Fatal(err)
	}
	link := filepath.Join(allowed, "escape.txt")
	_ = os.Symlink(secret, link)

	roots := []string{allowed}

	got, err := ResolveUnderRoots(roots, "docs/readme.txt")
	if err != nil || filepath.Base(got) != "readme.txt" {
		t.Fatalf("expected allowed file, got %q err=%v", got, err)
	}

	for _, bad := range []string{
		"../secret.txt",
		"docs/../secret.txt",
		`docs\readme.txt`,
		"/etc/passwd",
		`C:/Windows/win.ini`,
		"docs/escape.txt",
		"other/readme.txt",
	} {
		if p, err := ResolveUnderRoots(roots, bad); err == nil {
			t.Fatalf("path %q should be rejected, got %q", bad, p)
		}
	}
}

func TestReadTextPaginationAndBinary(t *testing.T) {
	tmp := t.TempDir()
	txtPath := filepath.Join(tmp, "long.txt")
	content := strings.Repeat("你好世界abc\n", 100)
	if err := os.WriteFile(txtPath, []byte(content), 0o644); err != nil {
		t.Fatal(err)
	}

	var rebuilt strings.Builder
	var off int64
	for {
		p, err := ReadText(txtPath, off, 64)
		if err != nil {
			t.Fatal(err)
		}
		if p.IsBinary {
			t.Fatal("utf-8 text falsely flagged as binary")
		}
		rebuilt.WriteString(p.Content)
		if !p.Truncated {
			break
		}
		off = p.NextOffset
	}
	if rebuilt.String() != content {
		t.Fatalf("paginated text mismatch: got %d bytes want %d", rebuilt.Len(), len(content))
	}

	binPath := filepath.Join(tmp, "data.txt")
	if err := os.WriteFile(binPath, []byte{0x89, 'P', 'N', 'G', 0x00, 0x01, 0x02}, 0o644); err != nil {
		t.Fatal(err)
	}
	p, err := ReadText(binPath, 0, 64)
	if err != nil {
		t.Fatal(err)
	}
	if !p.IsBinary {
		t.Fatal("binary file should be detected")
	}
}

func TestOfficeAndAppleAndArchivePreview(t *testing.T) {
	tmp := t.TempDir()

	// 1. ZIP archive
	zipPath := filepath.Join(tmp, "bundle.zip")
	writeTestZip(t, zipPath, map[string][]byte{
		"src/main.go": []byte("package main"),
		"README.md":   []byte("# Hi"),
	})
	arch, err := ReadArchive(zipPath, 100)
	if err != nil || arch.TotalCount != 2 {
		t.Fatalf("ReadArchive got %+v err=%v", arch, err)
	}

	// 2. DOCX
	docxPath := filepath.Join(tmp, "report.docx")
	writeTestZip(t, docxPath, map[string][]byte{
		"docProps/core.xml": []byte(`<cp:coreProperties xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>Quarterly Report</dc:title></cp:coreProperties>`),
		"word/document.xml": []byte(`<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:r><w:t>Hello PasteFerry</w:t></w:r></w:p><w:p><w:r><w:t>Second line</w:t></w:r></w:p></w:body></w:document>`),
	})
	docx, err := ReadDocument(docxPath)
	if err != nil || docx.Title != "Quarterly Report" || len(docx.Sections) != 1 || !strings.Contains(docx.Sections[0].Text, "Hello PasteFerry") {
		t.Fatalf("ReadDocument docx failed: %+v err=%v", docx, err)
	}

	// 3. XLSX
	xlsxPath := filepath.Join(tmp, "budget.xlsx")
	writeTestZip(t, xlsxPath, map[string][]byte{
		"xl/workbook.xml":            []byte(`<workbook xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Q4" r:id="rId1"/></sheets></workbook>`),
		"xl/_rels/workbook.xml.rels": []byte(`<Relationships><Relationship Id="rId1" Target="worksheets/sheet1.xml"/></Relationships>`),
		"xl/sharedStrings.xml":       []byte(`<sst><si><t>Item</t></si><si><t>Cost</t></si></sst>`),
		"xl/worksheets/sheet1.xml":   []byte(`<worksheet><sheetData><row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>1</v></c></row><row r="2"><c r="A2" t="inlineStr"><is><t>Server</t></is></c><c r="B2"><v>42</v></c></row></sheetData></worksheet>`),
	})
	tbl, err := ReadTable(xlsxPath)
	if err != nil || len(tbl.Sheets) != 1 || tbl.Sheets[0].Name != "Q4" || len(tbl.Sheets[0].Rows) != 2 || tbl.Sheets[0].Rows[0].Cells[0] != "Item" || tbl.Sheets[0].Rows[1].Cells[1] != "42" {
		t.Fatalf("ReadTable xlsx failed: %+v err=%v", tbl, err)
	}

	// 4. PPTX
	pptxPath := filepath.Join(tmp, "deck.pptx")
	writeTestZip(t, pptxPath, map[string][]byte{
		"ppt/slides/slide1.xml": []byte(`<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:p><a:r><a:t>Intro Slide</a:t></a:r></a:p></p:sld>`),
	})
	pptx, err := ReadDocument(pptxPath)
	if err != nil || len(pptx.Sections) != 1 || pptx.Sections[0].Heading != "Slide 1" || pptx.Sections[0].Text != "Intro Slide" {
		t.Fatalf("ReadDocument pptx failed: %+v err=%v", pptx, err)
	}

	// 5. Apple .pages with preview.jpg
	var imgBuf bytes.Buffer
	img := image.NewRGBA(image.Rect(0, 0, 8, 6))
	img.Set(0, 0, color.RGBA{R: 255, A: 255})
	_ = png.Encode(&imgBuf, img)
	pagesPath := filepath.Join(tmp, "notes.pages")
	writeTestZip(t, pagesPath, map[string][]byte{
		"preview.jpg": imgBuf.Bytes(),
	})
	pages, err := ReadDocument(pagesPath)
	if err != nil || pages.CoverImagePath == "" {
		t.Fatalf("ReadDocument pages failed: %+v err=%v", pages, err)
	}
	if _, err := os.Stat(pages.CoverImagePath); err != nil {
		t.Fatalf("extracted cover missing: %v", err)
	}

	// 6. RTF
	rtfPath := filepath.Join(tmp, "memo.rtf")
	if err := os.WriteFile(rtfPath, []byte(`{\rtf1\ansi{\fonttbl\f0 Arial;}Hello \b World\b0\par Line 2}`), 0o644); err != nil {
		t.Fatal(err)
	}
	rtf, err := ReadDocument(rtfPath)
	if err != nil || len(rtf.Sections) != 1 || !strings.Contains(rtf.Sections[0].Text, "Hello World") || !strings.Contains(rtf.Sections[0].Text, "Line 2") {
		t.Fatalf("ReadDocument rtf failed: %+v err=%v", rtf, err)
	}

	// 7. End-to-end PreviewResolved
	resp, err := PreviewResolved([]string{docxPath}, "report.docx", 0, 0)
	if err != nil || resp.GetDocument() == nil || resp.GetDocument().Format != "docx" {
		t.Fatalf("PreviewResolved docx failed: %+v err=%v", resp, err)
	}
	if Classify(xlsxPath, false, 100) != pb.FilePreviewKind_FILE_PREVIEW_KIND_TABLE {
		t.Fatal("xlsx classify mismatch")
	}
	if Classify("invoice.pdf", false, 1024) != pb.FilePreviewKind_FILE_PREVIEW_KIND_PDF {
		t.Fatal("pdf classify mismatch")
	}
	if Classify("demo.mp4", false, 1024) != pb.FilePreviewKind_FILE_PREVIEW_KIND_MEDIA {
		t.Fatal("mp4 classify mismatch")
	}
	if Classify("legacy.doc", false, 1024) != pb.FilePreviewKind_FILE_PREVIEW_KIND_DOCUMENT {
		t.Fatal("legacy doc classify mismatch")
	}
}

func TestXLSXDateSerialAndPPTXSlideMedia(t *testing.T) {
	tmp := t.TempDir()

	// 1. XLSX serial date 46356.458125 => 2026-11-30 10:59:42
	xlsxPath := filepath.Join(tmp, "daily.xlsx")
	writeTestZip(t, xlsxPath, map[string][]byte{
		"xl/styles.xml": []byte(`
<styleSheet>
  <numFmts count="1">
    <numFmt numFmtId="165" formatCode="yyyy-mm-dd\ hh:mm:ss"/>
  </numFmts>
  <cellStyleXfs count="1"><xf numFmtId="0"/></cellStyleXfs>
  <cellXfs count="3">
    <xf numFmtId="0"/>
    <xf numFmtId="14"/>
    <xf numFmtId="165"/>
  </cellXfs>
</styleSheet>`),
		"xl/worksheets/sheet1.xml": []byte(`
<worksheet><sheetData>
  <row r="1">
    <c r="A1" s="0"><v>1883250446157264</v></c>
    <c r="B1" s="2"><v>46356.458125</v></c>
    <c r="C1" s="1"><v>46356</v></c>
  </row>
</sheetData></worksheet>`),
	})
	tbl, err := ReadTable(xlsxPath)
	if err != nil || len(tbl.Sheets) != 1 || len(tbl.Sheets[0].Rows) != 1 {
		t.Fatalf("ReadTable date xlsx failed: %+v err=%v", tbl, err)
	}
	cells := tbl.Sheets[0].Rows[0].Cells
	if cells[0] != "1883250446157264" {
		t.Fatalf("plain numeric ID must not be formatted as date, got %q", cells[0])
	}
	if cells[1] != "2026-11-30 10:59:42" {
		t.Fatalf("expected formatted datetime 2026-11-30 10:59:42, got %q", cells[1])
	}
	if cells[2] != "2026-11-30" {
		t.Fatalf("expected formatted date 2026-11-30, got %q", cells[2])
	}

	// 2. PPTX with title placeholder + embedded media image
	var pngBuf bytes.Buffer
	img := image.NewRGBA(image.Rect(0, 0, 16, 9))
	img.Set(2, 2, color.RGBA{G: 200, A: 255})
	_ = png.Encode(&pngBuf, img)

	pptxPath := filepath.Join(tmp, "visual.pptx")
	writeTestZip(t, pptxPath, map[string][]byte{
		"ppt/slides/slide1.xml": []byte(`
<p:sld xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"
       xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">
  <p:cSld><p:spTree>
    <p:sp>
      <p:nvSpPr><p:nvPr><p:ph type="title"/></p:nvPr></p:nvSpPr>
      <p:txBody><a:p><a:r><a:t>WMS 项目成果汇报</a:t></a:r></a:p></p:txBody>
    </p:sp>
    <p:sp>
      <p:nvSpPr><p:nvPr><p:ph type="body"/></p:nvPr></p:nvSpPr>
      <p:txBody><a:p><a:r><a:t>覆盖窑炉线与抛光线</a:t></a:r></a:p></p:txBody>
    </p:sp>
  </p:spTree></p:cSld>
</p:sld>`),
		"ppt/slides/_rels/slide1.xml.rels": []byte(`
<Relationships>
  <Relationship Id="rId2" Target="../media/image1.png"/>
</Relationships>`),
		"ppt/media/image1.png": pngBuf.Bytes(),
	})
	pptx, err := ReadDocument(pptxPath)
	if err != nil || len(pptx.Sections) != 1 {
		t.Fatalf("ReadDocument visual pptx failed: %+v err=%v", pptx, err)
	}
	sec := pptx.Sections[0]
	if sec.Subtitle != "WMS 项目成果汇报" || sec.Text != "覆盖窑炉线与抛光线" {
		t.Fatalf("unexpected slide hierarchy: subtitle=%q text=%q", sec.Subtitle, sec.Text)
	}
	if len(sec.ImagePaths) != 1 {
		t.Fatalf("expected 1 extracted slide image, got %v", sec.ImagePaths)
	}
	if _, err := os.Stat(sec.ImagePaths[0]); err != nil {
		t.Fatalf("slide image file missing: %v", err)
	}

	// 3. LRU Cache Trimming
	cacheDir := filepath.Join(tmp, "cache")
	_ = os.MkdirAll(cacheDir, 0o700)
	_ = os.WriteFile(filepath.Join(cacheDir, "a.bin"), make([]byte, 400), 0o600)
	_ = os.WriteFile(filepath.Join(cacheDir, "b.bin"), make([]byte, 400), 0o600)
	TrimPreviewCache(cacheDir, 500, 450)
	rem, _ := os.ReadDir(cacheDir)
	if len(rem) != 1 {
		t.Fatalf("expected LRU cache trim to leave 1 file, got %d", len(rem))
	}
}

func writeTestZip(t *testing.T, dst string, entries map[string][]byte) {
	t.Helper()
	f, err := os.Create(dst)
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	zw := zip.NewWriter(f)
	for name, body := range entries {
		w, err := zw.Create(name)
		if err != nil {
			t.Fatal(err)
		}
		if _, err := w.Write(body); err != nil {
			t.Fatal(err)
		}
	}
	if err := zw.Close(); err != nil {
		t.Fatal(err)
	}
}
