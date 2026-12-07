// Package docpreview 提供零第三方依赖的本地文件安全预览：
// 纯文本分段阅读、目录展开、压缩包清单（.zip/.tar/.tar.gz/.tgz），
// 以及现代 Office（.docx/.xlsx/.pptx）与苹果三件套（.pages/.numbers/.key）轻量提取。
package docpreview

import (
	"archive/tar"
	"archive/zip"
	"compress/gzip"
	"errors"
	"fmt"
	"io"
	"mime"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strings"
	"unicode/utf8"

	"github.com/baiyuze/pasteferry/client-core/internal/imagepreview"
	pb "github.com/baiyuze/pasteferry/proto/gen/pasteferry/v1"
)

const (
	DefaultTextLimit = 64 * 1024
	MaxTextLimit     = 256 * 1024
	DefaultDirLimit  = 200
	MaxArchiveEntries = 500
	MaxInlineTextFileSize = 4 * 1024 * 1024
)

var (
	ErrForbiddenPath = errors.New("不允许访问记录范围之外的路径")
	ErrNotFound      = errors.New("文件或目录已不存在")
)

var textExts = map[string]bool{
	".txt": true, ".md": true, ".markdown": true, ".rst": true,
	".log": true, ".ini": true, ".conf": true, ".cfg": true, ".env": true, ".properties": true,
	".json": true, ".jsonc": true, ".jsonl": true,
	".yaml": true, ".yml": true, ".toml": true, ".xml": true, ".svg": true,
	".html": true, ".htm": true, ".css": true, ".scss": true, ".less": true,
	".js": true, ".mjs": true, ".cjs": true, ".jsx": true, ".ts": true, ".tsx": true,
	".go": true, ".dart": true, ".py": true, ".rb": true, ".php": true, ".pl": true,
	".java": true, ".kt": true, ".kts": true, ".scala": true, ".groovy": true,
	".swift": true, ".m": true, ".mm": true,
	".c": true, ".h": true, ".cc": true, ".cpp": true, ".cxx": true, ".hpp": true,
	".cs": true, ".rs": true, ".zig": true, ".lua": true, ".r": true,
	".sql": true, ".graphql": true, ".gql": true, ".proto": true,
	".sh": true, ".bash": true, ".zsh": true, ".fish": true,
	".bat": true, ".cmd": true, ".ps1": true,
	".cmake": true, ".gradle": true, ".dockerfile": true,
	".gitignore": true, ".gitattributes": true, ".editorconfig": true,
	".diff": true, ".patch": true,
}

var textBaseNames = map[string]bool{
	"makefile": true, "dockerfile": true, "readme": true, "license": true,
	"changelog": true, "notice": true, "authors": true, "gemfile": true,
	"podfile": true, "rakefile": true, "procfile": true, "cmakelists.txt": true,
}

var mediaExts = map[string]bool{
	".mp4": true, ".mov": true, ".m4v": true, ".3gp": true, ".3g2": true,
	".ts": true, ".mts": true, ".m2ts": true, ".mpg": true, ".mpeg": true,
	".webm": true, ".mkv": true, ".avi": true, ".wmv": true,
	".mp3": true, ".m4a": true, ".wav": true, ".aif": true, ".aiff": true,
	".caf": true, ".aac": true, ".ogg": true, ".flac": true, ".opus": true, ".wma": true,
}

