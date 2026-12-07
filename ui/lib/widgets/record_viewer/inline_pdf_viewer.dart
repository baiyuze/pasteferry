import 'dart:io';

import 'package:flutter/material.dart';

import '../../i18n.dart';
import '../../icons.dart';
import '../../platform.dart';
import '../../theme.dart';
import '../../pixel_art.dart';
import 'preview_toolbar.dart';

/// 跨端内联多页 PDF 预览组件（直接在右侧面板阅读翻页与缩放，0 MB 第三方引擎捆绑）：
/// - macOS：原生 PDFKit
/// - Android：原生 PdfRenderer
/// - Linux：系统 pdftoppm / pdfinfo
/// - Windows：系统 pdftoppm 或 Shell 高清首页渲染
/// 严格控制内存：内存中最多只保留最近 3 页位图路径，切页或切记录自动取消旧请求。
class InlinePdfViewer extends StatefulWidget {
  const InlinePdfViewer({
    super.key,
    required this.localPath,
    this.compact = false,
    this.maxHeight = 460,
    this.expand = false,
    this.onTapFullScreen,
  });

  final String localPath;
  final bool compact;
  final double maxHeight;
  final bool expand;
  final ValueChanged<String>? onTapFullScreen;

  @override
  State<InlinePdfViewer> createState() => _InlinePdfViewerState();
}

class _InlinePdfViewerState extends State<InlinePdfViewer> {
  int _gen = 0;
  int _page = 0;
  int _pageCount = 0;
  double _zoom = 1.0;
  bool _loading = true;
  bool _failed = false;
  PdfPageRenderResult? _current;
  final Map<int, PdfPageRenderResult> _pageCache = {};
  final ScrollController _vScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPage(0);
  }

  @override
  void didUpdateWidget(covariant InlinePdfViewer old) {
    super.didUpdateWidget(old);
    if (old.localPath != widget.localPath) {
      _evictAllPages();
      _page = 0;
      _pageCount = 0;
      _zoom = 1.0;
      _current = null;
      _loadPage(0);
    }
  }

  @override
  void dispose() {
    _gen++;
    _evictAllPages();
    _vScroll.dispose();
    super.dispose();
  }

  void _evictAllPages() {
    for (final entry in _pageCache.values) {
      FileImage(File(entry.path)).evict();
    }
    _pageCache.clear();
  }

  Future<void> _loadPage(int target) async {
    final seq = ++_gen;
    final cached = _pageCache[target];
    if (cached != null && File(cached.path).existsSync()) {
      if (_vScroll.hasClients) _vScroll.jumpTo(0);
      setState(() {
        _page = target;
        _pageCount = cached.pageCount;
        _current = cached;
        _loading = false;
        _failed = false;
      });
      return;
    }

    setState(() {
      _page = target;
      _loading = true;
      _failed = false;
    });

    final res = await renderPdfPage(
      widget.localPath,
      page: target,
      maxSize: widget.compact ? 960 : 1440,
    );
    if (!mounted || seq != _gen) return;
    if (res == null || res.path.isEmpty || !File(res.path).existsSync()) {
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    // 严格内存上限：只保留 3 页以内缓存，超出时主动逐出最远页纹理
    while (_pageCache.length >= 3) {
      final oldestKey = _pageCache.keys.first;
      final removed = _pageCache.remove(oldestKey);
      if (removed != null) FileImage(File(removed.path)).evict();
    }
    _pageCache[res.page] = res;
    if (_vScroll.hasClients) _vScroll.jumpTo(0);
    setState(() {
      _page = res.page;
      _pageCount = res.pageCount;
      _current = res;
      _loading = false;
      _failed = false;
    });
  }

  void _step(int delta) {
    if (_pageCount < 2) return;
    final next = (_page + delta).clamp(0, _pageCount - 1);
    if (next != _page) _loadPage(next);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = context.l10n;

    if (_failed && _current == null) {
      return Container(
        padding: const EdgeInsets.all(Insets.lg),
        decoration: BoxDecoration(
          color: p.fill,
          borderRadius: BorderRadius.circular(context.shape.md),
          border: Border.all(color: p.border),
        ),
        child: Column(
          children: [
            Icon(AppIcons.docRichtext, size: 32, color: p.textDim),
            const SizedBox(height: Insets.sm),
            Text(l.previewNoInline, style: context.text.bodySmall?.copyWith(color: p.textDim), textAlign: TextAlign.center),
          ],
        ),
      );
    }

    final stageH = widget.compact ? 220.0 : widget.maxHeight;
    final imgPath = _current?.path;

    final stageBox = Container(
      height: widget.expand ? null : stageH,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (imgPath != null && File(imgPath).existsSync())
            LayoutBuilder(
              builder: (context, constraints) {
                // 右侧预留 22px 给常驻圆角滚动条，底部预留 28px 留白，避免 Windows 贴边遮挡且滚到底部反馈明确
                final targetW = (constraints.maxWidth - 36) * _zoom;
                return PreviewScrollbar(
                  controller: _vScroll,
                  child: SingleChildScrollView(
                    controller: _vScroll,
                    padding: const EdgeInsets.fromLTRB(Insets.md, Insets.md, 22, 28),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: GestureDetector(
                        onTap: widget.onTapFullScreen == null ? null : () => widget.onTapFullScreen!(imgPath),
                        child: MouseRegion(
                          cursor: widget.onTapFullScreen == null ? MouseCursor.defer : SystemMouseCursors.click,
                          child: Container(
                            width: targetW.clamp(180.0, 2400.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Image.file(
                              File(imgPath),
                              fit: BoxFit.contain,
                              cacheWidth: 1600,
                              gaplessPlayback: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          if (_loading)
            const Center(child: ThemedSpinner(strokeWidth: 2)),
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
              PreviewBadge(
                label: _pageCount > 0 ? 'PDF · ${l.previewPdfPage(_page + 1, _pageCount)}' : 'PDF',
              ),
              if (_pageCount > 1) ...[
                PreviewActionPill(
                  icon: AppIcons.chevronLeft,
                  enabled: _page > 0 && !_loading,
                  onTap: () => _step(-1),
                ),
                PreviewActionPill(
                  icon: AppIcons.chevronRight,
                  enabled: _page < _pageCount - 1 && !_loading,
                  onTap: () => _step(1),
                ),
              ],
            ],
            trailing: [
              PreviewActionPill(
                icon: Icons.remove_rounded,
                enabled: _zoom > 0.75,
                onTap: () => setState(() => _zoom = (_zoom - 0.25).clamp(0.75, 2.5)),
              ),
              PreviewBadge(label: '${(_zoom * 100).round()}%'),
              PreviewActionPill(
                icon: Icons.add_rounded,
                enabled: _zoom < 2.5,
                onTap: () => setState(() => _zoom = (_zoom + 0.25).clamp(0.75, 2.5)),
              ),
              if (imgPath != null && widget.onTapFullScreen != null)
                PreviewActionPill(
                  icon: AppIcons.expand,
                  tooltip: l.previewFullscreen,
                  onTap: () => widget.onTapFullScreen!(imgPath),
                ),
            ],
          ),
        if (widget.expand) Expanded(child: stageBox) else stageBox,
      ],
    );
  }
}
