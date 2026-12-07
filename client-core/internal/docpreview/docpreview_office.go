package docpreview

import (
	"archive/zip"
	"bytes"
	"crypto/sha256"
	"encoding/csv"
	"encoding/hex"
	"encoding/xml"
	"errors"
	"fmt"
	"io"
	"math"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
	"sync/atomic"
	"time"
	"unicode/utf8"

	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

const (
	maxZipEntryBytes     = 4 * 1024 * 1024 // 单 XML/封面最大解压 4 MB，防 zip bomb
	maxTableRows         = 100
	maxTableCols         = 20
	maxTableSheets       = 5
	maxDocChars          = 60000
	maxPPTSlides         = 40
	maxSlideImages       = 4
	maxPreviewCacheBytes = 50 * 1024 * 1024
	targetCacheBytes     = 35 * 1024 * 1024
)

var previewExtractOps atomic.Uint64

// ReadTable 轻量解析 .xlsx、.csv、.tsv 表格（前 100 行 × 20 列），零第三方依赖。
func ReadTable(filePath string) (*pb.TablePreview, error) {
	ext := strings.ToLower(filepath.Ext(filePath))
	switch ext {
	case ".csv":
		return readDelimitedTable(filePath, ',')
	case ".tsv":
		return readDelimitedTable(filePath, '\t')
	case ".xlsx":
		return readXLSXTable(filePath)
	default:
		return nil, errors.New("不支持的表格格式")
	}
}

func readDelimitedTable(filePath string, comma rune) (*pb.TablePreview, error) {
	f, err := os.Open(filePath)
	if err != nil {
		return nil, err
	}
	defer f.Close()

	// 限制读取字节，防超大 CSV 卡顿
	cr := csv.NewReader(io.LimitReader(f, maxZipEntryBytes))
	cr.Comma = comma
	cr.FieldsPerRecord = -1
	cr.LazyQuotes = true

	sheet := &pb.TableSheet{Name: filepath.Base(filePath)}
	for {
		rec, err := cr.Read()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			if len(sheet.Rows) > 0 {
				sheet.Truncated = true
				break
			}
			return nil, err
		}
		sheet.TotalRows++
		if int32(len(rec)) > sheet.TotalCols {
			sheet.TotalCols = int32(len(rec))
		}
		if len(sheet.Rows) >= maxTableRows {
			sheet.Truncated = true
			if sheet.TotalRows > maxTableRows+500 {
				break
			}
			continue
		}
		cols := rec
		if len(cols) > maxTableCols {
			cols = cols[:maxTableCols]
			sheet.Truncated = true
		}
		sheet.Rows = append(sheet.Rows, &pb.TableRow{Cells: cols})
	}
	return &pb.TablePreview{Sheets: []*pb.TableSheet{sheet}}, nil
}

func readXLSXTable(filePath string) (*pb.TablePreview, error) {
	zr, err := zip.OpenReader(filePath)
	if err != nil {
		return nil, err
	}
	defer zr.Close()

	files := indexZip(zr.File)
	shared := parseXLSXSharedStrings(files["xl/sharedstrings.xml"])
	dateStyles := parseXLSXDateStyles(files["xl/styles.xml"])

	sheetMeta := parseXLSXWorkbookSheets(files["xl/workbook.xml"], files["xl/_rels/workbook.xml.rels"])
	if len(sheetMeta) == 0 {
		// 回退按文件名找 xl/worksheets/sheet*.xml
		for name := range files {
			if strings.HasPrefix(name, "xl/worksheets/sheet") && strings.HasSuffix(name, ".xml") {
				sheetMeta = append(sheetMeta, xlsxSheetRef{Name: strings.TrimSuffix(filepath.Base(name), ".xml"), Path: name})
			}
		}
		sort.Slice(sheetMeta, func(i, j int) bool { return sheetMeta[i].Path < sheetMeta[j].Path })
	}

	out := &pb.TablePreview{}
	for _, ref := range sheetMeta {
		if len(out.Sheets) >= maxTableSheets {
			break
		}
		zf := files[strings.ToLower(ref.Path)]
		if zf == nil {
			continue
		}
		sheet, err := parseXLSXSheet(zf, ref.Name, shared, dateStyles)
		if err != nil {
			continue
		}
		out.Sheets = append(out.Sheets, sheet)
	}
	if len(out.Sheets) == 0 {
		return nil, errors.New("未找到可解析的工作表")
	}
	return out, nil
}

type xlsxSheetRef struct {
	Name string
	Path string
}

