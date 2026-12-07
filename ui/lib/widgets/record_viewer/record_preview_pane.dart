import 'dart:io';

import 'package:file_selector/file_selector.dart' show getSaveLocation;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_state.dart';
import '../../gen/pasteferry/v1/daemon.pb.dart';
import '../../i18n.dart';
import '../../icons.dart';
import '../../main.dart' show AppScope;
import '../../mobile/host.dart';
import '../../platform.dart';
import '../../records.dart';
import '../../theme.dart';
import '../../pixel_theme.dart';
import '../../pixel_art.dart';
import '../common.dart';
import '../favorite_actions.dart';
import '../record_hover.dart';
import '../send_dialog.dart' show revealLabel;
import 'checkerboard.dart';
import 'code_viewer.dart';
import 'file_preview_body.dart';
import 'fullscreen_image_viewer.dart';
import 'html_viewer.dart';
import 'inline_media_viewer.dart';
import 'inline_pdf_viewer.dart';
import 'markdown_viewer.dart';
import 'meta_grid.dart';
import 'preview_toolbar.dart';
import 'smart_text.dart';
import 'table_doc_preview.dart';

/// 窄窗口 / 全屏弹窗模式打开统一查看器（替代旧的仅图片弹窗）。
Future<void> showRecordViewerDialog(
  BuildContext context,
  String clipId, {
  String? highlight,
}) => PreviewLifecycle.runWithModalOverlay<void>(
  () => showDialog<void>(
    context: context,
    builder: (_) => RecordViewerDialog(clipId: clipId, highlight: highlight),
  ),
);

/// 隔空传送已完成传输的文件查看弹窗（桌面端用；Android 可跳独立页或用同一主体）。
Future<void> showTransferViewerDialog(BuildContext context, Transfer transfer) =>
    PreviewLifecycle.runWithModalOverlay<void>(
      () => showDialog<void>(
        context: context,
        builder: (_) => TransferViewerDialog(transfer: transfer),
      ),
    );

class RecordViewerDialog extends StatelessWidget {
  const RecordViewerDialog({super.key, required this.clipId, this.highlight});

  final String clipId;
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final record = state.recordById(clipId);
    final window = MediaQuery.sizeOf(context);
    final dialog = Dialog(
      insetPadding: EdgeInsets.zero,
      child: SizedBox(
        width: (window.width * 0.82).clamp(320.0, 1180.0),
        height: (window.height * 0.82).clamp(300.0, 860.0),
        child: record == null
            ? Center(child: Text(context.l10n.previewDeleted, style: context.text.bodyMedium))
            : RecordPreviewPane(
                record: record,
                details: state,
                highlight: highlight,
                inDialog: true,
                onClose: () => Navigator.pop(context),
              ),
      ),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.pop(context),
      },
      child: Focus(autofocus: true, child: dialog),
    );
  }
}

class TransferViewerDialog extends StatefulWidget {
  const TransferViewerDialog({super.key, required this.transfer});

  final Transfer transfer;

  @override
  State<TransferViewerDialog> createState() => _TransferViewerDialogState();
}

