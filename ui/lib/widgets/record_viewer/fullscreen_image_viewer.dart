import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../gen/pasteferry/v1/daemon.pb.dart';
import '../../i18n.dart';
import '../../icons.dart';
import '../../theme.dart';
import '../../pixel_art.dart';
import '../record_hover.dart';
import 'checkerboard.dart';
import 'preview_toolbar.dart';

/// 全屏沉浸式看图器：支持单文件直接看图，也支持多图记录左右滑动/方向键翻页、双指与滚轮缩放、双击放大、底纹切换。
Future<void> showFullScreenImage(
  BuildContext context, {
  String? filePath,
  String? title,
  String? clipId,
  RecordDetails? details,
  int initialIndex = 0,
  int totalCount = 1,
  List<Widget> Function(BuildContext, String? currentPath)? bottomActions,
}) {
  return PreviewLifecycle.runWithModalOverlay<void>(
    () => Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => FullScreenImageViewer(
          filePath: filePath,
          title: title,
          clipId: clipId,
          details: details,
          initialIndex: initialIndex,
          totalCount: totalCount,
          bottomActions: bottomActions,
        ),
      ),
    ),
  );
}

class FullScreenImageViewer extends StatefulWidget {
  const FullScreenImageViewer({
    super.key,
    this.filePath,
    this.title,
    this.clipId,
    this.details,
    this.initialIndex = 0,
    this.totalCount = 1,
    this.bottomActions,
  });

  final String? filePath;
  final String? title;
  final String? clipId;
  final RecordDetails? details;
  final int initialIndex;
  final int totalCount;
  final List<Widget> Function(BuildContext, String? currentPath)? bottomActions;

  @override
  State<FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<FullScreenImageViewer> {
  late final PageController _pageController;
  late int _index;
  late int _count;
  bool _checkerboard = false;
  bool _chromeVisible = true;
  bool _zoomed = false;
  final Map<int, Future<GetImagePreviewResponse>> _cache = {};
  final Map<int, String> _resolvedPaths = {};
  final Map<int, String> _resolvedNames = {};

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _count = widget.totalCount < 1 ? 1 : widget.totalCount;
    _pageController = PageController(initialPage: _index);
    if (widget.filePath != null) {
      _resolvedPaths[0] = widget.filePath!;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<GetImagePreviewResponse> _loadIndex(int idx) {
    return _cache.putIfAbsent(idx, () async {
      final res = await widget.details!.imagePreview(widget.clipId!, index: idx);
      if (mounted) {
        setState(() {
          if (res.count > 0) _count = res.count;
          _resolvedPaths[idx] = res.path;
          if (res.name.isNotEmpty) _resolvedNames[idx] = res.name;
        });
      }
      return res;
    });
  }

  void _step(int delta) {
    if (_count < 2) return;
    final next = (_index + delta).clamp(0, _count - 1);
    if (next == _index) return;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final currentName = _resolvedNames[_index] ?? widget.title ?? l.imagePreviewTitle;
    final currentPath = _resolvedPaths[_index] ?? (widget.clipId == null ? widget.filePath : null);
    final backDir = Directionality.of(context) == TextDirection.rtl ? 1 : -1;

    final body = Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Checkerboard(
              enabled: _checkerboard,
              darkBackdrop: true,
              squareSize: 14,
              child: PageView.builder(
                controller: _pageController,
                physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                itemCount: _count,
                onPageChanged: (i) => setState(() {
                  _index = i;
                  _zoomed = false;
                }),
                itemBuilder: (context, i) => _ZoomablePage(
                  filePath: widget.clipId == null ? widget.filePath : null,
                  future: widget.clipId != null && widget.details != null ? _loadIndex(i) : null,
                  onTap: () => setState(() => _chromeVisible = !_chromeVisible),
                  onZoomChanged: (z) {
                    if (z != _zoomed) setState(() => _zoomed = z);
                  },
                ),
              ),
            ),
          ),
          if (_chromeVisible)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xCC000000), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    // macOS 主窗口采用 fullSizeContentView 透明标题栏，左侧留出 80px 彻底避开红绿灯按钮
                    padding: EdgeInsets.fromLTRB(
                      Platform.isMacOS ? 80 : Insets.sm,
                      Platform.isMacOS ? 6 : Insets.xs,
                      Insets.md,
                      Insets.sm,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: l.closePreview,
                          color: Colors.white,
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(AppIcons.xmark),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                currentName,
                                style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (_count > 1)
                                Text(
                                  '${_index + 1} / $_count',
                                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                        if (_count > 1 && !Platform.isAndroid) ...[
                          IconButton(
                            tooltip: l.previousImage,
                            color: Colors.white,
                            onPressed: _index > 0 ? () => _step(-1) : null,
                            icon: DirectionalIcon(AppIcons.chevronLeft, size: 18),
                          ),
                          IconButton(
                            tooltip: l.nextImage,
                            color: Colors.white,
                            onPressed: _index < _count - 1 ? () => _step(1) : null,
                            icon: DirectionalIcon(AppIcons.chevronRight, size: 18),
                          ),
                        ],
                        IconButton(
                          tooltip: l.previewToggleBackdrop,
                          color: _checkerboard ? context.palette.accent : Colors.white,
                          onPressed: () => setState(() => _checkerboard = !_checkerboard),
                          icon: const Icon(Icons.grid_on_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_chromeVisible && widget.bottomActions != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0xD9000000), Colors.transparent],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.md),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: Insets.md,
                      runSpacing: Insets.sm,
                      children: widget.bottomActions!(context, currentPath),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.pop(context),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(backDir),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(-backDir),
      },
      child: Focus(autofocus: true, child: body),
    );
  }
}