func parseXLSXWorkbookSheets(wbFile, relsFile *zip.File) []xlsxSheetRef {
	if wbFile == nil {
		return nil
	}
	relTargets := map[string]string{}
	if relsFile != nil {
		if raw, err := readZipLimited(relsFile); err == nil {
			dec := xml.NewDecoder(bytes.NewReader(raw))
			for {
				tok, err := dec.Token()
				if err != nil {
					break
				}
				se, ok := tok.(xml.StartElement)
				if !ok || se.Name.Local != "Relationship" {
					continue
				}
				var id, target string
				for _, a := range se.Attr {
					switch a.Name.Local {
					case "Id":
						id = a.Value
					case "Target":
						target = a.Value
					}
				}
				if id != "" && target != "" {
					target = strings.TrimPrefix(target, "/")
					if !strings.HasPrefix(strings.ToLower(target), "xl/") {
						target = "xl/" + target
					}
					relTargets[id] = target
				}
			}
		}
	}

	raw, err := readZipLimited(wbFile)
	if err != nil {
		return nil
	}
	var refs []xlsxSheetRef
	dec := xml.NewDecoder(bytes.NewReader(raw))
	idx := 0
	for {
		tok, err := dec.Token()
		if err != nil {
			break
		}
		se, ok := tok.(xml.StartElement)
		if !ok || se.Name.Local != "sheet" {
			continue
		}
		idx++
		var name, rid string
		for _, a := range se.Attr {
			switch a.Name.Local {
			case "name":
				name = a.Value
			case "id":
				rid = a.Value
			}
		}
		target := relTargets[rid]
		if target == "" {
			target = fmt.Sprintf("xl/worksheets/sheet%d.xml", idx)
		}
		if name == "" {
			name = fmt.Sprintf("Sheet%d", idx)
		}
		refs = append(refs, xlsxSheetRef{Name: name, Path: target})
	}
	return refs
}

func parseXLSXSharedStrings(zf *zip.File) []string {
	if zf == nil {
		return nil
	}
	raw, err := readZipLimited(zf)
	if err != nil {
		return nil
	}
	var out []string
	dec := xml.NewDecoder(bytes.NewReader(raw))
	var inSI, inT bool
	var cur strings.Builder
	for {
		tok, err := dec.Token()
		if err != nil {
			break
		}
		switch t := tok.(type) {
		case xml.StartElement:
			switch t.Name.Local {
			case "si":
				inSI = true
				cur.Reset()
			case "t":
				if inSI {
					inT = true
				}
			}
		case xml.EndElement:
			switch t.Name.Local {
			case "t":
				inT = false
			case "si":
				inSI = false
				out = append(out, cur.String())
			}
		case xml.CharData:
			if inSI && inT {
				cur.Write(t)
			}
		}
	}
	return out
}

type xlsxDateKind uint8

const (
	xlsxDateNone xlsxDateKind = iota
	xlsxDateOnly
	xlsxDateTime
	xlsxTimeOnly
)

// parseXLSXDateStyles 解析 xl/styles.xml 中的 cellXfs 样式表，识别日期/时间格式。
func parseXLSXDateStyles(zf *zip.File) []xlsxDateKind {
	if zf == nil {
		return nil
	}
	raw, err := readZipLimited(zf)
	if err != nil {
		return nil
	}
	customFmts := map[int]string{}
	var xfFmtIDs []int
	inNumFmts := false
	inCellXfs := false
	dec := xml.NewDecoder(bytes.NewReader(raw))
	for {
		tok, err := dec.Token()
		if err != nil {
			break
		}
		switch t := tok.(type) {
		case xml.StartElement:
			switch t.Name.Local {
			case "numFmts":
				inNumFmts = true
			case "numFmt":
				if !inNumFmts {
					continue
				}
				id := -1
				code := ""
				for _, a := range t.Attr {
					switch a.Name.Local {
					case "numFmtId":
						if v, perr := strconv.Atoi(a.Value); perr == nil {
							id = v
						}
					case "formatCode":
						code = a.Value
					}
				}
				if id >= 0 && code != "" {
					customFmts[id] = code
				}
			case "cellXfs":
				inCellXfs = true
			case "xf":
				if !inCellXfs {
					continue
				}
				fmtID := 0
				for _, a := range t.Attr {
					if a.Name.Local == "numFmtId" {
						if v, perr := strconv.Atoi(a.Value); perr == nil {
							fmtID = v
						}
					}
				}
				xfFmtIDs = append(xfFmtIDs, fmtID)
			}
		case xml.EndElement:
			switch t.Name.Local {
			case "numFmts":
				inNumFmts = false
			case "cellXfs":
				inCellXfs = false
			}
		}
	}
	out := make([]xlsxDateKind, len(xfFmtIDs))
	for i, id := range xfFmtIDs {
		out[i] = classifyXLSXNumFmt(id, customFmts[id])
	}
	return out
}