// Classify 按路径与文件属性判断客户端内联预览类别。
func Classify(filePath string, isDir bool, size int64) pb.FilePreviewKind {
	name := filepath.Base(filePath)
	lower := strings.ToLower(name)
	ext := strings.ToLower(filepath.Ext(name))

	// 苹果旧版/包形态的 iWork 目录（.pages/.numbers/.key 作为目录打包）直接按文档处理
	if isDir {
		if ext == ".pages" || ext == ".numbers" || ext == ".key" {
			return pb.FilePreviewKind_FILE_PREVIEW_KIND_DOCUMENT
		}
		return pb.FilePreviewKind_FILE_PREVIEW_KIND_DIR
	}
	if imagepreview.Previewable(name) {
		return pb.FilePreviewKind_FILE_PREVIEW_KIND_IMAGE
	}
	if ext == ".pdf" {
		return pb.FilePreviewKind_FILE_PREVIEW_KIND_PDF
	}
	if mediaExts[ext] {
		return pb.FilePreviewKind_FILE_PREVIEW_KIND_MEDIA
	}
	switch ext {
	case ".xlsx", ".csv", ".tsv":
		return pb.FilePreviewKind_FILE_PREVIEW_KIND_TABLE
	case ".docx", ".pptx", ".rtf", ".pages", ".numbers", ".key", ".doc", ".ppt", ".xls":
		return pb.FilePreviewKind_FILE_PREVIEW_KIND_DOCUMENT
	case ".zip", ".tar", ".tgz":
		return pb.FilePreviewKind_FILE_PREVIEW_KIND_ARCHIVE
	}
	if strings.HasSuffix(lower, ".tar.gz") {
		return pb.FilePreviewKind_FILE_PREVIEW_KIND_ARCHIVE
	}
	if textExts[ext] || textBaseNames[lower] {
		if size <= 0 || size <= MaxInlineTextFileSize {
			return pb.FilePreviewKind_FILE_PREVIEW_KIND_TEXT
		}
		// 超大日志文件依然允许分段预览前 64KB
		if ext == ".log" || ext == ".txt" || ext == ".json" || ext == ".jsonl" {
			return pb.FilePreviewKind_FILE_PREVIEW_KIND_TEXT
		}
	}
	return pb.FilePreviewKind_FILE_PREVIEW_KIND_NONE
}

// MimeType 返回常见扩展名的 MIME 类型。
func MimeType(name string) string {
	ext := strings.ToLower(filepath.Ext(name))
	switch ext {
	case ".heic":
		return "image/heic"
	case ".heif":
		return "image/heif"
	case ".webp":
		return "image/webp"
	case ".md", ".markdown":
		return "text/markdown"
	case ".json":
		return "application/json"
	case ".yaml", ".yml":
		return "text/yaml"
	case ".docx":
		return "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
	case ".xlsx":
		return "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
	case ".pptx":
		return "application/vnd.openxmlformats-officedocument.presentationml.presentation"
	case ".pages":
		return "application/vnd.apple.pages"
	case ".numbers":
		return "application/vnd.apple.numbers"
	case ".key":
		return "application/vnd.apple.keynote"
	case ".pdf":
		return "application/pdf"
	case ".html", ".htm":
		return "text/html"
	case ".svg":
		return "image/svg+xml"
	case ".doc":
		return "application/msword"
	case ".xls":
		return "application/vnd.ms-excel"
	case ".ppt":
		return "application/vnd.ms-powerpoint"
	case ".zip":
		return "application/zip"
	case ".mp4", ".m4v":
		return "video/mp4"
	case ".mov":
		return "video/quicktime"
	case ".3gp", ".3g2":
		return "video/3gpp"
	case ".ts", ".mts", ".m2ts":
		return "video/mp2t"
	case ".mpg", ".mpeg":
		return "video/mpeg"
	case ".webm":
		return "video/webm"
	case ".mkv":
		return "video/x-matroska"
	case ".avi":
		return "video/x-msvideo"
	case ".wmv":
		return "video/x-ms-wmv"
	case ".mp3":
		return "audio/mpeg"
	case ".m4a":
		return "audio/mp4"
	case ".wav":
		return "audio/wav"
	case ".aif", ".aiff":
		return "audio/aiff"
	case ".caf":
		return "audio/x-caf"
	case ".ogg", ".opus":
		return "audio/ogg"
	case ".flac":
		return "audio/flac"
	case ".aac":
		return "audio/aac"
	case ".wma":
		return "audio/x-ms-wma"
	}
	if m := mime.TypeByExtension(ext); m != "" {
		if i := strings.IndexByte(m, ';'); i > 0 {
			return strings.TrimSpace(m[:i])
		}
		return m
	}
	return "application/octet-stream"
}