class _ZoomablePage extends StatefulWidget {
  const _ZoomablePage({
    this.filePath,
    this.future,
    required this.onTap,
    required this.onZoomChanged,
  });

  final String? filePath;
  final Future<GetImagePreviewResponse>? future;
  final VoidCallback onTap;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePage> createState() => _ZoomablePageState();
}

class _ZoomablePageState extends State<_ZoomablePage> {
  final _ctrl = TransformationController();
  Offset _doubleTapPos = Offset.zero;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_handleTransform);
  }

  @override
  void dispose() {
    _ctrl.removeListener(_handleTransform);
    _ctrl.dispose();
    super.dispose();
  }

  void _handleTransform() {
    final scale = _ctrl.value.getMaxScaleOnAxis();
    widget.onZoomChanged(scale > 1.05);
  }

  void _handleDoubleTap() {
    final scale = _ctrl.value.getMaxScaleOnAxis();
    if (scale > 1.1) {
      _ctrl.value = Matrix4.identity();
    } else {
      const target = 2.5;
      final dx = -_doubleTapPos.dx * (target - 1);
      final dy = -_doubleTapPos.dy * (target - 1);
      _ctrl.value = Matrix4.identity()
        ..translateByDouble(dx, dy, 0, 1)
        ..scaleByDouble(target, target, 1, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final direct = widget.filePath;
    if (direct != null) {
      return _viewer(direct);
    }
    return FutureBuilder<GetImagePreviewResponse>(
      future: widget.future,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: Text(
              context.l10n.previewUnreadable,
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: ThemedSpinner(strokeWidth: 2));
        }
        return _viewer(snap.data!.path);
      },
    );
  }

  Widget _viewer(String path) {
    return GestureDetector(
      onTap: widget.onTap,
      onDoubleTapDown: (d) => _doubleTapPos = d.localPosition,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _ctrl,
        minScale: 0.8,
        maxScale: 6.0,
        trackpadScrollCausesScale: true,
        child: SizedBox.expand(
          child: Image(
            image: ResizeImage(
              FileImage(File(path)),
              width: 2560,
              height: 2560,
              policy: ResizeImagePolicy.fit,
            ),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Center(
              child: Text(
                context.l10n.previewUnreadable,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