func classifyXLSXNumFmt(id int, code string) xlsxDateKind {
	if code != "" {
		return classifyXLSXFormatCode(code)
	}
	switch {
	case (id >= 14 && id <= 17) || (id >= 27 && id <= 31) || id == 36 || (id >= 50 && id <= 54) || id == 57 || id == 58:
		return xlsxDateOnly
	case id == 22:
		return xlsxDateTime
	case (id >= 18 && id <= 21) || (id >= 32 && id <= 35) || (id >= 45 && id <= 47) || id == 55 || id == 56:
		return xlsxTimeOnly
	default:
		return xlsxDateNone
	}
}

func classifyXLSXFormatCode(code string) xlsxDateKind {
	// 只看第一段正数格式
	if semi := strings.IndexByte(code, ';'); semi >= 0 {
		code = code[:semi]
	}
	var cleaned strings.Builder
	inQuote := false
	inBracket := false
	for i := 0; i < len(code); i++ {
		ch := code[i]
		if inQuote {
			if ch == '"' {
				inQuote = false
			}
			continue
		}
		if inBracket {
			if ch == ']' {
				inBracket = false
			}
			continue
		}
		switch ch {
		case '"':
			inQuote = true
		case '[':
			inBracket = true
		case '\\', '_':
			i++ // 跳过转义与对齐填充符
		default:
			cleaned.WriteByte(ch)
		}
	}
	s := strings.ToLower(cleaned.String())
	if strings.ContainsAny(s, "0#?") {
		return xlsxDateNone
	}
	hasDate := strings.ContainsAny(s, "yd") || strings.Contains(s, "年") || strings.Contains(s, "月") || strings.Contains(s, "日")
	hasTime := strings.ContainsAny(s, "hs") || strings.Contains(s, "时") || strings.Contains(s, "時") || strings.Contains(s, "分") || strings.Contains(s, "秒")
	if !hasDate && !hasTime && strings.Contains(s, "m") {
		hasDate = true
	}
	switch {
	case hasDate && hasTime:
		return xlsxDateTime
	case hasDate:
		return xlsxDateOnly
	case hasTime:
		return xlsxTimeOnly
	default:
		return xlsxDateNone
	}
}

// formatExcelDateSerial 将 Excel 1900 序列值转换为可读日期/时间字符串。
func formatExcelDateSerial(raw string, kind xlsxDateKind) (string, bool) {
	if kind == xlsxDateNone {
		return "", false
	}
	v, err := strconv.ParseFloat(strings.TrimSpace(raw), 64)
	if err != nil || math.IsNaN(v) || math.IsInf(v, 0) || v < 0 || v > 2958465 {
		return "", false
	}
	if kind == xlsxTimeOnly {
		frac := v - math.Floor(v)
		totalSec := int(math.Round(frac * 86400))
		if totalSec >= 86400 {
			totalSec = 0
		}
		return fmt.Sprintf("%02d:%02d:%02d", totalSec/3600, (totalSec%3600)/60, totalSec%60), true
	}
	// Excel 1900 闰年历史兼容：serial >= 60 时以 1899-12-30 为基准；1..59 以 1899-12-31 为基准
	base := time.Date(1899, 12, 30, 0, 0, 0, 0, time.UTC)
	if v < 60 {
		base = time.Date(1899, 12, 31, 0, 0, 0, 0, time.UTC)
	}
	totalSec := int64(math.Round(v * 86400))
	dt := base.Add(time.Duration(totalSec) * time.Second)
	hasTimePart := (totalSec % 86400) != 0
	if kind == xlsxDateTime || hasTimePart {
		if dt.Second() == 0 {
			return dt.Format("2006-01-02 15:04"), true
		}
		return dt.Format("2006-01-02 15:04:05"), true
	}
	return dt.Format("2006-01-02"), true
}