// BuildTopEntries 把一条记录（或传输）的本地根路径整理成统一的 LocalFileEntry 列表。
func BuildTopEntries(roots []string) []*pb.LocalFileEntry {
	imagePaths := make([]string, 0, len(roots))
	for _, r := range roots {
		info, err := os.Stat(r)
		if err != nil || !info.Mode().IsRegular() {
			continue
		}
		if imagepreview.Previewable(r) {
			imagePaths = append(imagePaths, r)
		}
	}
	sort.Slice(imagePaths, func(i, j int) bool { return filepath.Base(imagePaths[i]) < filepath.Base(imagePaths[j]) })
	imgIndex := make(map[string]int32, len(imagePaths))
	for i, p := range imagePaths {
		imgIndex[p] = int32(i)
	}

	out := make([]*pb.LocalFileEntry, 0, len(roots))
	seen := make(map[string]int, len(roots))
	for _, r := range roots {
		if r == "" {
			continue
		}
		base := filepath.Base(r)
		rel := base
		if n := seen[base]; n > 0 {
			rel = fmt.Sprintf("#%d/%s", n, base)
		}
		seen[base]++

		info, err := os.Stat(r)
		if err != nil {
			out = append(out, &pb.LocalFileEntry{
				Name:         base,
				RelativePath: rel,
				PreviewKind:  pb.FilePreviewKind_FILE_PREVIEW_KIND_NONE,
				ImageIndex:   -1,
				MimeType:     MimeType(base),
			})
			continue
		}
		isDir := info.IsDir()
		size := int64(0)
		if !isDir {
			size = info.Size()
		}
		kind := Classify(r, isDir, size)
		idx := int32(-1)
		if kind == pb.FilePreviewKind_FILE_PREVIEW_KIND_IMAGE {
			if v, ok := imgIndex[r]; ok {
				idx = v
			}
		}
		out = append(out, &pb.LocalFileEntry{
			Name:         base,
			RelativePath: rel,
			LocalPath:    r,
			Size:         size,
			IsDir:        isDir,
			PreviewKind:  kind,
			ImageIndex:   idx,
			MimeType:     MimeType(base),
		})
	}
	return out
}

// ResolveUnderRoots 将客户端传来的 relative_path（统一 '/' 分隔）安全解析到 roots 内的某个本机路径。
// 严格拦截路径穿越（..）、反斜杠、盘符、UNC 路径与符号链接逃逸。
func ResolveUnderRoots(roots []string, rel string) (absPath string, err error) {
	if rel == "" {
		return "", nil
	}
	if strings.Contains(rel, "\\") || strings.Contains(rel, "\x00") {
		return "", ErrForbiddenPath
	}
	if strings.HasPrefix(rel, "/") || (len(rel) >= 2 && rel[1] == ':') {
		return "", ErrForbiddenPath
	}
	cleaned := path.Clean(rel)
	if cleaned == "." || cleaned == ".." || strings.HasPrefix(cleaned, "../") || strings.Contains("/"+cleaned+"/", "/../") {
		return "", ErrForbiddenPath
	}

	// 支持同名根文件时生成的 "#1/name" 消歧前缀
	parts := strings.Split(cleaned, "/")
	dupIndex := 0
	if len(parts) >= 2 && strings.HasPrefix(parts[0], "#") {
		var idx int
		if _, scanErr := fmt.Sscanf(parts[0], "#%d", &idx); scanErr == nil && idx > 0 {
			dupIndex = idx
			parts = parts[1:]
		}
	}
	if len(parts) == 0 {
		return "", ErrForbiddenPath
	}
	topName := parts[0]
	subParts := parts[1:]

	var matchedRoot string
	seen := 0
	for _, r := range roots {
		if r == "" {
			continue
		}
		if filepath.Base(r) == topName {
			if seen == dupIndex {
				matchedRoot = r
				break
			}
			seen++
		}
	}
	if matchedRoot == "" {
		return "", ErrForbiddenPath
	}

	rootAbs, err := filepath.Abs(matchedRoot)
	if err != nil {
		return "", ErrForbiddenPath
	}
	rootReal, err := filepath.EvalSymlinks(rootAbs)
	if err != nil {
		if os.IsNotExist(err) {
			return "", ErrNotFound
		}
		return "", ErrForbiddenPath
	}

	candidate := rootReal
	if len(subParts) > 0 {
		candidate = filepath.Join(append([]string{rootReal}, subParts...)...)
	}
	targetReal, err := filepath.EvalSymlinks(candidate)
	if err != nil {
		if os.IsNotExist(err) {
			return "", ErrNotFound
		}
		return "", ErrForbiddenPath
	}

	relCheck, err := filepath.Rel(rootReal, targetReal)
	if err != nil || relCheck == ".." || strings.HasPrefix(relCheck, ".."+string(filepath.Separator)) || filepath.IsAbs(relCheck) {
		return "", ErrForbiddenPath
	}
	return targetReal, nil
}

