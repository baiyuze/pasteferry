import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../i18n.dart';
import '../../platform.dart';
import '../../theme.dart';

/// 预览区复制成功提示：Android 显示手机文案，桌面端显示通用剪贴板文案。
String copiedToastText(AppLocalizations l) =>
    Platform.isAndroid ? l.mCopied : l.putOnClipboardDone;

/// 全局预览重资源生命周期协调器：
/// 1. `releaseRevision` 递增时，所有活跃视频播放器、内嵌 WebView / QLPreviewView 立即暂停并销毁释放内存；
/// 2. `modalOverlayDepth > 0` 时，macOS `AppKitView` / Android `AndroidView` 临时让出层级，避免压在 Flutter 弹窗上方。
abstract final class PreviewLifecycle {
  static final ValueNotifier<int> releaseRevision = ValueNotifier<int>(0);
  static final ValueNotifier<int> modalOverlayDepth = ValueNotifier<int>(0);

  static void releaseAllHeavyResources() {
    releaseRevision.value++;
    unawaited(releaseNativePreviews());
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  static Future<T?> runWithModalOverlay<T>(Future<T?> Function() action) async {
    modalOverlayDepth.value++;
    try {
      return await action();
    } finally {
      modalOverlayDepth.value = (modalOverlayDepth.value - 1).clamp(0, 999);
    }
  }
}

/// 预览区内统一紧凑工具栏（严格对齐隔空贴 AppPalette 与像素主题圆角，杜绝原生 FilterChip 违和感）。
class PreviewToolbar extends StatelessWidget {
  const PreviewToolbar({
    super.key,
    required this.leading,
    this.trailing = const [],
    this.bottomGap = Insets.sm,
  });

  final List<Widget> leading;
  final List<Widget> trailing;
  final double bottomGap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Wrap(
              spacing: Insets.xs + 2,
              runSpacing: Insets.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: leading,
            ),
          ),
          if (trailing.isNotEmpty) ...[
            const SizedBox(width: Insets.sm),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < trailing.length; i++) ...[
                  if (i > 0) const SizedBox(width: Insets.xs + 2),
                  trailing[i],
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 贴合隔空贴主题系统的轻量切换胶囊按钮（替代 Material FilterChip / ChoiceChip）。
class PreviewPillToggle extends StatelessWidget {
  const PreviewPillToggle({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.tooltip,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(context.shape.sm);
    final bg = selected ? p.accent.withValues(alpha: 0.14) : p.surface;
    final border = selected ? p.accent.withValues(alpha: 0.55) : p.border;
    final fg = selected ? p.accent : p.textDim;

    final body = Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: border, width: 1),
      ),
      child: InkWell(
        borderRadius: radius,
        hoverColor: selected ? p.accent.withValues(alpha: 0.14) : p.text.withValues(alpha: 0.07),
        highlightColor: p.accent.withValues(alpha: 0.14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: context.text.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: body) : body;
  }
}

/// 贴合隔空贴主题系统的轻量动作胶囊按钮（如复制、缩放、浏览器打开）。
class PreviewActionPill extends StatelessWidget {
  const PreviewActionPill({
    super.key,
    required this.icon,
    this.label,
    required this.onTap,
    this.tooltip,
    this.enabled = true,
  });

  final IconData icon;
  final String? label;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(context.shape.sm);
    final fg = enabled ? p.textDim : p.textFaint;

    final body = Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: p.border, width: 1),
      ),
      child: InkWell(
        borderRadius: radius,
        hoverColor: enabled ? p.text.withValues(alpha: 0.07) : Colors.transparent,
        highlightColor: enabled ? p.accent.withValues(alpha: 0.12) : Colors.transparent,
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: (label == null || label!.isEmpty) ? 7 : 9,
            vertical: 5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              if (label != null && label!.isNotEmpty) ...[
                const SizedBox(width: 5),
                Text(
                  label!,
                  style: context.text.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: body) : body;
  }
}

/// 语言/格式轻量徽标。
class PreviewBadge extends StatelessWidget {
  const PreviewBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(context.shape.sm),
        border: Border.all(color: p.border),
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(
          color: p.textDim,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// 预览区统一圆角常驻可拖动滚动条：
/// - `crossAxisMargin: 5` 与 `mainAxisMargin: 8` 保证滑块在右侧和底部都有清晰留白，
///   既不会被 Windows/macOS 窗口边缘或容器圆角裁切，滚到底部时也能一眼看清已到底；
/// - 内部关闭默认自动滚动条，杜绝嵌套/重复双滚动条。
class PreviewScrollbar extends StatelessWidget {
  const PreviewScrollbar({
    super.key,
    required this.controller,
    required this.child,
    this.thumbVisibility = true,
  });

  final ScrollController controller;
  final Widget child;
  final bool thumbVisibility;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ScrollbarTheme(
      data: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(6),
        radius: const Radius.circular(6),
        crossAxisMargin: 5,
        mainAxisMargin: 8,
        interactive: true,
        thumbVisibility: WidgetStatePropertyAll(thumbVisibility),
        trackVisibility: const WidgetStatePropertyAll(false),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.dragged)) {
            return p.textDim.withValues(alpha: 0.65);
          }
          if (states.contains(WidgetState.hovered)) {
            return p.textDim.withValues(alpha: 0.48);
          }
          return p.textDim.withValues(alpha: 0.34);
        }),
      ),
      child: Scrollbar(
        controller: controller,
        thumbVisibility: thumbVisibility,
        interactive: true,
        notificationPredicate: (n) => n.depth == 0,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: child,
        ),
      ),
    );
  }
}