func parseXLSXSheet(zf *zip.File, name string, shared []string, dateStyles []xlsxDateKind) (*pb.TableSheet, error) {
	raw, err := readZipLimited(zf)
	if err != nil {
		return nil, err
	}
	sheet := &pb.TableSheet{Name: name}
	dec := xml.NewDecoder(bytes.NewReader(raw))

	var rowCells []string
	var inRow, inCell, inV, inT bool
	var cellType string
	var cellStyle int
	var cellCol int
	var valBuf strings.Builder

	for {
		tok, err := dec.Token()
		if err != nil {
			break
		}
		switch t := tok.(type) {
		case xml.StartElement:
			switch t.Name.Local {
			case "row":
				inRow = true
				rowCells = nil
			case "c":
				if !inRow {
					continue
				}
				inCell = true
				cellType = ""
				cellStyle = -1
				cellCol = len(rowCells)
				valBuf.Reset()
				for _, a := range t.Attr {
					switch a.Name.Local {
					case "t":
						cellType = a.Value
					case "s":
						if sv, perr := strconv.Atoi(a.Value); perr == nil {
							cellStyle = sv
						}
					case "r":
						if c := xlsxColIndex(a.Value); c >= 0 {
							cellCol = c
						}
					}
				}
			case "v":
				if inCell {
					inV = true
				}
			case "t":
				if inCell {
					inT = true
				}
			}
		case xml.EndElement:
			switch t.Name.Local {
			case "v":
				inV = false
			case "t":
				inT = false
			case "c":
				if !inCell {
					continue
				}
				inCell = false
				val := valBuf.String()
				if cellType == "s" {
					if idx, perr := strconv.Atoi(strings.TrimSpace(val)); perr == nil && idx >= 0 && idx < len(shared) {
						val = shared[idx]
					}
				} else if cellType == "b" {
					if val == "1" {
						val = "TRUE"
					} else {
						val = "FALSE"
					}
				} else if (cellType == "" || cellType == "n") && cellStyle >= 0 && cellStyle < len(dateStyles) {
					if formatted, ok := formatExcelDateSerial(val, dateStyles[cellStyle]); ok {
						val = formatted
					}
				}
				if int32(cellCol+1) > sheet.TotalCols {
					sheet.TotalCols = int32(cellCol + 1)
				}
				if cellCol < maxTableCols {
					for len(rowCells) <= cellCol {
						rowCells = append(rowCells, "")
					}
					rowCells[cellCol] = val
				} else {
					sheet.Truncated = true
				}
			case "row":
				if !inRow {
					continue
				}
				inRow = false
				sheet.TotalRows++
				if len(sheet.Rows) < maxTableRows {
					sheet.Rows = append(sheet.Rows, &pb.TableRow{Cells: rowCells})
				} else {
					sheet.Truncated = true
				}
			}
		case xml.CharData:
			if inCell && (inV || inT) {
				valBuf.Write(t)
			}
		}
	}
	return sheet, nil
}

func xlsxColIndex(ref string) int {
	col := 0
	found := false
	for i := 0; i < len(ref); i++ {
		ch := ref[i]
		if ch >= 'A' && ch <= 'Z' {
			col = col*26 + int(ch-'A'+1)
			found = true
		} else if ch >= 'a' && ch <= 'z' {
			col = col*26 + int(ch-'a'+1)
			found = true
		} else {
			break
		}
	}
	if !found {
		return -1
	}
	return col - 1
}

func isLegacyBinaryOffice(format string) bool {
	return format == "doc" || format == "ppt" || format == "xls"
}

// ReadDocument 零依赖提取 Word(.docx/.doc)、PPT(.pptx/.ppt)、RTF(.rtf) 及苹果三件套(.pages/.numbers/.key) 预览。
func ReadDocument(filePath string) (*pb.DocumentPreview, error) {
	ext := strings.TrimPrefix(strings.ToLower(filepath.Ext(filePath)), ".")
	switch ext {
	case "docx":
		return readDOCX(filePath)
	case "pptx":
		return readPPTX(filePath)
	case "rtf":
		return readRTF(filePath)
	case "pages", "numbers", "key":
		return readAppleIWork(filePath, ext)
	case "doc", "ppt", "xls":
		return &pb.DocumentPreview{
			Format: ext,
			Title:  strings.TrimSuffix(filepath.Base(filePath), filepath.Ext(filePath)),
		}, nil
	default:
		return nil, errors.New("不支持的文档格式")
	}
}