// PreviewResolved 按目标文件的类型构建 PreviewFileResponse。
func PreviewResolved(roots []string, rel string, offset int64, limit int) (*pb.PreviewFileResponse, error) {
	if rel == "" {
		entries := BuildTopEntries(roots)
		return &pb.PreviewFileResponse{
			Name: "",
			Content: &pb.PreviewFileResponse_Dir{
				Dir: &pb.DirPreview{
					Entries:    entries,
					TotalCount: int32(len(entries)),
				},
			},
		}, nil
	}

	target, err := ResolveUnderRoots(roots, rel)
	if err != nil {
		return nil, err
	}
	info, err := os.Stat(target)
	if err != nil {
		return nil, ErrNotFound
	}
	name := filepath.Base(target)
	isDir := info.IsDir()
	size := int64(0)
	if !isDir {
		size = info.Size()
	}
	resp := &pb.PreviewFileResponse{
		Name:      name,
		LocalPath: target,
		Size:      size,
		MimeType:  MimeType(name),
	}

	kind := Classify(target, isDir, size)
	switch kind {
	case pb.FilePreviewKind_FILE_PREVIEW_KIND_DIR:
		dir, err := ReadDir(target, rel, DefaultDirLimit)
		if err != nil {
			return nil, err
		}
		resp.Content = &pb.PreviewFileResponse_Dir{Dir: dir}
	case pb.FilePreviewKind_FILE_PREVIEW_KIND_ARCHIVE:
		dir, err := ReadArchive(target, MaxArchiveEntries)
		if err != nil {
			// 损坏或加密的压缩包降级为普通文件信息卡，不报错中断
			return resp, nil
		}
		resp.Content = &pb.PreviewFileResponse_Dir{Dir: dir}
	case pb.FilePreviewKind_FILE_PREVIEW_KIND_IMAGE:
		prepared, err := imagepreview.Prepare(target)
		if err != nil {
			return nil, err
		}
		img := &pb.ImageFilePreview{Path: prepared}
		if m, ok := imagepreview.ProbeMeta(target); ok {
			img.Meta = &pb.ImageMeta{Width: int32(m.Width), Height: int32(m.Height), Format: m.Format}
		}
		resp.Content = &pb.PreviewFileResponse_Image{Image: img}
	case pb.FilePreviewKind_FILE_PREVIEW_KIND_TABLE:
		tbl, err := ReadTable(target)
		if err == nil && len(tbl.GetSheets()) > 0 {
			resp.Content = &pb.PreviewFileResponse_Table{Table: tbl}
			return resp, nil
		}
		// CSV/TSV 若解析异常，退回纯文本
		ext := strings.ToLower(filepath.Ext(target))
		if ext == ".csv" || ext == ".tsv" {
			if txt, terr := ReadText(target, offset, limit); terr == nil {
				resp.Content = &pb.PreviewFileResponse_Text{Text: txt}
			}
		}
	case pb.FilePreviewKind_FILE_PREVIEW_KIND_DOCUMENT:
		doc, err := ReadDocument(target)
		if err == nil && doc != nil && (doc.GetCoverImagePath() != "" || len(doc.GetSections()) > 0 || isLegacyBinaryOffice(doc.GetFormat())) {
			resp.Content = &pb.PreviewFileResponse_Document{Document: doc}
			return resp, nil
		}
	case pb.FilePreviewKind_FILE_PREVIEW_KIND_TEXT:
		txt, err := ReadText(target, offset, limit)
		if err != nil {
			return nil, err
		}
		resp.Content = &pb.PreviewFileResponse_Text{Text: txt}
	}
	return resp, nil
}

