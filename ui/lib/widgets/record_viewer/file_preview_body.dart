import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../gen/pasteferry/v1/daemon.pb.dart';
import '../../i18n.dart';
import '../../icons.dart';
import '../../mobile/host.dart';
import '../../platform.dart';
import '../../theme.dart';
import '../../pixel_theme.dart';
import '../../pixel_art.dart';
import '../common.dart';
import '../send_dialog.dart' show revealLabel;
import 'checkerboard.dart';
import 'code_viewer.dart';
import 'fullscreen_image_viewer.dart';
import 'html_viewer.dart';
import 'inline_media_viewer.dart';
import 'inline_pdf_viewer.dart';
import 'markdown_viewer.dart';
import 'table_doc_preview.dart';

typedef FilePreviewLoader = Future<PreviewFileResponse> Function({
  String relativePath,
  int offset,
  int limit,
});

bool isPdfPath(String path) => path.toLowerCase().endsWith('.pdf');

bool isMediaPath(String path) {
  final lower = path.toLowerCase();
  return lower.endsWith('.mp4') ||
      lower.endsWith('.mov') ||
      lower.endsWith('.m4v') ||
      lower.endsWith('.3gp') ||
      lower.endsWith('.3g2') ||
      lower.endsWith('.ts') ||
      lower.endsWith('.mts') ||
      lower.endsWith('.m2ts') ||
      lower.endsWith('.mpg') ||
      lower.endsWith('.mpeg') ||
      lower.endsWith('.webm') ||
      lower.endsWith('.mkv') ||
      lower.endsWith('.avi') ||
      lower.endsWith('.wmv') ||
      lower.endsWith('.mp3') ||
      lower.endsWith('.m4a') ||
      lower.endsWith('.wav') ||
      lower.endsWith('.aif') ||
      lower.endsWith('.aiff') ||
      lower.endsWith('.caf') ||
      lower.endsWith('.aac') ||
      lower.endsWith('.ogg') ||
      lower.endsWith('.flac') ||
      lower.endsWith('.opus') ||
      lower.endsWith('.wma');
}

const Set<String> _skipAutoExpandDirs = {
  '.git',
  '.svn',
  '.hg',
  'node_modules',
  '.venv',
  'venv',
  '__pycache__',
  '.dart_tool',
  '.gradle',
  'build',
  'target',
  'Pods',
};

/// 统一的文件/文件夹（支持一二级自动树形展开）/压缩包/办公文档/表格/PDF/音视频/代码/Markdown/HTML 内联查看器。
/// 复制记录（clip_id）与隔空传送（transfer_id）共用。
class FilePreviewBody extends StatefulWidget {
  const FilePreviewBody({
    super.key,
    required this.entries,
    required this.loadPreview,
    this.ownerKey = '',
    this.compact = false,
    this.autoOpenSingle = false,
    this.onOpenImageIndex,
  });

  final List<LocalFileEntry> entries;
  final FilePreviewLoader loadPreview;
  final String ownerKey;
  final bool compact;

  /// 单个文件直接进入内联预览/播放，不先显示一层文件列表也不画冗余返回面包屑。
  final bool autoOpenSingle;
  final ValueChanged<int>? onOpenImageIndex;

  @override
  State<FilePreviewBody> createState() => _FilePreviewBodyState();
}

class _FilePreviewBodyState extends State<FilePreviewBody> {
  static const _maxAutoLevel1Dirs = 4;
  static const _maxAutoLevel2Dirs = 6;

  final List<({String label, String relPath})> _crumbs = [];
  PreviewFileResponse? _active;
  String? _error;
  bool _loading = false;
  bool _loadingMore = false;
  String _textAccumulated = '';
  int _textNextOffset = 0;
  bool _textTruncated = false;
  int _gen = 0;

  // 树形目录展开状态（按 relativePath 缓存，只读目录元数据，不读文件内容）
  final Set<String> _expandedDirs = {};
  final Set<String> _loadingDirs = {};
  final Map<String, DirPreview> _dirCache = {};
  bool _autoExpandTriggered = false;

  @override
  void initState() {
    super.initState();
    _scheduleAutoExpand();
    _scheduleAutoOpenSingle();
  }