func readDOCX(filePath string) (*pb.DocumentPreview, error) {
	zr, err := zip.OpenReader(filePath)
	if err != nil {
		return nil, err
	}
	defer zr.Close()

	files := indexZip(zr.File)
	docFile := files["word/document.xml"]
	if docFile == nil {
		return nil, errors.New("缺少 word/document.xml")
	}
	raw, err := readZipLimited(docFile)
	if err != nil {
		return nil, err
	}

	var out strings.Builder
	var para strings.Builder
	truncated := false
	dec := xml.NewDecoder(bytes.NewReader(raw))
	inT := false
	for {
		tok, err := dec.Token()
		if err != nil {
			break
		}
		switch t := tok.(type) {
		case xml.StartElement:
			switch t.Name.Local {
			case "t":
				inT = true
			case "tab":
				para.WriteByte('\t')
			case "br", "cr":
				para.WriteByte('\n')
			}
		case xml.EndElement:
			switch t.Name.Local {
			case "t":
				inT = false
			case "p":
				line := strings.TrimSpace(para.String())
				para.Reset()
				if line != "" {
					if out.Len() > 0 {
						out.WriteString("\n\n")
					}
					out.WriteString(line)
					if out.Len() >= maxDocChars {
						truncated = true
						goto done
					}
				}
			}
		case xml.CharData:
			if inT {
				para.Write(t)
			}
		}
	}
done:
	doc := &pb.DocumentPreview{
		Format:    "docx",
		Title:     parseOOXMLTitle(files["docprops/core.xml"]),
		Truncated: truncated,
	}
	if cover := extractZipCover(filePath, files, []string{"docprops/thumbnail.jpeg", "docprops/thumbnail.jpg", "docprops/thumbnail.png"}); cover != "" {
		doc.CoverImagePath = cover
	}
	if out.Len() > 0 {
		doc.Sections = []*pb.DocumentSection{{Text: out.String()}}
	}
	return doc, nil
}

func readPPTX(filePath string) (*pb.DocumentPreview, error) {
	zr, err := zip.OpenReader(filePath)
	if err != nil {
		return nil, err
	}
	defer zr.Close()

	files := indexZip(zr.File)
	type slideRef struct {
		num  int
		file *zip.File
	}
	var slides []slideRef
	for name, f := range files {
		if !strings.HasPrefix(name, "ppt/slides/slide") || !strings.HasSuffix(name, ".xml") {
			continue
		}
		numStr := strings.TrimSuffix(strings.TrimPrefix(name, "ppt/slides/slide"), ".xml")
		n, err := strconv.Atoi(numStr)
		if err != nil {
			continue
		}
		slides = append(slides, slideRef{num: n, file: f})
	}
	sort.Slice(slides, func(i, j int) bool { return slides[i].num < slides[j].num })

	doc := &pb.DocumentPreview{
		Format: "pptx",
		Title:  parseOOXMLTitle(files["docprops/core.xml"]),
	}
	if cover := extractZipCover(filePath, files, []string{"docprops/thumbnail.jpeg", "docprops/thumbnail.jpg", "docprops/thumbnail.png"}); cover != "" {
		doc.CoverImagePath = cover
	}

	totalChars := 0
	for _, s := range slides {
		if len(doc.Sections) >= maxPPTSlides || totalChars >= maxDocChars {
			doc.Truncated = true
			break
		}
		raw, err := readZipLimited(s.file)
		if err != nil {
			continue
		}
		slideTitle, bodyText := extractPPTXSlideContent(raw)
		relsName := fmt.Sprintf("ppt/slides/_rels/slide%d.xml.rels", s.num)
		slideImages := extractPPTXSlideImages(filePath, files, files[relsName])
		if slideTitle == "" && bodyText == "" && len(slideImages) == 0 {
			continue
		}
		totalChars += len(slideTitle) + len(bodyText)
		doc.Sections = append(doc.Sections, &pb.DocumentSection{
			Heading:    fmt.Sprintf("Slide %d", s.num),
			Subtitle:   slideTitle,
			Text:       bodyText,
			ImagePaths: slideImages,
		})
	}
	return doc, nil
}