class _TransferViewerDialogState extends State<TransferViewerDialog> {
  Future<PreviewFileResponse>? _top;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _top ??= AppScope.read(context).previewTransferFile(widget.transfer.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final l = context.l10n;
    final t = widget.transfer;
    final window = MediaQuery.sizeOf(context);
    return Dialog(
      insetPadding: EdgeInsets.zero,
      child: SizedBox(
        width: (window.width * 0.78).clamp(320.0, 960.0),
        height: (window.height * 0.78).clamp(280.0, 780.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(Insets.xl, Insets.md, Insets.md, Insets.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.items.isEmpty ? l.navSend : t.items.first.name,
                          style: context.text.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${t.deviceName} · ${humanBytes(t.totalBytes.toInt())}',
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.closePreview,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(AppIcons.xmark),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<PreviewFileResponse>(
                future: _top,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(Insets.xl),
                        child: Text(AppState.describeError(snap.error!), style: context.text.bodyMedium),
                      ),
                    );
                  }
                  if (!snap.hasData) return const Center(child: ThemedSpinner(strokeWidth: 2));
                  final entries = snap.data!.hasDir() ? snap.data!.dir.entries : const <LocalFileEntry>[];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(Insets.lg),
                    child: FilePreviewBody(
                      ownerKey: 'transfer:${t.id}',
                      entries: entries,
                      loadPreview: ({String relativePath = '', int offset = 0, int limit = 65536}) =>
                          state.previewTransferFile(t.id, relativePath: relativePath, offset: offset, limit: limit),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 跨端统一记录详情与预览面板：
/// - 桌面宽屏右侧分栏（默认）
/// - 桌面窄屏弹窗（inDialog = true）
/// - 桌面快捷粘贴窗口右侧精简预览（compact = true, readOnly = true）
/// - Android 详情页内容主体（mobile = true，由外层提供 AppBar 与底部操作栏）
class RecordPreviewPane extends StatefulWidget {
  const RecordPreviewPane({
    super.key,
    required this.record,
    required this.details,
    this.highlight,
    this.compact = false,
    this.inDialog = false,
    this.mobile = false,
    this.onClose,
    this.onExpandDialog,
    this.onDownload,
    this.downloadProgress,
    this.onOpenImageFullScreen,
  });

  final ClipRecord record;
  final RecordDetails details;
  final String? highlight;
  final bool compact;
  final bool inDialog;
  final bool mobile;
  final VoidCallback? onClose;
  final VoidCallback? onExpandDialog;
  final Future<void> Function()? onDownload;
  final double? downloadProgress;
  final void Function(int index, int count)? onOpenImageFullScreen;

  @override
  State<RecordPreviewPane> createState() => _RecordPreviewPaneState();
}

class _RecordPreviewPaneState extends State<RecordPreviewPane> {
  static const _pageLimit = 65536;

  int _gen = 0;
  ClipDetail? _detail;
  String? _detailError;
  bool _loadingDetail = false;
  bool _loadingMoreText = false;
  String _fullText = '';
  bool _textTruncated = false;

  // 单文件内联预览记忆化状态（杜绝在 build 内新建 Future 导致的抖动重渲染）
  String _singleFileKey = '';
  PreviewFileResponse? _singleFilePreview;
  bool _loadingSingleFile = false;
  String _singleTextAccumulated = '';
  int _singleTextNextOffset = 0;
  bool _singleTextTruncated = false;
  bool _loadingMoreSingleText = false;

  // 文本子模式开关
  bool _wrapLines = true;
  bool _monospace = false;
  bool _formatJson = true;
  bool _metaExpanded = false;
  final ScrollController _textScroll = ScrollController();

  // 图片状态
  int _imgIndex = 0;
  int _imgCount = 1;
  String _imgName = '';
  String? _imgPath;
  bool _loadingImg = false;
  String? _imgError;
  bool _checkerboard = true;
  bool _downloading = false;
  String? _downloadError;

  @override
  void initState() {
    super.initState();
    _loadForRecord();
  }

  @override
  void didUpdateWidget(covariant RecordPreviewPane old) {
    super.didUpdateWidget(old);
    // 仅在记录 ID 或下载状态变化时重载；收藏星标切换不重置内容避免预览闪烁
    if (old.record.id != widget.record.id || old.record.status != widget.record.status) {
      _loadForRecord();
    }
  }

  @override
  void dispose() {
    if (_imgPath != null && _imgPath!.isNotEmpty) {
      FileImage(File(_imgPath!)).evict();
    }
    _textScroll.dispose();
    super.dispose();
  }

  void _loadForRecord() {
    final prevImg = _imgPath;
    if (prevImg != null && prevImg.isNotEmpty) {
      FileImage(File(prevImg)).evict();
    }
    final seq = ++_gen;
    final r = widget.record;
    setState(() {
      _detail = null;
      _detailError = null;
      _loadingDetail = true;
      _loadingMoreText = false;
      _fullText = r.textPreview;
      _textTruncated = false;
      _formatJson = true;
      _metaExpanded = false;
      _singleFileKey = '';
      _singleFilePreview = null;
      _loadingSingleFile = false;
      _singleTextAccumulated = '';
      _singleTextNextOffset = 0;
      _singleTextTruncated = false;
      _loadingMoreSingleText = false;
      _imgIndex = 0;
      _imgCount = r.imageCount > 0 ? r.imageCount : 1;
      _imgName = '';
      _imgPath = null;
      _imgError = null;
      _loadingImg = false;
      _downloadError = null;
    });

    if (r.status == ClipStatus.CLIP_STATUS_EXPIRED) {
      setState(() => _loadingDetail = false);
      return;
    }

    _fetchDetail(seq, r);
    if (r.status == ClipStatus.CLIP_STATUS_READY && r.imageCount > 0) {
      _fetchImage(seq, r.id, 0);
    }
  }

  Future<void> _fetchDetail(int seq, ClipRecord r) async {
    try {
      final d = await widget.details.clipDetailPage(
        r.id,
        textOffset: 0,
        textLimit: _pageLimit,
        includeHtml: r.kind == ClipKind.CLIP_KIND_HTML,
      );
      if (!mounted || seq != _gen) return;
      final txt = d.text.isNotEmpty ? d.text : r.textPreview;
      setState(() {
        _detail = d;
        _fullText = txt;
        _textTruncated = d.textTruncated || d.textLength > txt.runes.length;
        _monospace = looksLikeCode(txt) || tryFormatJson(txt) != null;
        _loadingDetail = false;
      });
      _maybeFetchSingleFilePreview(seq, r, d);
    } catch (e) {
      if (!mounted || seq != _gen) return;
      // 兼容旧版 daemon（退回基础 clipDetail）
      try {
        final d = await widget.details.clipDetail(r.id);
        if (!mounted || seq != _gen) return;
        setState(() {
          _detail = d;
          _fullText = d.text.isNotEmpty ? d.text : r.textPreview;
          _textTruncated = d.textLength > _fullText.runes.length;
          _loadingDetail = false;
        });
      } catch (e2) {
        if (!mounted || seq != _gen) return;
        setState(() {
          _detailError = AppState.describeError(e2);
          _loadingDetail = false;
        });
      }
    }
  }

  bool _shouldAutoInlineEntry(LocalFileEntry entry) {
    if (entry.isDir || entry.relativePath.isEmpty) return false;
    if (entry.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_IMAGE) return false;
    if (entry.previewKind != FilePreviewKind.FILE_PREVIEW_KIND_NONE) return true;
    return isPdfPath(entry.name) || isMediaPath(entry.name);
  }

  void _maybeFetchSingleFilePreview(int seq, ClipRecord r, ClipDetail d) {
    if (r.kind != ClipKind.CLIP_KIND_FILE || r.status != ClipStatus.CLIP_STATUS_READY) return;
    if (d.files.length != 1) return;
    final entry = d.files.first;
    if (!_shouldAutoInlineEntry(entry)) return;
    final key = '${r.id}|${entry.relativePath}|${r.status}';
    if (_singleFileKey == key && (_singleFilePreview != null || _loadingSingleFile)) return;
    _singleFileKey = key;
    // PDF 与音视频直接用 localPath 驱动原生内联组件，无需额外 RPC 往返
    if ((entry.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_PDF ||
            entry.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_MEDIA ||
            isPdfPath(entry.name) ||
            isMediaPath(entry.name)) &&
        entry.localPath.isNotEmpty) {
      return;
    }
    _fetchSingleFilePreview(seq, r.id, entry);
  }

  Future<void> _fetchSingleFilePreview(int seq, String clipId, LocalFileEntry entry) async {
    setState(() {
      _loadingSingleFile = true;
      _singleFilePreview = null;
    });
    try {
      final resp = await widget.details.previewClipFile(
        clipId,
        relativePath: entry.relativePath,
        offset: 0,
        limit: _pageLimit,
      );
      if (!mounted || seq != _gen) return;
      setState(() {
        _singleFilePreview = resp;
        _loadingSingleFile = false;
        if (resp.hasText()) {
          _singleTextAccumulated = resp.text.content;
          _singleTextNextOffset = resp.text.nextOffset.toInt();
          _singleTextTruncated = resp.text.truncated;
        }
      });
    } catch (_) {
      if (!mounted || seq != _gen) return;
      setState(() {
        _singleFilePreview = null;
        _loadingSingleFile = false;
      });
    }
  }

  Future<void> _loadMoreSingleFileText(String relPath) async {
    if (_loadingMoreSingleText || !_singleTextTruncated) return;
    final seq = _gen;
    setState(() => _loadingMoreSingleText = true);
    try {
      final resp = await widget.details.previewClipFile(
        widget.record.id,
        relativePath: relPath,
        offset: _singleTextNextOffset,
        limit: _pageLimit,
      );
      if (!mounted || seq != _gen) return;
      setState(() {
        if (resp.hasText()) {
          _singleTextAccumulated += resp.text.content;
          _singleTextNextOffset = resp.text.nextOffset.toInt();
          _singleTextTruncated = resp.text.truncated;
        } else {
          _singleTextTruncated = false;
        }
        _loadingMoreSingleText = false;
      });
    } catch (e) {
      if (!mounted || seq != _gen) return;
      setState(() => _loadingMoreSingleText = false);
      showToast(context, AppState.describeError(e), error: true);
    }
  }

  Future<void> _loadMoreText() async {
    if (_loadingMoreText || !_textTruncated) return;
    final seq = _gen;
    final offset = _fullText.runes.length;
    setState(() => _loadingMoreText = true);
    try {
      final d = await widget.details.clipDetailPage(
        widget.record.id,
        textOffset: offset,
        textLimit: _pageLimit,
      );
      if (!mounted || seq != _gen) return;
      setState(() {
        _fullText += d.text;
        _textTruncated = d.textTruncated && d.text.isNotEmpty;
        _loadingMoreText = false;
      });
    } catch (e) {
      if (!mounted || seq != _gen) return;
      setState(() => _loadingMoreText = false);
      showToast(context, AppState.describeError(e), error: true);
    }
  }

  Future<void> _fetchImage(int seq, String clipId, int index) async {
    setState(() {
      _loadingImg = true;
      _imgError = null;
    });
    try {
      final resp = await widget.details.imagePreview(clipId, index: index);
      if (!mounted || seq != _gen) return;
      setState(() {
        _imgPath = resp.path;
        _imgName = resp.name;
        _imgCount = resp.count < 1 ? 1 : resp.count;
        _imgIndex = index.clamp(0, _imgCount - 1);
        _loadingImg = false;
      });
    } catch (e) {
      if (!mounted || seq != _gen) return;
      setState(() {
        _imgError = AppState.describeError(e);
        _loadingImg = false;
      });
    }
  }

  void _stepImage(int delta) {
    if (_imgCount < 2) return;
    var next = (_imgIndex + delta) % _imgCount;
    if (next < 0) next += _imgCount;
    _fetchImage(_gen, widget.record.id, next);
  }

  Future<void> _triggerDownload() async {
    if (_downloading) return;
    setState(() {
      _downloading = true;
      _downloadError = null;
    });
    try {
      if (widget.onDownload != null) {
        await widget.onDownload!();
      } else if (!widget.compact) {
        final state = AppScope.read(context);
        if (widget.record.favorite) {
          await state.setFavorite(widget.record.id, true);
        } else {
          await state.fetchImagePreview(widget.record.id);
        }
      }
    } catch (e) {
      if (mounted) setState(() => _downloadError = AppState.describeError(e));
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  void _openFullScreenImage(int index) {
    if (widget.onOpenImageFullScreen != null) {
      widget.onOpenImageFullScreen!(index, _imgCount);
      return;
    }
    showFullScreenImage(
      context,
      clipId: widget.record.id,
      details: widget.details,
      initialIndex: index,
      totalCount: _imgCount,
      title: _imgName.isNotEmpty ? _imgName : contentTitle(widget.record),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final p = context.palette;
    final isRichHtml = r.kind == ClipKind.CLIP_KIND_HTML &&
        (_detail?.html.isNotEmpty ?? false) &&
        isRichHtmlSnippet(_detail!.html);
    final treatAsPlainText = r.kind == ClipKind.CLIP_KIND_TEXT || (r.kind == ClipKind.CLIP_KIND_HTML && !isRichHtml);
    final formattedJson = (treatAsPlainText && !r.isLink) ? tryFormatJson(_fullText) : null;
    final parsedColor = (treatAsPlainText && !r.isLink) ? ParsedColor.tryParse(_fullText) : null;
    final parsedUrl = r.isLink ? ParsedUrl.tryParse(_fullText) : null;
    final isMarkdownText = treatAsPlainText &&
        !r.isLink &&
        parsedColor == null &&
        formattedJson == null &&
        looksLikeMarkdown(_fullText);

    final subtype = parsedColor != null
        ? 'Color'
        : formattedJson != null
            ? 'JSON'
            : isMarkdownText
                ? 'Markdown'
                : null;
    final metaEntries = buildRecordMetaEntries(context, r, _detail, extraSubtype: subtype);

    if (widget.mobile) {
      return ListView(
        padding: const EdgeInsets.all(Insets.lg),
        children: [
          Text(
            '${recordSource(r)} · ${_exactTime(r)}',
            style: context.text.bodySmall?.copyWith(color: p.textDim),
          ),
          const SizedBox(height: Insets.md),
          _stage(
            context,
            r,
            parsedColor: parsedColor,
            formattedJson: formattedJson,
            parsedUrl: parsedUrl,
            isMarkdownText: isMarkdownText,
            isRichHtml: isRichHtml,
            expand: false,
          ),
          const SizedBox(height: Insets.lg),
          RecordMetaGrid(entries: metaEntries, compact: false),
        ],
      );
    }

    // 桌面端单滚动舞台架构：外层绝不嵌套 ListView，预览舞台独占 Expanded 区域，彻底根除双滚动条与滚动卡顿；
    // 图片记录使用专属紧凑图片舞台 + 常驻 3 列详情卡片 + 另存为与设备状态区
    final isDedicatedImageInspector = !widget.compact &&
        r.status == ClipStatus.CLIP_STATUS_READY &&
        (r.kind == ClipKind.CLIP_KIND_IMAGE ||
            (r.kind == ClipKind.CLIP_KIND_FILE && r.imageCount == 1 && r.items.length == 1));
    final stagePad = widget.compact ? Insets.md : Insets.lg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context, r, subtype: subtype, isRichHtml: isRichHtml),
        Divider(height: 1, color: p.border),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(stagePad, stagePad - 2, stagePad, Insets.sm),
            child: _stage(
              context,
              r,
              parsedColor: parsedColor,
              formattedJson: formattedJson,
              parsedUrl: parsedUrl,
              isMarkdownText: isMarkdownText,
              isRichHtml: isRichHtml,
              expand: true,
              metaEntries: metaEntries,
            ),
          ),
        ),
        if (!widget.compact && !isDedicatedImageInspector && metaEntries.isNotEmpty)
          _compactMetaStrip(context, metaEntries),
        if (!widget.compact) ...[
          Divider(height: 1, color: p.border),
          _desktopActionBar(context, r, formattedJson: formattedJson),
        ],
      ],
    );
  }

  /// 桌面端一行极简元信息摘要条（点击可按需展开完整卡片），把主视野留给内容预览。
  Widget _compactMetaStrip(BuildContext context, List<MetaEntry> entries) {
    final p = context.palette;
    final l = context.l10n;
    // 摘要条优先展示大小、尺寸、路径、保留期，去掉与顶栏重复的「类型/来源」
    final summary = entries
        .where((e) => e.label != l.previewMetaType && e.label != l.previewMetaSource)
        .map((e) => e.value)
        .take(4)
        .join(' · ');
    final summaryText = summary.isNotEmpty ? summary : entries.map((e) => e.value).take(3).join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_metaExpanded)
          Container(
            margin: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.xs),
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
            decoration: BoxDecoration(
              color: p.fill,
              borderRadius: BorderRadius.circular(context.shape.sm),
              border: Border.all(color: p.border),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final cols = box.maxWidth >= 320 ? 2 : 1;
                const gap = 12.0;
                final cellW = (box.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: 6,
                  children: [
                    for (final e in entries)
                      SizedBox(
                        width: cellW,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              e.label,
                              style: context.text.labelSmall?.copyWith(color: p.textFaint),
                            ),
                            const SizedBox(width: Insets.sm),
                            Expanded(
                              child: SelectableText(
                                e.value,
                                maxLines: 1,
                                style: context.text.bodySmall?.copyWith(
                                  color: p.text,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            hoverColor: p.fill.withValues(alpha: 0.85),
            highlightColor: p.accent.withValues(alpha: 0.08),
            onTap: () => setState(() => _metaExpanded = !_metaExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      summaryText,
                      style: context.text.bodySmall?.copyWith(color: p.textFaint),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: Insets.sm),
                  Icon(
                    _metaExpanded ? Icons.keyboard_arrow_down_rounded : Icons.info_outline_rounded,
                    size: 15,
                    color: p.textFaint,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _header(BuildContext context, ClipRecord r, {String? subtype, required bool isRichHtml}) {
    final p = context.palette;
    final l = context.l10n;
    final typeText = switch (r.kind) {
      _ when r.isLink => l.filterLink,
      ClipKind.CLIP_KIND_IMAGE => l.filterImage,
      ClipKind.CLIP_KIND_FILE => l.filterFile,
      ClipKind.CLIP_KIND_HTML when isRichHtml => 'HTML',
      _ => subtype ?? l.filterText,
    };
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        widget.compact ? Insets.md : Insets.lg,
        Insets.sm,
        Insets.sm,
        Insets.sm,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: p.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(context.shape.sm),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(kindIcon(r), size: 13, color: p.accent),
                const SizedBox(width: 4),
                Text(
                  typeText,
                  style: context.text.labelSmall?.copyWith(color: p.accent, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              '${recordSource(r)} · ${_exactTime(r)}',
              style: context.text.bodySmall?.copyWith(color: p.textDim),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!widget.compact) ...[
            IconAction(
              icon: (r.favorite || r.favorited) ? AppIcons.starFill : AppIcons.star,
              color: (r.favorite || r.favorited) ? p.accent : null,
              tooltip: (r.favorite || r.favorited) ? l.unfavoriteAction : l.favoriteAction,
              onTap: () => toggleFavorite(context, AppScope.read(context), r),
            ),
            if (!widget.inDialog && widget.onExpandDialog != null)
              IconAction(
                icon: AppIcons.expand,
                tooltip: l.previewFullscreen,
                onTap: widget.onExpandDialog!,
              ),
          ],
          if (widget.onClose != null)
            IconAction(
              icon: AppIcons.xmark,
              tooltip: l.closePreview,
              onTap: widget.onClose!,
            ),
        ],
      ),
    );
  }

  Widget _stage(
    BuildContext context,
    ClipRecord r, {
    required ParsedColor? parsedColor,
    required String? formattedJson,
    required ParsedUrl? parsedUrl,
    required bool isMarkdownText,
    required bool isRichHtml,
    required bool expand,
    List<MetaEntry> metaEntries = const [],
  }) {
    final l = context.l10n;
    final p = context.palette;

    if (r.status == ClipStatus.CLIP_STATUS_EXPIRED) {
      final card = _statusCard(context, AppIcons.clock, l.previewExpired);
      return expand ? Center(child: card) : card;
    }
    if (_downloading || r.status == ClipStatus.CLIP_STATUS_FETCHING) {
      final card = _statusCard(
        context,
        AppIcons.arrowDownCircle,
        l.previewDownloading,
        extra: _ClipDownloadProgressBar(
          clipId: r.id,
          compact: widget.compact,
          overrideProgress: widget.downloadProgress,
        ),
      );
      return expand ? Center(child: card) : card;
    }
    if (r.status == ClipStatus.CLIP_STATUS_REMOTE_ONLY || r.status == ClipStatus.CLIP_STATUS_FAILED) {
      final msg = _downloadError ??
          (r.status == ClipStatus.CLIP_STATUS_FAILED
              ? (r.error.isNotEmpty ? r.error : l.previewDownloadFailed)
              : (widget.mobile ? '${l.mNotDownloaded} · ${l.mDownloadHint}' : l.previewNotDownloaded));
      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _statusCard(
            context,
            AppIcons.arrowDownCircle,
            msg,
            extra: widget.compact
                ? null
                : FilledButton.icon(
                    onPressed: _triggerDownload,
                    icon: Icon(AppIcons.download, size: 16),
                    label: Text(l.downloadAndPreview),
                  ),
          ),
          if (r.kind == ClipKind.CLIP_KIND_FILE && r.items.isNotEmpty) ...[
            const SizedBox(height: Insets.md),
            _metaOnlyFileList(context, r.items),
          ],
        ],
      );
      return expand ? SingleChildScrollView(child: body) : body;
    }

    // ── 文字 / 链接 / HTML / Markdown / 代码 ──
    if (r.kind == ClipKind.CLIP_KIND_TEXT || r.kind == ClipKind.CLIP_KIND_HTML) {
      return _textStage(
        context,
        r,
        parsedColor: parsedColor,
        formattedJson: formattedJson,
        parsedUrl: parsedUrl,
        isMarkdownText: isMarkdownText,
        isRichHtml: isRichHtml,
        expand: expand,
      );
    }

    // ── 图片（剪贴板图片或单图文件）──
    if (r.kind == ClipKind.CLIP_KIND_IMAGE || (r.kind == ClipKind.CLIP_KIND_FILE && r.imageCount == 1 && r.items.length == 1)) {
      if (expand && !widget.compact && !widget.mobile) {
        return _richImageInspector(context, r, metaEntries);
      }
      return _imageStage(context, r, expand: false);
    }

    // ── 单文件 / 多文件 / 文件夹 / 混合媒体 ──
    final entries = _detail?.files.isNotEmpty == true
        ? _detail!.files
        : [
            for (final it in r.items)
              LocalFileEntry(
                name: it.name,
                size: it.size,
                isDir: it.isDir,
                previewKind: it.isDir ? FilePreviewKind.FILE_PREVIEW_KIND_DIR : FilePreviewKind.FILE_PREVIEW_KIND_NONE,
                imageIndex: -1,
              ),
          ];

    // 单文件内联直看：直接独占 expand 区域，避免嵌套滚动
    if (r.imageCount == 0 && entries.length == 1 && _shouldAutoInlineEntry(entries.first)) {
      return _singleAutoPreviewFile(context, r, entries.first, expand: expand);
    }

    final multiBody = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (r.imageCount > 0) ...[
          _imageStage(context, r, expand: false),
          const SizedBox(height: Insets.md),
        ],
        if (_loadingDetail && entries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(Insets.xl),
            child: Center(child: ThemedSpinner(strokeWidth: 2)),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (entries.length == 1 &&
                  entries.first.localPath.isNotEmpty &&
                  entries.first.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_NONE)
                NativeFilePreviewBanner(
                  localPath: entries.first.localPath,
                  onTapImage: (img) => showFullScreenImage(context, filePath: img, title: entries.first.name),
                ),
              FilePreviewBody(
                ownerKey: 'clip:${r.id}',
                entries: entries,
                compact: widget.compact,
                onOpenImageIndex: (i) => _openFullScreenImage(i),
                loadPreview: ({String relativePath = '', int offset = 0, int limit = 65536}) =>
                    widget.details.previewClipFile(r.id, relativePath: relativePath, offset: offset, limit: limit),
              ),
            ],
          ),
        if (_detailError != null) ...[
          const SizedBox(height: Insets.xs),
          Text(_detailError!, style: context.text.bodySmall?.copyWith(color: p.danger)),
        ],
      ],
    );
    return expand ? SingleChildScrollView(child: multiBody) : multiBody;
  }

  /// 单文件直接内联预览（全部使用 State 记忆化结果，零闪烁、零重复 RPC、单滚动条）。
  Widget _singleAutoPreviewFile(BuildContext context, ClipRecord r, LocalFileEntry entry, {required bool expand}) {
    final l = context.l10n;

    // 1. PDF 直接内联翻页缩放预览
    if ((entry.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_PDF || isPdfPath(entry.name)) &&
        entry.localPath.isNotEmpty) {
      return InlinePdfViewer(
        localPath: entry.localPath,
        compact: widget.compact,
        expand: expand,
        onTapFullScreen: (img) => showFullScreenImage(context, filePath: img, title: entry.name),
      );
    }

    // 2. 视频 / 音频直接内联播放（默认静音）
    if ((entry.previewKind == FilePreviewKind.FILE_PREVIEW_KIND_MEDIA || isMediaPath(entry.name)) &&
        entry.localPath.isNotEmpty) {
      return InlineMediaViewer(
        localPath: entry.localPath,
        fileName: entry.name,
        compact: widget.compact,
        expand: expand,
      );
    }

    // 3. 文档 / 表格 / 文本 / 压缩包（复用 State 缓存的 _singleFilePreview）
    if (_loadingSingleFile) {
      return const Center(child: ThemedSpinner(strokeWidth: 2));
    }

    final resp = _singleFilePreview;
    if (resp == null) {
      final fallback = FilePreviewBody(
        ownerKey: 'clip:${r.id}',
        entries: [entry],
        compact: widget.compact,
        loadPreview: ({String relativePath = '', int offset = 0, int limit = 65536}) =>
            widget.details.previewClipFile(r.id, relativePath: relativePath, offset: offset, limit: limit),
      );
      return expand ? SingleChildScrollView(child: fallback) : fallback;
    }

    if (resp.hasTable()) {
      return TablePreviewView(
        table: resp.table,
        localPath: resp.localPath.isNotEmpty ? resp.localPath : entry.localPath,
        compact: widget.compact,
        expand: expand,
      );
    }

    if (resp.hasDocument()) {
      return DocumentPreviewView(
        doc: resp.document,
        localPath: resp.localPath.isNotEmpty ? resp.localPath : entry.localPath,
        compact: widget.compact,
        expand: expand,
        onTapCover: (c) => showFullScreenImage(context, filePath: c, title: resp.name),
      );
    }

    if (resp.hasText() && !resp.text.isBinary) {
      final text = _singleTextAccumulated.isNotEmpty ? _singleTextAccumulated : resp.text.content;
      final filePath = resp.localPath.isNotEmpty ? resp.localPath : entry.localPath;
      Widget viewer;
      if (isMarkdownFileName(entry.name)) {
        viewer = MarkdownDualPreview(
          content: text,
          fileName: entry.name,
          compact: widget.compact,
          expand: expand,
          maxHeight: widget.compact ? 220 : 440,
        );
      } else if (isHtmlFileName(entry.name) || isSvgFileName(entry.name)) {
        viewer = HtmlDualPreview(
          html: text,
          filePath: filePath,
          fileName: entry.name,
          isSvg: isSvgFileName(entry.name),
          compact: widget.compact,
          expand: expand,
          maxHeight: widget.compact ? 220 : 440,
        );
      } else {
        viewer = CodeEditorPreview(
          code: text,
          fileName: entry.name,
          showToolbar: !widget.compact,
          expand: expand,
          maxHeight: widget.compact ? 220 : 420,
        );
      }
      if (!_singleTextTruncated || widget.compact) return viewer;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (expand) Expanded(child: viewer) else viewer,
          const SizedBox(height: Insets.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _loadingMoreSingleText ? null : () => _loadMoreSingleFileText(entry.relativePath),
              child: Text(_loadingMoreSingleText ? l.previewDownloading : l.previewLoadMore),
            ),
          ),
        ],
      );
    }

    if (resp.hasDir()) {
      final body = FilePreviewBody(
        ownerKey: 'clip:${r.id}:archive',
        entries: resp.dir.entries,
        compact: widget.compact,
        loadPreview: ({String relativePath = '', int offset = 0, int limit = 65536}) =>
            widget.details.previewClipFile(r.id, relativePath: relativePath, offset: offset, limit: limit),
      );
      return expand ? SingleChildScrollView(child: body) : body;
    }

    final fallback = FilePreviewBody(
      ownerKey: 'clip:${r.id}',
      entries: [entry],
      compact: widget.compact,
      loadPreview: ({String relativePath = '', int offset = 0, int limit = 65536}) =>
          widget.details.previewClipFile(r.id, relativePath: relativePath, offset: offset, limit: limit),
    );
    return expand ? SingleChildScrollView(child: fallback) : fallback;
  }