// ReadText 分段读取文本文件，自动嗅探二进制并在 UTF-8 字符边界安全截断。
func ReadText(filePath string, offset int64, limit int) (*pb.TextPreview, error) {
	if offset < 0 {
		offset = 0
	}
	if limit <= 0 {
		limit = DefaultTextLimit
	}
	if limit > MaxTextLimit {
		limit = MaxTextLimit
	}

	f, err := os.Open(filePath)
	if err != nil {
		return nil, err
	}
	defer f.Close()

	info, err := f.Stat()
	if err != nil {
		return nil, err
	}
	total := info.Size()
	if offset > total {
		offset = total
	}

	if offset > 0 {
		if _, err := f.Seek(offset, io.SeekStart); err != nil {
			return nil, err
		}
	}

	buf := make([]byte, limit)
	n, err := io.ReadFull(f, buf)
	if err != nil && !errors.Is(err, io.EOF) && !errors.Is(err, io.ErrUnexpectedEOF) {
		return nil, err
	}
	data := buf[:n]

	// 仅在首段做二进制嗅探
	if offset == 0 && looksBinary(data) {
		return &pb.TextPreview{
			TotalBytes: total,
			IsBinary:   true,
		}, nil
	}

	// 避免把一个多字节 UTF-8 字符从中间切开
	if offset+int64(len(data)) < total {
		data = trimTrailingPartialUTF8(data)
	}
	nextOffset := offset + int64(len(data))
	return &pb.TextPreview{
		Content:    string(data),
		TotalBytes: total,
		NextOffset: nextOffset,
		Truncated:  nextOffset < total,
		Encoding:   "utf-8",
	}, nil
}

func looksBinary(data []byte) bool {
	sample := data
	if len(sample) > 8192 {
		sample = sample[:8192]
	}
	if len(sample) == 0 {
		return false
	}
	ctrl := 0
	for _, b := range sample {
		if b == 0 {
			return true
		}
		if b < 0x09 || (b > 0x0d && b < 0x20) {
			ctrl++
		}
	}
	return ctrl*100/len(sample) > 10
}

func trimTrailingPartialUTF8(b []byte) []byte {
	if len(b) == 0 {
		return b
	}
	// UTF-8 字符最多 4 字节，检查尾部最多 3 字节是否是不完整的首字节序列
	for i := 1; i <= 3 && i <= len(b); i++ {
		tail := b[len(b)-i:]
		if utf8.RuneStart(tail[0]) {
			if !utf8.FullRune(tail) {
				return b[:len(b)-i]
			}
			return b
		}
	}
	return b
}

// ReadDir 读取本机目录的一层内容，按「文件夹在前、名称升序」排列。
func ReadDir(dirPath, relPrefix string, limit int) (*pb.DirPreview, error) {
	if limit <= 0 {
		limit = DefaultDirLimit
	}
	items, err := os.ReadDir(dirPath)
	if err != nil {
		return nil, err
	}
	sort.Slice(items, func(i, j int) bool {
		di, dj := items[i].IsDir(), items[j].IsDir()
		if di != dj {
			return di
		}
		return strings.ToLower(items[i].Name()) < strings.ToLower(items[j].Name())
	})

	total := len(items)
	truncated := false
	if len(items) > limit {
		items = items[:limit]
		truncated = true
	}

	entries := make([]*pb.LocalFileEntry, 0, len(items))
	for _, it := range items {
		name := it.Name()
		full := filepath.Join(dirPath, name)
		isDir := it.IsDir()
		size := int64(0)
		if !isDir {
			if info, ierr := it.Info(); ierr == nil {
				size = info.Size()
			}
		}
		childRel := name
		if relPrefix != "" {
			childRel = relPrefix + "/" + name
		}
		entries = append(entries, &pb.LocalFileEntry{
			Name:         name,
			RelativePath: childRel,
			LocalPath:    full,
			Size:         size,
			IsDir:        isDir,
			PreviewKind:  Classify(full, isDir, size),
			ImageIndex:   -1,
			MimeType:     MimeType(name),
		})
	}
	return &pb.DirPreview{
		Entries:    entries,
		TotalCount: int32(total),
		Truncated:  truncated,
	}, nil
}