// extractPPTXSlideContent 区分幻灯片主标题占位符（title/ctrTitle）与正文段落；
// 若未标记占位符，也将首个简短独立文本框提升为幻灯片标题。
func extractPPTXSlideContent(raw []byte) (title string, body string) {
	type shapeBlock struct {
		phType string
		lines  []string
	}
	dec := xml.NewDecoder(bytes.NewReader(raw))
	var shapes []shapeBlock
	var cur *shapeBlock
	var para strings.Builder
	inT := false

	for {
		tok, err := dec.Token()
		if err != nil {
			break
		}
		switch t := tok.(type) {
		case xml.StartElement:
			switch t.Name.Local {
			case "sp":
				shapes = append(shapes, shapeBlock{})
				cur = &shapes[len(shapes)-1]
			case "ph":
				if cur != nil {
					for _, a := range t.Attr {
						if a.Name.Local == "type" {
							cur.phType = a.Value
						}
					}
					if cur.phType == "" {
						cur.phType = "body"
					}
				}
			case "t":
				inT = true
			}
		case xml.EndElement:
			switch t.Name.Local {
			case "t":
				inT = false
			case "p":
				line := strings.TrimSpace(para.String())
				para.Reset()
				if line != "" {
					if cur == nil {
						shapes = append(shapes, shapeBlock{})
						cur = &shapes[len(shapes)-1]
					}
					cur.lines = append(cur.lines, line)
				}
			case "sp":
				cur = nil
			}
		case xml.CharData:
			if inT {
				para.Write(t)
			}
		}
	}

	var bodyParts []string
	for _, sh := range shapes {
		if len(sh.lines) == 0 {
			continue
		}
		merged := mergePPTXMetricLines(sh.lines)
		joined := strings.Join(merged, "\n")
		if title == "" && (sh.phType == "title" || sh.phType == "ctrTitle") {
			title = joined
			continue
		}
		bodyParts = append(bodyParts, joined)
	}
	// 无显式 title 占位符且有多个文本块时，将首个单行短文本提升为卡片标题
	if title == "" && len(bodyParts) >= 2 && !strings.Contains(bodyParts[0], "\n") && utf8.RuneCountInString(bodyParts[0]) <= 48 {
		title = bodyParts[0]
		bodyParts = bodyParts[1:]
	}
	// 跨相邻文本框合并被拆开的 KPI 指标（如单独的 "2" + "条产线" -> "2 条产线"）
	bodyParts = mergePPTXMetricLines(bodyParts)
	return title, strings.Join(bodyParts, "\n")
}

// isPPTXMetricToken 判断文本是否为简短的数值/指标（如 "2"、"44"、"67%"、"137,700"、"¥234.36"）。
func isPPTXMetricToken(s string) bool {
	s = strings.TrimSpace(s)
	if s == "" || strings.Contains(s, "\n") || len(s) > 20 {
		return false
	}
	hasDigit := false
	for _, r := range s {
		switch {
		case r >= '0' && r <= '9':
			hasDigit = true
		case strings.ContainsRune(".,%+-~/:¥$€£×xX ", r):
		default:
			return false
		}
	}
	return hasDigit
}

func isPPTXShortUnitLabel(s string) bool {
	s = strings.TrimSpace(s)
	if s == "" || strings.Contains(s, "\n") || isPPTXMetricToken(s) {
		return false
	}
	n := utf8.RuneCountInString(s)
	return n >= 1 && n <= 20
}

func mergePPTXMetricLines(lines []string) []string {
	if len(lines) < 2 {
		return lines
	}
	out := make([]string, 0, len(lines))
	for i := 0; i < len(lines); i++ {
		cur := strings.TrimSpace(lines[i])
		if cur == "" {
			continue
		}
		if i+1 < len(lines) && isPPTXMetricToken(cur) && isPPTXShortUnitLabel(lines[i+1]) {
			out = append(out, cur+" "+strings.TrimSpace(lines[i+1]))
			i++
			continue
		}
		out = append(out, cur)
	}
	return out
}

var pptRasterImageExts = map[string]bool{
	".png": true, ".jpg": true, ".jpeg": true, ".gif": true, ".webp": true, ".bmp": true,
}

func extractPPTXSlideImages(srcPath string, files map[string]*zip.File, relsFile *zip.File) []string {
	if relsFile == nil {
		return nil
	}
	raw, err := readZipLimited(relsFile)
	if err != nil {
		return nil
	}
	dec := xml.NewDecoder(bytes.NewReader(raw))
	var targets []string
	seen := map[string]bool{}
	for {
		tok, err := dec.Token()
		if err != nil {
			break
		}
		se, ok := tok.(xml.StartElement)
		if !ok || se.Name.Local != "Relationship" {
			continue
		}
		var target string
		for _, a := range se.Attr {
			if a.Name.Local == "Target" {
				target = a.Value
			}
		}
		if target == "" {
			continue
		}
		resolved := strings.TrimPrefix(path.Clean(path.Join("ppt/slides", strings.ReplaceAll(target, "\\", "/"))), "/")
		key := strings.ToLower(resolved)
		ext := strings.ToLower(path.Ext(key))
		if !pptRasterImageExts[ext] || seen[key] {
			continue
		}
		seen[key] = true
		targets = append(targets, key)
		if len(targets) >= maxSlideImages {
			break
		}
	}
	var out []string
	for _, key := range targets {
		if p := extractZipCover(srcPath, files, []string{key}); p != "" {
			out = append(out, p)
		}
	}
	return out
}