  @override
  void didUpdateWidget(covariant FilePreviewBody old) {
    super.didUpdateWidget(old);
    if (widget.ownerKey.isNotEmpty) {
      if (old.ownerKey != widget.ownerKey) {
        _reset();
      } else if (!_autoExpandTriggered && widget.entries.any((e) => e.isDir && e.relativePath.isNotEmpty)) {
        _scheduleAutoExpand();
      }
    } else if (old.entries.length != widget.entries.length) {
      _reset();
    }
  }

  void _reset() {
    _gen++;
    setState(() {
      _crumbs.clear();
      _active = null;
      _error = null;
      _loading = false;
      _loadingMore = false;
      _textAccumulated = '';
      _textNextOffset = 0;
      _textTruncated = false;
      _expandedDirs.clear();
      _loadingDirs.clear();
      _dirCache.clear();
      _autoExpandTriggered = false;
    });
    _scheduleAutoExpand();
    _scheduleAutoOpenSingle();
  }

  void _scheduleAutoOpenSingle() {
    if (!widget.autoOpenSingle) return;
    if (widget.entries.length != 1) return;
    final only = widget.entries.first;
    if (only.isDir || only.relativePath.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_openEntry(only));
    });
  }

  void _closeActiveFile() {
    _gen++;
    setState(() {
      _crumbs.clear();
      _active = null;
      _error = null;
      _loading = false;
      _loadingMore = false;
      _textAccumulated = '';
      _textNextOffset = 0;
      _textTruncated = false;
    });
  }

  /// 对顶层文件夹自动展开第 1 级和最多 6 个第 2 级子目录（跳过 .git / node_modules 等）。
  void _scheduleAutoExpand() {
    if (widget.compact) return;
    final topDirs = widget.entries
        .where((e) => e.isDir && e.relativePath.isNotEmpty && e.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_DIR)
        .take(_maxAutoLevel1Dirs)
        .toList();
    if (topDirs.isEmpty) return;
    _autoExpandTriggered = true;
    final seq = _gen;
    unawaited(_autoExpandTree(seq, topDirs));
  }

  Future<void> _autoExpandTree(int seq, List<LocalFileEntry> level1Dirs) async {
    var level2Count = 0;
    for (final dir in level1Dirs) {
      if (!mounted || seq != _gen) return;
      final d1 = await _ensureDirLoaded(seq, dir.relativePath, autoExpand: true);
      if (!mounted || seq != _gen || d1 == null) continue;
      for (final child in d1.entries) {
        if (level2Count >= _maxAutoLevel2Dirs) break;
        if (!child.isDir || child.relativePath.isEmpty) continue;
        if (child.previewKind != FilePreviewKind.FILE_PREVIEW_KIND_DIR) continue;
        if (_skipAutoExpandDirs.contains(child.name)) continue;
        level2Count++;
        unawaited(_ensureDirLoaded(seq, child.relativePath, autoExpand: true));
      }
    }
  }

  Future<DirPreview?> _ensureDirLoaded(int seq, String relPath, {bool autoExpand = false}) async {
    if (_dirCache.containsKey(relPath)) {
      if (autoExpand && !_expandedDirs.contains(relPath) && mounted && seq == _gen) {
        setState(() => _expandedDirs.add(relPath));
      }
      return _dirCache[relPath];
    }
    if (_loadingDirs.contains(relPath)) return null;
    if (mounted && seq == _gen) {
      setState(() {
        if (autoExpand) _expandedDirs.add(relPath);
        _loadingDirs.add(relPath);
      });
    }
    try {
      final resp = await widget.loadPreview(relativePath: relPath, offset: 0, limit: 65536);
      if (!mounted || seq != _gen) return null;
      final dir = resp.hasDir() ? resp.dir : null;
      setState(() {
        _loadingDirs.remove(relPath);
        if (dir != null) _dirCache[relPath] = dir;
      });
      return dir;
    } catch (_) {
      if (mounted && seq == _gen) {
        setState(() => _loadingDirs.remove(relPath));
      }
      return null;
    }
  }

  void _toggleDir(LocalFileEntry entry) {
    final rel = entry.relativePath;
    if (rel.isEmpty) return;
    if (_expandedDirs.contains(rel)) {
      setState(() => _expandedDirs.remove(rel));
      return;
    }
    setState(() => _expandedDirs.add(rel));
    if (!_dirCache.containsKey(rel)) {
      unawaited(_ensureDirLoaded(_gen, rel, autoExpand: true));
    }
  }

  Future<void> _openEntry(LocalFileEntry entry) async {
    // 文件夹在树形列表里直接原地折叠/展开
    if (entry.isDir && entry.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_DIR && entry.relativePath.isNotEmpty) {
      _toggleDir(entry);
      return;
    }

    // 顶层多图记录里的图片直接交给外层多图看图器（支持翻页）
    if (_crumbs.isEmpty &&
        entry.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_IMAGE &&
        entry.imageIndex >= 0 &&
        widget.onOpenImageIndex != null) {
      widget.onOpenImageIndex!(entry.imageIndex);
      return;
    }

    if (entry.relativePath.isEmpty) {
      // 压缩包内的条目（只读清单，未解压落盘）不能再钻取
      return;
    }

    final seq = ++_gen;
    final parts = entry.relativePath.split('/').where((p) => p.isNotEmpty && !p.startsWith('#')).toList();
    final crumbs = <({String label, String relPath})>[];
    var acc = '';
    for (var i = 0; i < parts.length; i++) {
      acc = acc.isEmpty ? parts[i] : '$acc/${parts[i]}';
      crumbs.add((label: parts[i], relPath: i == parts.length - 1 ? entry.relativePath : acc));
    }

    setState(() {
      _loading = true;
      _error = null;
      _crumbs
        ..clear()
        ..addAll(crumbs);
    });
    try {
      final resp = await widget.loadPreview(relativePath: entry.relativePath, offset: 0, limit: 65536);
      if (!mounted || seq != _gen) return;
      setState(() {
        _active = resp;
        _loading = false;
        if (resp.hasText()) {
          _textAccumulated = resp.text.content;
          _textNextOffset = resp.text.nextOffset.toInt();
          _textTruncated = resp.text.truncated;
        }
      });
    } catch (e) {
      if (!mounted || seq != _gen) return;
      setState(() {
        _error = AppState.describeError(e);
        _loading = false;
      });
    }
  }

  Future<void> _loadMoreText() async {
    if (_loadingMore || !_textTruncated || _crumbs.isEmpty) return;
    final seq = _gen;
    setState(() => _loadingMore = true);
    try {
      final resp = await widget.loadPreview(
        relativePath: _crumbs.last.relPath,
        offset: _textNextOffset,
        limit: 65536,
      );
      if (!mounted || seq != _gen) return;
      setState(() {
        if (resp.hasText()) {
          _textAccumulated += resp.text.content;
          _textNextOffset = resp.text.nextOffset.toInt();
          _textTruncated = resp.text.truncated;
        } else {
          _textTruncated = false;
        }
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted || seq != _gen) return;
      setState(() => _loadingMore = false);
      showToast(context, AppState.describeError(e), error: true);
    }
  }

  Future<void> _openExternally(String localPath) async {
    final l = context.l10n;
    if (localPath.isEmpty) {
      showToast(context, l.previewFileMoved, error: true);
      return;
    }
    if (Platform.isAndroid) {
      try {
        await Host.openFile(localPath);
      } on PlatformException catch (e) {
        if (!mounted) return;
        showToast(context, e.code == 'no_app' ? l.previewNoApp : (e.message ?? l.previewNoApp), error: true);
      } catch (e) {
        if (mounted) showToast(context, AppState.describeError(e), error: true);
      }
      return;
    }
    final ok = await openFile(localPath);
    if (!ok && mounted) showToast(context, l.previewNoApp, error: true);
  }

  @override
  Widget build(BuildContext context) {
    if (_crumbs.isEmpty) {
      if (widget.autoOpenSingle && widget.entries.length == 1 && !widget.entries.first.isDir) {
        return const Padding(
          padding: EdgeInsets.all(Insets.xl),
          child: Center(child: ThemedSpinner(strokeWidth: 2)),
        );
      }
      return _treeCard(context, widget.entries);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.autoOpenSingle) ...[
          _breadcrumbBar(context),
          const SizedBox(height: Insets.sm),
        ],
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(Insets.xl),
            child: Center(child: ThemedSpinner(strokeWidth: 2)),
          )
        else if (_error != null)
          _noticeBox(context, _error!)
        else if (_active != null)
          _activeContent(context, _active!),
      ],
    );
  }

  Widget _breadcrumbBar(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          TextButton.icon(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
            ),
            onPressed: _closeActiveFile,
            icon: DirectionalIcon(AppIcons.chevronLeft, size: 14),
            label: Text(l.previewBackToList),
          ),
          for (var i = 0; i < _crumbs.length; i++) ...[
            Text(' / ', style: context.text.bodySmall?.copyWith(color: p.textFaint)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: Text(
                _crumbs[i].label,
                style: context.text.labelMedium?.copyWith(
                  color: i == _crumbs.length - 1 ? p.text : p.textDim,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _activeContent(BuildContext context, PreviewFileResponse resp) {
    final l = context.l10n;
    final p = context.palette;

    if (resp.hasDir()) {
      final dir = resp.dir;
      if (dir.entries.isEmpty) return _noticeBox(context, l.previewEmptyFolder);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _treeCard(context, dir.entries, allowExpand: false),
          if (dir.truncated) ...[
            const SizedBox(height: Insets.xs),
            Text(
              l.detailMoreFiles(dir.totalCount - dir.entries.length),
              style: context.text.bodySmall?.copyWith(color: p.textDim),
            ),
          ],
        ],
      );
    }

    if (resp.hasImage()) {
      final imgPath = resp.image.path;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () => showFullScreenImage(context, filePath: imgPath, title: resp.name),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.shape.sm),
              child: Checkerboard(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: widget.compact ? 220 : 360),
                  child: Image.file(
                    File(imgPath),
                    fit: BoxFit.contain,
                    cacheWidth: 1440,
                    errorBuilder: (_, _, _) => _noticeBox(context, l.previewUnreadable),
                  ),
                ),
              ),
            ),
          ),
          if (!widget.compact) ...[
            const SizedBox(height: Insets.sm),
            _fileActionBar(context, resp.localPath),
          ],
        ],
      );
    }

    if (resp.hasTable()) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TablePreviewView(
            table: resp.table,
            localPath: resp.localPath,
            compact: widget.compact,
          ),
          if (!widget.compact) ...[
            const SizedBox(height: Insets.sm),
            _fileActionBar(context, resp.localPath),
          ],
        ],
      );
    }

    if (resp.hasDocument()) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DocumentPreviewView(
            doc: resp.document,
            localPath: resp.localPath,
            compact: widget.compact,
            onTapCover: (cover) => showFullScreenImage(context, filePath: cover, title: resp.name),
          ),
          if (!widget.compact) ...[
            const SizedBox(height: Insets.sm),
            _fileActionBar(context, resp.localPath),
          ],
        ],
      );
    }

    if (resp.hasText()) {
      if (resp.text.isBinary) {
        return _unsupportedCard(context, resp, l.previewBinaryUnsupported);
      }
      Widget viewer;
      if (isMarkdownFileName(resp.name)) {
        viewer = MarkdownDualPreview(
          content: _textAccumulated,
          fileName: resp.name,
          compact: widget.compact,
          maxHeight: widget.compact ? 220 : 420,
        );
      } else if (isHtmlFileName(resp.name) || isSvgFileName(resp.name)) {
        viewer = HtmlDualPreview(
          html: _textAccumulated,
          filePath: resp.localPath,
          fileName: resp.name,
          isSvg: isSvgFileName(resp.name),
          compact: widget.compact,
          maxHeight: widget.compact ? 220 : 420,
        );
      } else {
        viewer = CodeEditorPreview(
          code: _textAccumulated,
          fileName: resp.name,
          showToolbar: !widget.compact,
          maxHeight: widget.compact ? 220 : 400,
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          viewer,
          if (_textTruncated && !widget.compact) ...[
            const SizedBox(height: Insets.xs),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: _loadingMore ? null : _loadMoreText,
                child: Text(_loadingMore ? l.previewDownloading : l.previewLoadMore),
              ),
            ),
          ],
          if (!widget.compact) ...[
            const SizedBox(height: Insets.sm),
            _fileActionBar(context, resp.localPath),
          ],
        ],
      );
    }

    if (resp.localPath.isNotEmpty && isPdfPath(resp.name)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InlinePdfViewer(
            localPath: resp.localPath,
            compact: widget.compact,
            onTapFullScreen: (img) => showFullScreenImage(context, filePath: img, title: resp.name),
          ),
          if (!widget.compact) ...[
            const SizedBox(height: Insets.sm),
            _fileActionBar(context, resp.localPath),
          ],
        ],
      );
    }

    if (resp.localPath.isNotEmpty && isMediaPath(resp.name)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InlineMediaViewer(
            localPath: resp.localPath,
            fileName: resp.name,
            compact: widget.compact,
          ),
          if (!widget.compact) ...[
            const SizedBox(height: Insets.sm),
            _fileActionBar(context, resp.localPath),
          ],
        ],
      );
    }

    return _unsupportedCard(context, resp, l.previewNoInline);
  }

  Widget _unsupportedCard(BuildContext context, PreviewFileResponse resp, String hint) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (resp.localPath.isNotEmpty)
          NativeFilePreviewBanner(
            localPath: resp.localPath,
            onTapImage: (img) => showFullScreenImage(context, filePath: img, title: resp.name),
          ),
        Container(
          padding: const EdgeInsets.all(Insets.lg),
          decoration: BoxDecoration(
            color: p.fill,
            borderRadius: BorderRadius.circular(context.shape.sm),
            border: Border.all(color: p.border),
          ),
          child: Column(
            children: [
              Icon(AppIcons.doc, size: 32, color: p.textDim),
              const SizedBox(height: Insets.sm),
              Text(resp.name, style: context.text.labelLarge, textAlign: TextAlign.center),
              if (resp.size > 0) ...[
                const SizedBox(height: 2),
                Text(humanBytes(resp.size.toInt()), style: context.text.bodySmall),
              ],
              const SizedBox(height: Insets.sm),
              Text(hint, style: context.text.bodySmall?.copyWith(color: p.textDim), textAlign: TextAlign.center),
              if (!widget.compact && resp.localPath.isNotEmpty) ...[
                const SizedBox(height: Insets.md),
                _fileActionBar(context, resp.localPath, centered: true),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _fileActionBar(BuildContext context, String localPath, {bool centered = false}) {
    final l = context.l10n;
    if (localPath.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      spacing: Insets.sm,
      runSpacing: Insets.xs,
      children: [
        if (Platform.isMacOS)
          OutlinedButton.icon(
            onPressed: () => quickLookFiles([localPath]),
            icon: Icon(AppIcons.eye, size: 16),
            label: Text(l.previewQuickLook),
          ),
        OutlinedButton.icon(
          onPressed: () => _openExternally(localPath),
          icon: Icon(AppIcons.openExternal, size: 16),
          label: Text(l.previewOpenFile),
        ),
        if (!Platform.isAndroid)
          OutlinedButton.icon(
            onPressed: () => revealFile(localPath),
            icon: Icon(AppIcons.folder, size: 16),
            label: Text(revealLabel(l)),
          ),
      ],
    );
  }

  /// 渲染带一、二级自动展开能力的树形文件列表。
  Widget _treeCard(BuildContext context, List<LocalFileEntry> roots, {bool allowExpand = true}) {
    final p = context.palette;
    final l = context.l10n;
    if (roots.isEmpty) return _noticeBox(context, l.previewEmptyFolder);

    final rows = <Widget>[];

    void addEntries(List<LocalFileEntry> list, int depth) {
      for (final e in list) {
        if (rows.isNotEmpty) {
          rows.add(ThemedDivider(indent: Insets.lg + depth * 18.0, height: 1));
        }
        final isExpandableDir = allowExpand &&
            !widget.compact &&
            e.isDir &&
            e.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_DIR &&
            e.relativePath.isNotEmpty;
        final expanded = isExpandableDir && _expandedDirs.contains(e.relativePath);
        final loading = isExpandableDir && _loadingDirs.contains(e.relativePath);
        rows.add(
          _entryRow(
            context,
            e,
            depth: depth,
            isExpandableDir: isExpandableDir,
            expanded: expanded,
            loadingDir: loading,
          ),
        );
        if (expanded) {
          final cached = _dirCache[e.relativePath];
          if (cached != null) {
            if (cached.entries.isEmpty) {
              rows.add(
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    Insets.md + (depth + 1) * 18.0 + 24,
                    6,
                    Insets.md,
                    6,
                  ),
                  child: Text(l.previewEmptyFolder, style: context.text.bodySmall?.copyWith(color: p.textFaint)),
                ),
              );
            } else {
              addEntries(cached.entries, depth + 1);
              if (cached.truncated) {
                rows.add(
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      Insets.md + (depth + 1) * 18.0 + 24,
                      6,
                      Insets.md,
                      6,
                    ),
                    child: Text(
                      l.detailMoreFiles(cached.totalCount - cached.entries.length),
                      style: context.text.bodySmall?.copyWith(color: p.textFaint),
                    ),
                  ),
                );
              }
            }
          }
        }
      }
    }

    addEntries(roots, 0);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: rows,
      ),
    );
  }

  Widget _entryRow(
    BuildContext context,
    LocalFileEntry e, {
    required int depth,
    required bool isExpandableDir,
    required bool expanded,
    required bool loadingDir,
  }) {
    final p = context.palette;
    final clickable = e.relativePath.isNotEmpty && !widget.compact;
    final icon = switch (e.previewKind) {
      FilePreviewKind.FILE_PREVIEW_KIND_DIR => AppIcons.folder,
      FilePreviewKind.FILE_PREVIEW_KIND_IMAGE => AppIcons.photo,
      FilePreviewKind.FILE_PREVIEW_KIND_ARCHIVE => AppIcons.archive,
      FilePreviewKind.FILE_PREVIEW_KIND_MEDIA => Icons.play_circle_outline_rounded,
      FilePreviewKind.FILE_PREVIEW_KIND_PDF ||
      FilePreviewKind.FILE_PREVIEW_KIND_TEXT ||
      FilePreviewKind.FILE_PREVIEW_KIND_DOCUMENT ||
      FilePreviewKind.FILE_PREVIEW_KIND_TABLE => AppIcons.docRichtext,
      _ => e.isDir ? AppIcons.folder : AppIcons.doc,
    };
    final indent = (depth * 18.0).clamp(0.0, 90.0);

    return InkWell(
      onTap: clickable ? () => _openEntry(e) : null,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          Insets.md + indent,
          Platform.isAndroid ? Insets.md : Insets.sm - 1,
          Insets.md,
          Platform.isAndroid ? Insets.md : Insets.sm - 1,
        ),
        child: Row(
          children: [
            if (isExpandableDir) ...[
              SizedBox(
                width: 18,
                child: loadingDir
                    ? const SizedBox.square(dimension: 12, child: ThemedSpinner(strokeWidth: 1.5))
                    : Icon(
                        expanded ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_right_rounded,
                        size: 16,
                        color: p.textDim,
                      ),
              ),
              const SizedBox(width: 2),
            ],
            if (e.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_IMAGE &&
                e.localPath.isNotEmpty &&
                File(e.localPath).existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox.square(
                  dimension: 26,
                  child: Image.file(
                    File(e.localPath),
                    fit: BoxFit.cover,
                    cacheWidth: 96,
                    errorBuilder: (_, _, _) => Icon(icon, size: 17, color: p.textDim),
                  ),
                ),
              )
            else
              SizedBox.square(
                dimension: 26,
                child: Center(
                  child: Icon(
                    icon,
                    size: 17,
                    color: e.isDir ? p.accent.withValues(alpha: 0.85) : p.textDim,
                  ),
                ),
              ),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Text(
                e.isDir ? '${e.name}/' : e.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(
                  fontWeight: e.isDir ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
            if (e.size > 0 && !e.isDir) ...[
              const SizedBox(width: Insets.sm),
              Text(humanBytes(e.size.toInt()), style: context.text.bodySmall?.copyWith(color: p.textDim)),
            ],
            if (clickable && !isExpandableDir) ...[
              const SizedBox(width: Insets.xs),
              DirectionalIcon(AppIcons.chevronRight, size: 15, color: p.textFaint),
            ],
          ],
        ),
      ),
    );
  }

  Widget _noticeBox(BuildContext context, String text) => Container(
        padding: const EdgeInsets.all(Insets.lg),
        decoration: BoxDecoration(
          color: context.palette.fill,
          borderRadius: BorderRadius.circular(context.shape.sm),
          border: Border.all(color: context.palette.border),
        ),
        child: Text(text, style: context.text.bodySmall?.copyWith(color: context.palette.textDim), textAlign: TextAlign.center),
      );
}