// ReadArchive 只读列出 .zip / .tar / .tar.gz / .tgz 内部的文件清单，不解压落盘。
func ReadArchive(archivePath string, limit int) (*pb.DirPreview, error) {
	if limit <= 0 {
		limit = MaxArchiveEntries
	}
	lower := strings.ToLower(archivePath)
	switch {
	case strings.HasSuffix(lower, ".zip"):
		return readZipListing(archivePath, limit)
	case strings.HasSuffix(lower, ".tar.gz") || strings.HasSuffix(lower, ".tgz"):
		return readTarListing(archivePath, true, limit)
	case strings.HasSuffix(lower, ".tar"):
		return readTarListing(archivePath, false, limit)
	default:
		return nil, errors.New("不支持的压缩包格式")
	}
}

func readZipListing(archivePath string, limit int) (*pb.DirPreview, error) {
	zr, err := zip.OpenReader(archivePath)
	if err != nil {
		return nil, err
	}
	defer zr.Close()

	entries := make([]*pb.LocalFileEntry, 0, min(len(zr.File), limit))
	total := 0
	for _, f := range zr.File {
		name := strings.TrimPrefix(path.Clean(strings.ReplaceAll(f.Name, "\\", "/")), "/")
		if name == "" || name == "." || strings.HasPrefix(name, "__MACOSX/") || name == "__MACOSX" {
			continue
		}
		total++
		if len(entries) >= limit {
			continue
		}
		isDir := f.FileInfo().IsDir() || strings.HasSuffix(f.Name, "/")
		entries = append(entries, &pb.LocalFileEntry{
			Name:        name,
			Size:        int64(f.UncompressedSize64),
			IsDir:       isDir,
			PreviewKind: pb.FilePreviewKind_FILE_PREVIEW_KIND_NONE,
			ImageIndex:  -1,
			MimeType:    MimeType(name),
		})
	}
	sortArchiveEntries(entries)
	return &pb.DirPreview{
		Entries:    entries,
		TotalCount: int32(total),
		Truncated:  total > len(entries),
	}, nil
}

func readTarListing(archivePath string, gz bool, limit int) (*pb.DirPreview, error) {
	f, err := os.Open(archivePath)
	if err != nil {
		return nil, err
	}
	defer f.Close()

	var r io.Reader = f
	if gz {
		gr, err := gzip.NewReader(f)
		if err != nil {
			return nil, err
		}
		defer gr.Close()
		r = gr
	}

	tr := tar.NewReader(r)
	entries := make([]*pb.LocalFileEntry, 0, 64)
	total := 0
	for {
		hdr, err := tr.Next()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			return nil, err
		}
		name := strings.TrimPrefix(path.Clean(strings.ReplaceAll(hdr.Name, "\\", "/")), "/")
		if name == "" || name == "." {
			continue
		}
		total++
		if total > limit*4 {
			// 超大归档不再遍历全量，避免耗时
			break
		}
		if len(entries) >= limit {
			continue
		}
		isDir := hdr.Typeflag == tar.TypeDir
		entries = append(entries, &pb.LocalFileEntry{
			Name:        name,
			Size:        hdr.Size,
			IsDir:       isDir,
			PreviewKind: pb.FilePreviewKind_FILE_PREVIEW_KIND_NONE,
			ImageIndex:  -1,
			MimeType:    MimeType(name),
		})
	}
	sortArchiveEntries(entries)
	return &pb.DirPreview{
		Entries:    entries,
		TotalCount: int32(total),
		Truncated:  total > len(entries),
	}, nil
}

func sortArchiveEntries(entries []*pb.LocalFileEntry) {
	sort.Slice(entries, func(i, j int) bool {
		if entries[i].IsDir != entries[j].IsDir {
			return entries[i].IsDir
		}
		return strings.ToLower(entries[i].Name) < strings.ToLower(entries[j].Name)
	})
}