func parseOOXMLTitle(coreFile *zip.File) string {
	if coreFile == nil {
		return ""
	}
	raw, err := readZipLimited(coreFile)
	if err != nil {
		return ""
	}
	dec := xml.NewDecoder(bytes.NewReader(raw))
	inTitle := false
	var buf strings.Builder
	for {
		tok, err := dec.Token()
		if err != nil {
			break
		}
		switch t := tok.(type) {
		case xml.StartElement:
			if t.Name.Local == "title" {
				inTitle = true
			}
		case xml.EndElement:
			if t.Name.Local == "title" {
				return strings.TrimSpace(buf.String())
			}
		case xml.CharData:
			if inTitle {
				buf.Write(t)
			}
		}
	}
	return ""
}

// readAppleIWork 提取 .pages / .numbers / .key 内置封面图（同时支持 ZIP 单文件与旧版目录包）。
func readAppleIWork(filePath, format string) (*pb.DocumentPreview, error) {
	info, err := os.Stat(filePath)
	if err != nil {
		return nil, err
	}
	candidates := []string{
		"preview.jpg",
		"preview-web.jpg",
		"quicklook/preview.jpg",
		"quicklook/thumbnail.jpg",
		"preview-micro.jpg",
	}
	doc := &pb.DocumentPreview{
		Format: format,
		Title:  strings.TrimSuffix(filepath.Base(filePath), filepath.Ext(filePath)),
	}
	if info.IsDir() {
		for _, c := range candidates {
			p := filepath.Join(filePath, filepath.FromSlash(c))
			if st, serr := os.Stat(p); serr == nil && st.Mode().IsRegular() && st.Size() > 0 {
				doc.CoverImagePath = p
				return doc, nil
			}
			// 大小写敏感文件系统（Linux）兼容
			if found := findFileCaseInsensitive(filePath, c); found != "" {
				doc.CoverImagePath = found
				return doc, nil
			}
		}
		return doc, nil
	}

	zr, err := zip.OpenReader(filePath)
	if err != nil {
		return nil, err
	}
	defer zr.Close()
	files := indexZip(zr.File)
	if cover := extractZipCover(filePath, files, candidates); cover != "" {
		doc.CoverImagePath = cover
	}
	return doc, nil
}

func findFileCaseInsensitive(root, targetRel string) string {
	parts := strings.Split(targetRel, "/")
	cur := root
	for _, want := range parts {
		entries, err := os.ReadDir(cur)
		if err != nil {
			return ""
		}
		matched := ""
		for _, e := range entries {
			if strings.EqualFold(e.Name(), want) {
				matched = filepath.Join(cur, e.Name())
				break
			}
		}
		if matched == "" {
			return ""
		}
		cur = matched
	}
	if st, err := os.Stat(cur); err == nil && st.Mode().IsRegular() {
		return cur
	}
	return ""
}

// readRTF 轻量剥离 RTF 控制字，提取可读纯文本。
func readRTF(filePath string) (*pb.DocumentPreview, error) {
	f, err := os.Open(filePath)
	if err != nil {
		return nil, err
	}
	defer f.Close()
	raw, err := io.ReadAll(io.LimitReader(f, maxZipEntryBytes))
	if err != nil {
		return nil, err
	}
	text := stripRTF(string(raw))
	truncated := false
	if len(text) > maxDocChars {
		text = text[:maxDocChars]
		truncated = true
	}
	doc := &pb.DocumentPreview{
		Format:    "rtf",
		Truncated: truncated,
	}
	if text != "" {
		doc.Sections = []*pb.DocumentSection{{Text: text}}
	}
	return doc, nil
}

