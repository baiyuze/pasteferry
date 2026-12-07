import 'dart:io';

import 'package:flutter/material.dart';

import '../../gen/pasteferry/v1/daemon.pb.dart' hide TableRow;
import '../../i18n.dart';
import '../../icons.dart';
import '../../mobile/host.dart';
import '../../platform.dart';
import '../../theme.dart';
import '../../pixel_art.dart';
import '../common.dart';
import 'checkerboard.dart';
import 'inline_ql_viewer.dart';
import 'preview_toolbar.dart';

/// Excel (.xlsx) / CSV / TSV 表格预览（多工作表切换 + 横向/纵向滚动 + 统一主题胶囊开关）。
class TablePreviewView extends StatefulWidget {
  const TablePreviewView({
    super.key,
    required this.table,
    this.localPath,
    this.compact = false,
    this.expand = false,
  });

  final TablePreview table;
  final String? localPath;
  final bool compact;
  final bool expand;

  @override
  State<TablePreviewView> createState() => _TablePreviewViewState();
}

class _TablePreviewViewState extends State<TablePreviewView> {
  int _sheetIndex = 0;
  bool _visualMode = false;
  final ScrollController _vScroll = ScrollController();

  @override
  void dispose() {
    _vScroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TablePreviewView old) {
    super.didUpdateWidget(old);
    if (old.localPath != widget.localPath) {
      _sheetIndex = 0;
      _visualMode = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final sheets = widget.table.sheets;
    if (sheets.isEmpty) return const SizedBox.shrink();
    final idx = _sheetIndex.clamp(0, sheets.length - 1);
    final sheet = sheets[idx];
    final p = context.palette;
    final l = context.l10n;
    final canVisual = !widget.compact &&
        supportsNativeInlineQuickLook &&
        widget.localPath != null &&
        widget.localPath!.isNotEmpty &&
        widget.localPath!.toLowerCase().endsWith('.xlsx');
    final colCount = sheet.rows.fold<int>(0, (m, r) => r.cells.length > m ? r.cells.length : m);

    final hasToolbar = sheets.length > 1 || canVisual;

    final tableBox = Container(
      constraints: widget.expand ? null : BoxConstraints(maxHeight: widget.compact ? 220 : 400),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: colCount == 0
          ? Padding(
              padding: const EdgeInsets.all(Insets.lg),
              child: Text(l.emptyRecord, style: context.text.bodySmall),
            )
          : PreviewScrollbar(
              controller: _vScroll,
              child: SingleChildScrollView(
                controller: _vScroll,
                padding: const EdgeInsets.fromLTRB(0, 0, 16, 18),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Table(
                    defaultColumnWidth: const IntrinsicColumnWidth(),
                    border: TableBorder.symmetric(
                      inside: BorderSide(color: p.border, width: 0.5),
                    ),
                    children: [
                      for (var r = 0; r < sheet.rows.length; r++)
                        TableRow(
                          decoration: r == 0
                              ? BoxDecoration(color: p.fill)
                              : (r.isOdd ? null : BoxDecoration(color: p.fill.withValues(alpha: 0.25))),
                          children: [
                            for (var c = 0; c < colCount; c++)
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 260, minWidth: 64),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                  child: SelectableText(
                                    c < sheet.rows[r].cells.length ? sheet.rows[r].cells[c] : '',
                                    style: (r == 0 ? context.text.labelMedium : context.text.bodySmall)?.copyWith(
                                      color: p.text,
                                      fontWeight: r == 0 ? FontWeight.w600 : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (hasToolbar)
          PreviewToolbar(
            leading: [
              if (canVisual)
                Segmented<bool>(
                  value: _visualMode,
                  segments: [
                    (false, l.previewModeOutline),
                    (true, l.previewModeVisual),
                  ],
                  onChanged: (v) => setState(() => _visualMode = v),
                ),
              if (!_visualMode && sheets.length > 1)
                for (var i = 0; i < sheets.length; i++)
                  PreviewPillToggle(
                    label: sheets[i].name,
                    selected: i == idx,
                    onTap: () => setState(() => _sheetIndex = i),
                  ),
            ],
          ),
        if (_visualMode && canVisual)
          if (widget.expand)
            Expanded(child: InlineMacQuickLookView(localPath: widget.localPath!))
          else
            InlineMacQuickLookView(localPath: widget.localPath!, height: 420)
        else ...[
          if (widget.expand) Expanded(child: tableBox) else tableBox,
          if (sheet.truncated) ...[
            const SizedBox(height: Insets.xs),
            Text(
              l.previewTableTruncated(sheet.rows.length, sheet.totalRows > 0 ? sheet.totalRows : sheet.rows.length),
              style: context.text.bodySmall?.copyWith(color: p.textDim),
            ),
          ],
        ],
      ],
    );
  }
}

/// Word / PPT / RTF / 苹果三件套文档预览：
/// - macOS：默认在右侧面板直接内嵌原生 `QLPreviewView` 原版视觉预览，并支持切回文本大纲/16:9 幻灯片卡片复制文字
/// - Windows / Linux / Android：PPTX 采用 16:9 幻灯片画布 + 内嵌配图 + 页码翻页条，其余文档展示封面图与正文
class DocumentPreviewView extends StatefulWidget {
  const DocumentPreviewView({
    super.key,
    required this.doc,
    this.localPath,
    this.compact = false,
    this.expand = false,
    this.onTapCover,
  });

  final DocumentPreview doc;
  final String? localPath;
  final bool compact;
  final bool expand;
  final ValueChanged<String>? onTapCover;

  @override
  State<DocumentPreviewView> createState() => _DocumentPreviewViewState();
}

class _DocumentPreviewViewState extends State<DocumentPreviewView> {
  bool _visualMode = true;
  final ScrollController _outlineScroll = ScrollController();

  @override
  void dispose() {
    _outlineScroll.dispose();
    super.dispose();
  }

  bool get _supportsVisual =>
      !widget.compact &&
      supportsNativeInlineQuickLook &&
      widget.localPath != null &&
      widget.localPath!.isNotEmpty &&
      File(widget.localPath!).existsSync();

  bool get _hasTextFallback =>
      widget.doc.sections.isNotEmpty ||
      (widget.doc.coverImagePath.isNotEmpty && File(widget.doc.coverImagePath).existsSync());

  @override
  void didUpdateWidget(covariant DocumentPreviewView old) {
    super.didUpdateWidget(old);
    if (old.localPath != widget.localPath) {
      _visualMode = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final doc = widget.doc;
    final useVisual = _supportsVisual && (_visualMode || !_hasTextFallback);

    final fallbackBody = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (doc.title.isNotEmpty) ...[
          Text(doc.title, style: context.text.titleSmall),
          const SizedBox(height: Insets.sm),
        ],
        if (!_hasTextFallback && widget.localPath != null && widget.localPath!.isNotEmpty)
          NativeFilePreviewBanner(
            localPath: widget.localPath!,
            onTapImage: widget.onTapCover,
          ),
        if (doc.coverImagePath.isNotEmpty && File(doc.coverImagePath).existsSync()) ...[
          GestureDetector(
            onTap: widget.onTapCover == null ? null : () => widget.onTapCover!(doc.coverImagePath),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(context.shape.sm),
              child: Checkerboard(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: Image.file(
                    File(doc.coverImagePath),
                    fit: BoxFit.contain,
                    cacheWidth: 1200,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
          if (doc.sections.isNotEmpty) const SizedBox(height: Insets.md),
        ],
        for (var i = 0; i < doc.sections.length; i++) ...[
          if (i > 0) const SizedBox(height: Insets.sm),
          Container(
            padding: const EdgeInsets.all(Insets.md),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(context.shape.sm),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (doc.sections[i].heading.isNotEmpty) ...[
                  Text(
                    doc.sections[i].heading,
                    style: context.text.labelMedium?.copyWith(color: p.accent, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: Insets.xs),
                ],
                SelectableText(
                  doc.sections[i].text,
                  style: context.text.bodyMedium?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ],
        if (doc.truncated) ...[
          const SizedBox(height: Insets.xs),
          Text(l.previewDocTruncated, style: context.text.bodySmall?.copyWith(color: p.textDim)),
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (_supportsVisual && _hasTextFallback)
          PreviewToolbar(
            leading: [
              Segmented<bool>(
                value: _visualMode,
                segments: [
                  (true, l.previewModeVisual),
                  (false, l.previewModeOutline),
                ],
                onChanged: (v) => setState(() => _visualMode = v),
              ),
              PreviewBadge(label: doc.format.toUpperCase()),
            ],
          ),
        if (useVisual) ...[
          if (doc.format == 'doc')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.xs + 2),
              margin: const EdgeInsets.only(bottom: Insets.sm),
              decoration: BoxDecoration(
                color: p.fill,
                borderRadius: BorderRadius.circular(context.shape.sm),
                border: Border.all(color: p.border),
              ),
              child: Text(
                l.previewLegacyDocHint,
                style: context.text.bodySmall?.copyWith(color: p.textDim),
              ),
            ),
          if (widget.expand)
            Expanded(
              child: InlineMacQuickLookView(
                localPath: widget.localPath!,
                placeholderTitle: doc.title.isNotEmpty ? doc.title : widget.localPath!.split('/').last,
              ),
            )
          else
            InlineMacQuickLookView(
              localPath: widget.localPath!,
              height: 440,
              placeholderTitle: doc.title.isNotEmpty ? doc.title : widget.localPath!.split('/').last,
            ),
        ] else if (doc.format == 'pptx' && doc.sections.isNotEmpty) ...[
          if (widget.expand)
            Expanded(
              child: SlideDeckPreviewView(
                doc: doc,
                compact: widget.compact,
                expand: true,
                onTapImage: widget.onTapCover,
              ),
            )
          else
            SlideDeckPreviewView(
              doc: doc,
              compact: widget.compact,
              onTapImage: widget.onTapCover,
            ),
        ] else if (widget.expand) ...[
          Expanded(
            child: PreviewScrollbar(
              controller: _outlineScroll,
              child: SingleChildScrollView(
                controller: _outlineScroll,
                padding: const EdgeInsets.fromLTRB(0, 0, 18, 20),
                child: fallbackBody,
              ),
            ),
          ),
        ] else ...[
          fallbackBody,
        ],
      ],
    );
  }
}

/// 跨端 16:9 幻灯片视觉卡片翻页视图（支持内嵌配图、标题/正文层次与缩略页码导航）。
class SlideDeckPreviewView extends StatefulWidget {
  const SlideDeckPreviewView({
    super.key,
    required this.doc,
    this.compact = false,
    this.expand = false,
    this.onTapImage,
  });

  final DocumentPreview doc;
  final bool compact;
  final bool expand;
  final ValueChanged<String>? onTapImage;

  @override
  State<SlideDeckPreviewView> createState() => _SlideDeckPreviewViewState();
}

class _SlideDeckPreviewViewState extends State<SlideDeckPreviewView> {
  int _index = 0;
  final ScrollController _slideScroll = ScrollController();

  @override
  void dispose() {
    _slideScroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SlideDeckPreviewView old) {
    super.didUpdateWidget(old);
    if (old.doc != widget.doc) {
      _index = 0;
      if (_slideScroll.hasClients) _slideScroll.jumpTo(0);
    }
  }

  void _selectSlide(int next) {
    setState(() => _index = next);
    if (_slideScroll.hasClients) _slideScroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;
    final slides = widget.doc.sections;
    if (slides.isEmpty) return const SizedBox.shrink();
    final idx = _index.clamp(0, slides.length - 1);
    final slide = slides[idx];
    final validImages = slide.imagePaths.where((img) => img.isNotEmpty && File(img).existsSync()).toList();
    final lines = slide.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final slideCard = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 顶部装饰细条
          Container(height: 3, color: p.accent),
          Expanded(
            child: PreviewScrollbar(
              controller: _slideScroll,
              child: SingleChildScrollView(
                controller: _slideScroll,
                padding: EdgeInsets.fromLTRB(
                  widget.compact ? Insets.md : Insets.lg,
                  widget.compact ? Insets.md : Insets.lg,
                  widget.compact ? Insets.lg : 24,
                  widget.compact ? Insets.md : 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (slide.subtitle.isNotEmpty) ...[
                      SelectableText(
                        slide.subtitle,
                        style: (widget.compact ? context.text.titleSmall : context.text.titleMedium)?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: p.text,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: Insets.sm),
                      Container(width: 36, height: 2, color: p.accent.withValues(alpha: 0.6)),
                      const SizedBox(height: Insets.md),
                    ],
                    if (validImages.isNotEmpty) ...[
                      Wrap(
                        spacing: Insets.sm,
                        runSpacing: Insets.sm,
                        children: [
                          for (final img in validImages)
                            GestureDetector(
                              onTap: widget.onTapImage == null ? null : () => widget.onTapImage!(img),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(context.shape.sm),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: validImages.length == 1 ? 190 : 120,
                                    maxWidth: validImages.length == 1 ? 420 : 210,
                                  ),
                                  child: Image.file(
                                    File(img),
                                    fit: BoxFit.contain,
                                    cacheWidth: 960,
                                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (lines.isNotEmpty) const SizedBox(height: Insets.md),
                    ],
                    for (final line in lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 7, right: 8),
                              child: Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: p.accent.withValues(alpha: 0.75),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Expanded(
                              child: SelectableText(
                                line,
                                style: context.text.bodyMedium?.copyWith(height: 1.5, color: p.text),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // 画布底栏页码角标
          Divider(height: 1, color: p.border.withValues(alpha: 0.7)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: 6),
            child: Row(
              children: [
                Text(
                  slide.heading,
                  style: context.text.labelSmall?.copyWith(color: p.textFaint),
                ),
                const Spacer(),
                Text(
                  '${idx + 1} / ${slides.length}',
                  style: context.text.labelSmall?.copyWith(color: p.textFaint),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (!widget.compact)
          PreviewToolbar(
            leading: [
              PreviewBadge(label: 'PPTX · ${l.previewPdfPage(idx + 1, slides.length)}'),
              if (widget.doc.title.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: Text(
                    widget.doc.title,
                    style: context.text.bodySmall?.copyWith(color: p.textDim),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            trailing: [
              PreviewActionPill(
                icon: AppIcons.chevronLeft,
                enabled: idx > 0,
                onTap: () => _selectSlide(idx - 1),
              ),
              PreviewActionPill(
                icon: AppIcons.chevronRight,
                enabled: idx < slides.length - 1,
                onTap: () => _selectSlide(idx + 1),
              ),
            ],
          ),
        // 桌面端铺满可用舞台高度并配合常驻滚动条，避免 16:9 过矮裁切文字；紧凑/移动端保持 16:9 卡片
        if (widget.expand)
          Expanded(child: slideCard)
        else
          AspectRatio(
            aspectRatio: widget.compact ? 16 / 10 : 16 / 9,
            child: slideCard,
          ),
        // 底部页码胶片快速跳转条
        if (!widget.compact && slides.length > 1) ...[
          const SizedBox(height: Insets.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < slides.length; i++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: PreviewPillToggle(
                      label: '${i + 1}',
                      selected: i == idx,
                      onTap: () => _selectSlide(i),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (widget.doc.truncated) ...[
          const SizedBox(height: Insets.xs),
          Text(l.previewDocTruncated, style: context.text.bodySmall?.copyWith(color: p.textDim)),
        ],
      ],
    );
  }
}

/// 零依赖平台原生封面图（Windows IShellItemImageFactory / Android 缩略图）。
class NativeFilePreviewBanner extends StatefulWidget {
  const NativeFilePreviewBanner({
    super.key,
    required this.localPath,
    this.onTapImage,
  });

  final String localPath;
  final ValueChanged<String>? onTapImage;

  @override
  State<NativeFilePreviewBanner> createState() => _NativeFilePreviewBannerState();
}

class _NativeFilePreviewBannerState extends State<NativeFilePreviewBanner> {
  Future<String?>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant NativeFilePreviewBanner old) {
    super.didUpdateWidget(old);
    if (old.localPath != widget.localPath) {
      _load();
    }
  }

  void _load() {
    final p = widget.localPath;
    if (p.isEmpty) {
      _future = null;
      return;
    }
    if (Platform.isAndroid) {
      _future = Host.fileThumbnail(p, maxSize: 720)
          .then((m) => m?['path'] as String?)
          .catchError((Object _) => null);
    } else if (Platform.isWindows) {
      _future = desktopFileThumbnail(p, maxSize: 960).catchError((Object _) => null);
    } else {
      _future = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fut = _future;
    if (fut == null) return const SizedBox.shrink();
    final p = context.palette;
    return FutureBuilder<String?>(
      future: fut,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: Insets.md),
            child: Center(child: ThemedSpinner(strokeWidth: 2)),
          );
        }
        final imgPath = snap.data;
        if (imgPath == null || imgPath.isEmpty || !File(imgPath).existsSync()) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              onTap: widget.onTapImage == null ? null : () => widget.onTapImage!(imgPath),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(context.shape.sm),
                child: Container(
                  color: p.fill,
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: Image.file(
                    File(imgPath),
                    fit: BoxFit.contain,
                    cacheWidth: 1280,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Insets.md),
          ],
        );
      },
    );
  }
}