  Widget _textStage(
    BuildContext context,
    ClipRecord r, {
    required ParsedColor? parsedColor,
    required String? formattedJson,
    required ParsedUrl? parsedUrl,
    required bool isMarkdownText,
    required bool isRichHtml,
    required bool expand,
  }) {
    final p = context.palette;
    final l = context.l10n;
    final maxH = widget.compact ? 220.0 : (widget.mobile ? 460.0 : 430.0);

    // 1. 真正的富文本/网页 HTML：默认渲染预览，支持 [预览 | 纯文本 | 代码]；
    //    仅含 <span>/<pre> 外壳的普通文字或命令行直接走下方纯文本/代码视图，不拉起 WebView
    if (isRichHtml) {
      return HtmlDualPreview(
        html: _detail!.html,
        plainText: _fullText,
        compact: widget.compact,
        expand: expand,
        maxHeight: maxH,
      );
    }

    // 2. 剪贴板 Markdown 文本：默认渲染预览，支持 [预览 | 代码]
    if (isMarkdownText && (widget.highlight == null || widget.highlight!.isEmpty)) {
      final mdView = MarkdownDualPreview(
        content: _fullText,
        compact: widget.compact,
        expand: expand,
        maxHeight: maxH,
      );
      if (!_textTruncated || widget.compact) return mdView;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (expand) Expanded(child: mdView) else mdView,
          _loadMoreTextRow(context, l),
        ],
      );
    }

    // 3. JSON 或 代码片段：直接使用编辑器级语法高亮视图（带行号 + 主题工具栏）
    final useCodeEditor = (formattedJson != null || _monospace) &&
        parsedColor == null &&
        parsedUrl == null &&
        (widget.highlight == null || widget.highlight!.isEmpty);
    if (useCodeEditor) {
      final codeText = (formattedJson != null && _formatJson) ? formattedJson : _fullText;
      final codeView = CodeEditorPreview(
        code: codeText,
        language: formattedJson != null ? 'json' : null,
        showToolbar: !widget.compact,
        expand: expand,
        maxHeight: maxH,
        leadingToolbar: [
          if (formattedJson != null)
            Segmented<bool>(
              value: _formatJson,
              segments: [(false, l.previewRaw), (true, l.previewFormatted)],
              onChanged: (v) => setState(() => _formatJson = v),
            ),
          if (formattedJson == null)
            PreviewPillToggle(
              label: l.previewMonospace,
              selected: _monospace,
              onTap: () => setState(() => _monospace = !_monospace),
            ),
        ],
      );
      if (!_textTruncated || widget.compact) return codeView;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (expand) Expanded(child: codeView) else codeView,
          _loadMoreTextRow(context, l),
        ],
      );
    }

    // 4. 普通文本 / 链接 / 颜色 / 搜索高亮态
    final display = (formattedJson != null && _formatJson) ? formattedJson : _fullText;
    final textStyle = (widget.mobile ? context.text.bodyLarge : context.text.bodyMedium)?.copyWith(
      fontFamily: _monospace ? monospaceFamily(context) : null,
      fontFamilyFallback: _monospace ? monospaceFallbacks(context) : null,
      height: 1.55,
      color: p.text,
    );

    final textBox = Container(
      constraints: expand ? null : BoxConstraints(minHeight: 80, maxHeight: maxH),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: _loadingDetail && _fullText.isEmpty
          ? const Center(child: ThemedSpinner(strokeWidth: 2))
          : PreviewScrollbar(
              controller: _textScroll,
              child: SingleChildScrollView(
                controller: _textScroll,
                padding: const EdgeInsets.fromLTRB(Insets.md, Insets.md, 22, Insets.lg),
                child: _wrapLines
                    ? _selectableContent(display, textStyle, p)
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _selectableContent(display, textStyle, p),
                      ),
              ),
            ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (parsedColor != null) ...[
          _colorCard(context, parsedColor),
          const SizedBox(height: Insets.md),
        ],
        if (parsedUrl != null) ...[
          _urlCard(context, parsedUrl),
          const SizedBox(height: Insets.md),
        ],
        if (!widget.compact)
          PreviewToolbar(
            leading: [
              if (formattedJson != null)
                Segmented<bool>(
                  value: _formatJson,
                  segments: [(false, l.previewRaw), (true, l.previewFormatted)],
                  onChanged: (v) => setState(() => _formatJson = v),
                ),
              PreviewPillToggle(
                label: l.previewMonospace,
                icon: Icons.code_rounded,
                selected: _monospace,
                onTap: () => setState(() => _monospace = !_monospace),
              ),
              PreviewPillToggle(
                label: l.previewWrapLines,
                icon: Icons.wrap_text_rounded,
                selected: _wrapLines,
                onTap: () => setState(() => _wrapLines = !_wrapLines),
              ),
            ],
            trailing: [
              PreviewActionPill(
                icon: AppIcons.copy,
                label: l.mCopy,
                onTap: () {
                  Clipboard.setData(ClipboardData(text: display));
                  showToast(context, l.mCopied);
                },
              ),
            ],
          ),
        if (expand) Expanded(child: textBox) else textBox,
        _loadMoreTextRow(context, l),
      ],
    );
  }

  Widget _loadMoreTextRow(BuildContext context, AppLocalizations l) {
    if (!_textTruncated || widget.compact) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Insets.xs),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: _loadingMoreText ? null : _loadMoreText,
            icon: _loadingMoreText
                ? const SizedBox.square(dimension: 14, child: ThemedSpinner(strokeWidth: 2))
                : Icon(AppIcons.arrowDown, size: 15),
            label: Text(
              '${l.previewLoadMore} (${_fullText.runes.length} / ${_detail?.textLength ?? _fullText.runes.length})',
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectableContent(String text, TextStyle? style, AppPalette p) {
    final q = widget.highlight;
    if (q != null && q.isNotEmpty) {
      return SelectableText.rich(
        TextSpan(
          children: highlightMatches(
            text,
            q,
            TextStyle(backgroundColor: p.accent.withValues(alpha: 0.28)),
          ),
        ),
        style: style,
      );
    }
    return SelectableText(text, style: style);
  }

  Widget _colorCard(BuildContext context, ParsedColor c) {
    final p = context.palette;
    final l = context.l10n;
    final darkText = c.color.computeLuminance() > 0.45;
    Widget row(String label, String val) => Row(
          children: [
            SizedBox(width: 44, child: Text(label, style: context.text.labelSmall?.copyWith(color: p.textFaint))),
            Expanded(
              child: SelectableText(
                val,
                style: context.text.bodySmall?.copyWith(
                  fontFamily: monospaceFamily(context),
                  fontFamilyFallback: monospaceFallbacks(context),
                  color: p.text,
                ),
              ),
            ),
            if (!widget.compact)
              IconAction(
                icon: AppIcons.copy,
                tooltip: l.mCopy,
                onTap: () {
                  Clipboard.setData(ClipboardData(text: val));
                  showToast(context, l.mCopied);
                },
              ),
          ],
        );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Checkerboard(
            child: Container(
              height: widget.compact ? 56 : 76,
              color: c.color,
              alignment: Alignment.center,
              child: Text(
                c.hex,
                style: context.text.titleMedium?.copyWith(
                  color: darkText ? Colors.black87 : Colors.white,
                  fontFamily: monospaceFamily(context),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs),
            child: Column(
              children: [
                row('HEX', c.hex),
                row('RGB', c.rgb),
                row('HSL', c.hsl),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _urlCard(BuildContext context, ParsedUrl u) {
    final p = context.palette;
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(Insets.md),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(AppIcons.globe, size: 16, color: p.accent),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  u.host,
                  style: context.text.titleSmall?.copyWith(color: p.accent),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!widget.compact)
                TextButton.icon(
                  onPressed: () {
                    final raw = u.uri.toString();
                    if (Platform.isAndroid) {
                      Host.openUrl(raw);
                    } else {
                      openUrl(raw);
                    }
                  },
                  icon: Icon(AppIcons.openExternal, size: 15),
                  label: Text(l.previewOpenInBrowser),
                ),
            ],
          ),
          if (u.path != '/') ...[
            const SizedBox(height: 4),
            Text(u.path, style: context.text.bodySmall?.copyWith(color: p.textDim)),
          ],
          if (u.params.isNotEmpty) ...[
            const SizedBox(height: Insets.sm),
            Divider(height: 1, color: p.border),
            const SizedBox(height: Insets.xs),
            for (final (k, v) in u.params.take(8))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$k = ',
                      style: context.text.bodySmall?.copyWith(
                        color: p.textFaint,
                        fontFamily: monospaceFamily(context),
                      ),
                    ),
                    Expanded(
                      child: SelectableText(
                        v,
                        style: context.text.bodySmall?.copyWith(
                          color: p.text,
                          fontFamily: monospaceFamily(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _saveImageAs(BuildContext context) async {
    final src = _imgPath;
    if (src == null || src.isEmpty || !File(src).existsSync()) return;
    final l = context.l10n;
    final rawName = _imgName.isNotEmpty
        ? _imgName
        : 'PasteFerry-${DateTime.now().millisecondsSinceEpoch}.${(_detail?.imageMeta.format.isNotEmpty == true ? _detail!.imageMeta.format : 'png').toLowerCase()}';
    final loc = await getSaveLocation(suggestedName: rawName);
    if (loc == null || loc.path.isEmpty) return;
    try {
      await File(src).copy(loc.path);
      if (context.mounted) showToast(context, l.save);
    } catch (e) {
      if (context.mounted) showToast(context, AppState.describeError(e), error: true);
    }
  }

  /// 图片专属高质感工作台面板：
  /// 上方自适应图片画布 + 下方一体化三栏规格卡片（带主题色微图标与主次字号层级）+ 整合轻工具条，去掉冗余设备列表。
  Widget _richImageInspector(BuildContext context, ClipRecord r, List<MetaEntry> baseMeta) {
    final p = context.palette;
    final l = context.l10n;
    final imgMeta = _detail?.hasImageMeta() == true ? _detail!.imageMeta : null;
    final hasDim = imgMeta != null && imgMeta.width > 0 && imgMeta.height > 0;
    final dimMain = hasDim ? '${imgMeta.width} × ${imgMeta.height}' : '—';
    final dimSub = hasDim ? _aspectRatioText(imgMeta.width, imgMeta.height) : l.previewMetaDimensions;

    final sizeMain = r.totalSize > 0 ? humanBytes(r.totalSize.toInt()) : '—';
    final fmtSub = (imgMeta != null && imgMeta.format.isNotEmpty)
        ? imgMeta.format.toUpperCase()
        : l.filterImage;

    final retentionMain = r.favorite
        ? l.previewPermanent
        : (baseMeta
                .where((e) => e.label == l.previewMetaRetention)
                .map((e) => e.value)
                .firstOrNull ??
            '—');
    final sourceSub = recordSource(r);

    final sourcePath = _detail?.sourcePaths.isNotEmpty == true
        ? _detail!.sourcePaths.first
        : (_detail?.localPaths.isNotEmpty == true ? _detail!.localPaths.first : '');

    Widget metricCol({
      required IconData icon,
      required Color tint,
      required String primary,
      required String secondary,
    }) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(context.shape.sm),
                ),
                child: Icon(icon, size: 15, color: tint),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      primary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium?.copyWith(
                        color: p.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelSmall?.copyWith(
                        color: p.textFaint,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget toolBtn({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
      bool active = false,
      String? tooltip,
    }) {
      final fg = active ? p.accent : p.textDim;
      final radius = BorderRadius.circular(context.shape.sm);
      final btn = Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: radius,
          hoverColor: active ? p.accent.withValues(alpha: 0.14) : p.text.withValues(alpha: 0.08),
          highlightColor: p.accent.withValues(alpha: 0.14),
          splashColor: p.accent.withValues(alpha: 0.12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: context.text.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return tooltip != null ? Tooltip(message: tooltip, child: btn) : btn;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _imageStage(
            context,
            r,
            expand: true,
            showOverlayControls: false,
          ),
        ),
        const SizedBox(height: Insets.md),
        // 一体化高质感规格卡
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(context.shape.md),
            border: Border.all(color: p.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.035),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IntrinsicHeight(
                child: Row(
                  children: [
                    metricCol(
                      icon: Icons.aspect_ratio_rounded,
                      tint: p.accent,
                      primary: dimMain,
                      secondary: dimSub,
                    ),
                    VerticalDivider(width: 1, thickness: 1, indent: 10, endIndent: 10, color: p.border),
                    metricCol(
                      icon: AppIcons.photo,
                      tint: p.online,
                      primary: sizeMain,
                      secondary: fmtSub,
                    ),
                    VerticalDivider(width: 1, thickness: 1, indent: 10, endIndent: 10, color: p.border),
                    metricCol(
                      icon: AppIcons.clock,
                      tint: p.warning,
                      primary: retentionMain,
                      secondary: sourceSub,
                    ),
                  ],
                ),
              ),
              if (sourcePath.isNotEmpty) ...[
                Divider(height: 1, color: p.border),
                Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    hoverColor: p.fill.withValues(alpha: 0.85),
                    highlightColor: p.accent.withValues(alpha: 0.10),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: sourcePath));
                      showToast(context, l.mCopied);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(AppIcons.folder, size: 13, color: p.textFaint),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              sourcePath,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.labelSmall?.copyWith(
                                color: p.textDim,
                                fontFamily: monospaceFamily(context),
                                fontFamilyFallback: monospaceFallbacks(context),
                                fontSize: 11,
                                height: 1.35,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: l.mCopy,
                            child: Icon(AppIcons.copy, size: 13, color: p.textFaint),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              Divider(height: 1, color: p.border),
              Container(
                color: p.fill.withValues(alpha: 0.5),
                padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 4),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_imgPath != null && _imgPath!.isNotEmpty)
                      toolBtn(
                        icon: AppIcons.download,
                        label: l.saveCopy,
                        onTap: () => _saveImageAs(context),
                      ),
                    if (_imgPath != null && _imgPath!.isNotEmpty)
                      toolBtn(
                        icon: AppIcons.expand,
                        label: l.previewFullscreen,
                        onTap: () => _openFullScreenImage(_imgIndex),
                      ),
                    toolBtn(
                      icon: Icons.grid_on_rounded,
                      label: l.previewToggleBackdrop,
                      active: _checkerboard,
                      onTap: () => setState(() => _checkerboard = !_checkerboard),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _aspectRatioText(int w, int h) {
    int gcd(int a, int b) => b == 0 ? a : gcd(b, a % b);
    final g = gcd(w, h);
    final rw = w ~/ g;
    final rh = h ~/ g;
    if (rw <= 21 && rh <= 21) return '$rw:$rh';
    return '${(w / h).toStringAsFixed(2)}:1';
  }

  Widget _imageStage(
    BuildContext context,
    ClipRecord r, {
    required bool expand,
    double? heightOverride,
    bool showOverlayControls = true,
  }) {
    final p = context.palette;
    final l = context.l10n;
    final viewH = MediaQuery.sizeOf(context).height;
    final maxH = heightOverride ??
        (widget.compact
            ? 210.0
            : widget.inDialog
                ? (viewH * 0.45).clamp(180.0, 440.0)
                : widget.mobile
                    ? 320.0
                    : (viewH * 0.42).clamp(190.0, 300.0));
    final decodeMax = widget.mobile ? 1440 : 2048;

    final frame = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Checkerboard(
            enabled: _checkerboard,
            child: Container(
              width: double.infinity,
              height: expand ? double.infinity : null,
              constraints: expand ? null : BoxConstraints(minHeight: 160, maxHeight: maxH),
              alignment: Alignment.center,
              child: _loadingImg
                  ? const ThemedSpinner(strokeWidth: 2)
                  : _imgError != null
                      ? Padding(
                          padding: const EdgeInsets.all(Insets.lg),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_imgError!, style: context.text.bodySmall, textAlign: TextAlign.center),
                              if (!widget.compact) ...[
                                const SizedBox(height: Insets.sm),
                                OutlinedButton(
                                  onPressed: () => _fetchImage(_gen, r.id, _imgIndex),
                                  child: Text(l.retry),
                                ),
                              ],
                            ],
                          ),
                        )
                      : _imgPath == null
                          ? const ThemedSpinner(strokeWidth: 2)
                          : GestureDetector(
                              onTap: widget.compact ? null : () => _openFullScreenImage(_imgIndex),
                              child: MouseRegion(
                                cursor: widget.compact ? MouseCursor.defer : SystemMouseCursors.click,
                                child: Image(
                                  key: const ValueKey('image-preview-content'),
                                  image: ResizeImage(
                                    FileImage(File(_imgPath!)),
                                    width: decodeMax,
                                    height: decodeMax,
                                    policy: ResizeImagePolicy.fit,
                                  ),
                                  fit: BoxFit.scaleDown,
                                  errorBuilder: (_, _, _) => Text(l.previewUnreadable, style: context.text.bodySmall),
                                ),
                              ),
                            ),
            ),
          ),
          if (showOverlayControls && !widget.compact && _imgPath != null)
            PositionedDirectional(
              start: Insets.sm,
              bottom: Insets.sm,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (Platform.isMacOS)
                    _OverlayPill(
                      icon: AppIcons.eye,
                      label: l.previewQuickLook,
                      onTap: () => quickLookFiles([_imgPath!]),
                    )
                  else
                    _OverlayPill(
                      icon: AppIcons.expand,
                      label: l.previewFullscreen,
                      onTap: () => _openFullScreenImage(_imgIndex),
                    ),
                  const SizedBox(width: Insets.xs),
                  _OverlayPill(
                    icon: Icons.grid_on_rounded,
                    label: '',
                    tooltip: l.previewToggleBackdrop,
                    onTap: () => setState(() => _checkerboard = !_checkerboard),
                  ),
                ],
              ),
            ),
          if (_imgCount > 1 && !widget.compact)
            PositionedDirectional(
              end: Insets.sm,
              bottom: Insets.sm,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xB8000000),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Material(
                  type: MaterialType.transparency,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Tooltip(
                        message: l.previousImage,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          hoverColor: Colors.white.withValues(alpha: 0.22),
                          onTap: () => _stepImage(-1),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: DirectionalIcon(AppIcons.chevronLeft, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '${_imgIndex + 1} / $_imgCount',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      Tooltip(
                        message: l.nextImage,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          hoverColor: Colors.white.withValues(alpha: 0.22),
                          onTap: () => _stepImage(1),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: DirectionalIcon(AppIcons.chevronRight, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (expand) Expanded(child: frame) else frame,
        if (_imgName.isNotEmpty) ...[
          const SizedBox(height: Insets.xs),
          Text(
            _imgName,
            style: context.text.bodySmall?.copyWith(color: p.textDim),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  /// 严格单行固定底栏：绝不使用会遮挡与溢出窗口的 Material 弹出菜单。
  /// 宽屏平铺带文字的紧凑胶囊按钮，窄屏自动切为带 Tooltip 的图标胶囊，最右侧永远固定删除按钮。
  Widget _desktopActionBar(BuildContext context, ClipRecord r, {required String? formattedJson}) {
    final state = AppScope.read(context);
    final l = context.l10n;
    final p = context.palette;
    final ready = r.status == ClipStatus.CLIP_STATUS_READY;
    final firstLocal = _detail?.localPaths.isNotEmpty == true ? _detail!.localPaths.first : (_imgPath ?? '');

    Future<void> copy({bool plain = false}) async {
      try {
        if (plain) {
          await state.applyPlainTextToClipboard(r.id);
        } else {
          await state.applyToClipboard(r.id);
        }
        if (context.mounted) showToast(context, l.putOnClipboardDone);
      } catch (e) {
        if (context.mounted) showToast(context, AppState.describeError(e), error: true);
      }
    }

    final secondary = <({String label, IconData icon, VoidCallback onTap})>[];
    if (ready && r.kind == ClipKind.CLIP_KIND_HTML) {
      secondary.add((label: l.previewCopyPlain, icon: AppIcons.copy, onTap: () => copy(plain: true)));
    }
    if (ready && formattedJson != null) {
      secondary.add((
        label: l.previewCopyFormatted,
        icon: AppIcons.copy,
        onTap: () {
          Clipboard.setData(ClipboardData(text: formattedJson));
          showToast(context, l.mCopied);
        },
      ));
    }
    if (ready && r.isLink) {
      secondary.add((label: l.previewOpenInBrowser, icon: AppIcons.openExternal, onTap: () => openUrl(_fullText.trim())));
    }
    if (ready && firstLocal.isNotEmpty && (r.kind == ClipKind.CLIP_KIND_IMAGE || r.kind == ClipKind.CLIP_KIND_FILE)) {
      secondary.add((
        label: l.previewOpenFile,
        icon: AppIcons.openExternal,
        onTap: () async {
          final ok = await openFile(firstLocal);
          if (!ok && context.mounted) showToast(context, l.previewNoApp, error: true);
        },
      ));
      secondary.add((
        label: revealLabel(l),
        icon: AppIcons.folder,
        onTap: () => revealFile(firstLocal),
      ));
      if (Platform.isMacOS) {
        secondary.add((
          label: l.previewQuickLook,
          icon: AppIcons.eye,
          onTap: () => quickLookFiles(_detail?.localPaths.isNotEmpty == true ? _detail!.localPaths : [firstLocal]),
        ));
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: Insets.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showLabels = constraints.maxWidth >= 460 || secondary.length <= 1;
          return Row(
            children: [
              if (ready)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => copy(),
                  icon: Icon(AppIcons.copy, size: 14),
                  label: Text(l.putOnClipboard),
                ),
              for (final act in secondary) ...[
                const SizedBox(width: Insets.xs + 2),
                PreviewActionPill(
                  icon: act.icon,
                  label: showLabels ? act.label : null,
                  tooltip: act.label,
                  onTap: act.onTap,
                ),
              ],
              const Spacer(),
              if (!r.favorite)
                IconAction(
                  icon: AppIcons.trash,
                  color: p.danger.withValues(alpha: 0.85),
                  tooltip: l.deleteRecord,
                  onTap: () async {
                    try {
                      await state.deleteRecords(ids: [r.id]);
                      if (context.mounted) {
                        showToast(context, l.deleted);
                        if (widget.inDialog) widget.onClose?.call();
                      }
                    } catch (e) {
                      if (context.mounted) showToast(context, AppState.describeError(e), error: true);
                    }
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _statusCard(BuildContext context, IconData icon, String text, {Widget? extra}) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(Insets.xl),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: p.textDim),
          const SizedBox(height: Insets.sm),
          Text(text, style: context.text.bodyMedium, textAlign: TextAlign.center),
          if (extra != null) ...[
            const SizedBox(height: Insets.md),
            extra,
          ],
        ],
      ),
    );
  }

  Widget _metaOnlyFileList(BuildContext context, List<ClipItem> items) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(Insets.md),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          for (final it in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(it.isDir ? AppIcons.folder : AppIcons.doc, size: 16, color: p.textDim),
                  const SizedBox(width: Insets.sm),
                  Expanded(
                    child: Text(it.isDir ? '${it.name}/' : it.name, style: context.text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  if (it.size > 0 && !it.isDir) Text(humanBytes(it.size.toInt()), style: context.text.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _exactTime(ClipRecord r) {
    final t = recordTime(r);
    final hm = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return '${shortDate(t)} $hm';
  }
}

/// 隔离订阅下载进度：只在记录确实处于 FETCHING 时订阅 AppScope，避免常规浏览时触发整块右侧面板重建。
class _ClipDownloadProgressBar extends StatelessWidget {
  const _ClipDownloadProgressBar({
    required this.clipId,
    required this.compact,
    this.overrideProgress,
  });

  final String clipId;
  final bool compact;
  final double? overrideProgress;

  @override
  Widget build(BuildContext context) {
    final progress = overrideProgress ?? (compact ? null : AppScope.of(context).progressOf(clipId));
    return SizedBox(
      width: 180,
      child: ThemedProgressBar(value: progress, minHeight: 4),
    );
  }
}

class _OverlayPill extends StatelessWidget {
  const _OverlayPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.tooltip,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final child = Material(
      color: const Color(0xB8000000),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: label.isEmpty ? 8 : 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: Colors.white),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 5),
                Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ],
          ),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: child) : child;
  }
}