func stripRTF(s string) string {
	var out strings.Builder
	skipDepth := 0
	depth := 0
	for i := 0; i < len(s); i++ {
		ch := s[i]
		switch ch {
		case '{':
			depth++
			// 跳过字体表/颜色表/样式表等元信息分组
			rest := s[i+1:]
			if skipDepth == 0 && (strings.HasPrefix(rest, `\*`) ||
				strings.HasPrefix(rest, `\fonttbl`) ||
				strings.HasPrefix(rest, `\colortbl`) ||
				strings.HasPrefix(rest, `\stylesheet`) ||
				strings.HasPrefix(rest, `\info`)) {
				skipDepth = depth
			}
		case '}':
			if skipDepth == depth {
				skipDepth = 0
			}
			if depth > 0 {
				depth--
			}
		case '\\':
			if i+1 >= len(s) {
				break
			}
			next := s[i+1]
			if next == '\\' || next == '{' || next == '}' {
				if skipDepth == 0 {
					out.WriteByte(next)
				}
				i++
				continue
			}
			if next == '\'' && i+3 < len(s) {
				if v, err := strconv.ParseUint(s[i+2:i+4], 16, 8); err == nil && skipDepth == 0 && v >= 0x20 && v < 0x7f {
					out.WriteByte(byte(v))
				}
				i += 3
				continue
			}
			// 读取控制字
			j := i + 1
			for j < len(s) && ((s[j] >= 'a' && s[j] <= 'z') || (s[j] >= 'A' && s[j] <= 'Z')) {
				j++
			}
			word := s[i+1 : j]
			// 可选负号+数字参数
			if j < len(s) && s[j] == '-' {
				j++
			}
			numStart := j
			for j < len(s) && s[j] >= '0' && s[j] <= '9' {
				j++
			}
			numStr := s[numStart:j]
			if j < len(s) && s[j] == ' ' {
				j++
			}
			i = j - 1
			if skipDepth > 0 {
				continue
			}
			switch word {
			case "par", "line":
				out.WriteByte('\n')
			case "tab":
				out.WriteByte('\t')
			case "u":
				if code, err := strconv.Atoi(numStr); err == nil {
					if code < 0 {
						code += 65536
					}
					out.WriteRune(rune(code))
					// 跳过紧随 \uN 后的回退字符（常见 '?'）
					if i+1 < len(s) && s[i+1] != '\\' && s[i+1] != '{' && s[i+1] != '}' {
						i++
					}
				}
			}
		case '\r', '\n':
			// RTF 里的裸换行不算段落
		default:
			if skipDepth == 0 {
				out.WriteByte(ch)
			}
		}
	}
	return strings.TrimSpace(out.String())
}

func indexZip(files []*zip.File) map[string]*zip.File {
	m := make(map[string]*zip.File, len(files))
	for _, f := range files {
		key := strings.ToLower(strings.TrimPrefix(strings.ReplaceAll(f.Name, "\\", "/"), "/"))
		m[key] = f
	}
	return m
}

func readZipLimited(zf *zip.File) ([]byte, error) {
	rc, err := zf.Open()
	if err != nil {
		return nil, err
	}
	defer rc.Close()
	return io.ReadAll(io.LimitReader(rc, maxZipEntryBytes))
}

func extractZipCover(srcPath string, files map[string]*zip.File, names []string) string {
	var picked *zip.File
	var pickedName string
	for _, n := range names {
		if f := files[strings.ToLower(n)]; f != nil && f.UncompressedSize64 > 0 && f.UncompressedSize64 <= maxZipEntryBytes {
			picked = f
			pickedName = n
			break
		}
	}
	if picked == nil {
		return ""
	}
	info, err := os.Stat(srcPath)
	if err != nil {
		return ""
	}
	ext := strings.ToLower(filepath.Ext(pickedName))
	if ext == "" {
		ext = ".jpg"
	}
	sum := sha256.Sum256([]byte(fmt.Sprintf("cover|%s|%d|%d|%s", srcPath, info.Size(), info.ModTime().UnixNano(), pickedName)))
	dir := filepath.Join(os.TempDir(), "PasteFerry-preview")
	if err := os.MkdirAll(dir, 0o700); err != nil {
		return ""
	}
	out := filepath.Join(dir, hex.EncodeToString(sum[:10])+ext)
	if _, err := os.Stat(out); err == nil {
		return out
	}
	data, err := readZipLimited(picked)
	if err != nil || len(data) == 0 {
		return ""
	}
	tmp := out + ".partial"
	if err := os.WriteFile(tmp, data, 0o600); err != nil {
		return ""
	}
	if err := os.Rename(tmp, out); err != nil {
		os.Remove(tmp)
		return ""
	}
	if previewExtractOps.Add(1)%16 == 1 {
		TrimPreviewCache(dir, maxPreviewCacheBytes, targetCacheBytes)
	}
	return out
}

// TrimPreviewCache 按修改时间 LRU 淘汰预览临时缓存目录，防止长时间运行膨胀。
func TrimPreviewCache(dir string, maxBytes, keepBytes int64) {
	entries, err := os.ReadDir(dir)
	if err != nil {
		return
	}
	type item struct {
		path string
		size int64
		mod  time.Time
	}
	files := make([]item, 0, len(entries))
	var total int64
	for _, e := range entries {
		if e.IsDir() {
			continue
		}
		info, ierr := e.Info()
		if ierr != nil {
			continue
		}
		total += info.Size()
		files = append(files, item{
			path: filepath.Join(dir, e.Name()),
			size: info.Size(),
			mod:  info.ModTime(),
		})
	}
	if total <= maxBytes {
		return
	}
	sort.Slice(files, func(i, j int) bool { return files[i].mod.Before(files[j].mod) })
	for _, f := range files {
		if total <= keepBytes {
			break
		}
		if err := os.Remove(f.path); err == nil {
			total -= f.size
		}
	}
}
