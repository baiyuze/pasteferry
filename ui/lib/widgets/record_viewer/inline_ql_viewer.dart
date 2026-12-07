import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme.dart';
import 'preview_toolbar.dart';

/// macOS 原生内嵌 Quick Look 视图（`QLPreviewView`，0 KB 打包增量）：
/// 直接在右侧面板呈现 PPT/PPTX、Word、Pages、Keynote、Numbers 等原版视觉排版。
/// 监听 `PreviewLifecycle.modalOverlayDepth` 与 `releaseRevision`，弹窗盖上或窗口隐藏时主动让出/释放资源。
class InlineMacQuickLookView extends StatelessWidget {
  const InlineMacQuickLookView({
    super.key,
    required this.localPath,
    this.height,
    this.placeholderTitle,
  });

  final String localPath;
  final double? height;
  final String? placeholderTitle;

  @override
  Widget build(BuildContext context) {
    if (!Platform.isMacOS || localPath.isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    return ValueListenableBuilder<int>(
      valueListenable: PreviewLifecycle.modalOverlayDepth,
      builder: (context, modalDepth, _) {
        if (modalDepth > 0) {
          return Container(
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.fill,
              borderRadius: BorderRadius.circular(context.shape.md),
              border: Border.all(color: p.border),
            ),
            child: Text(
              placeholderTitle ?? localPath.split('/').last,
              style: context.text.bodySmall?.copyWith(color: p.textDim),
            ),
          );
        }
        return ValueListenableBuilder<int>(
          valueListenable: PreviewLifecycle.releaseRevision,
          builder: (context, rev, _) {
            final innerRadius = (context.shape.md - 1).clamp(0.0, 24.0);
            return Container(
              height: height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(context.shape.md),
                border: Border.all(color: p.border),
              ),
              // 右侧预留 6px 给原生 QuickLook 滚动条，避免被圆角边框裁切遮挡
              child: Padding(
                padding: const EdgeInsets.fromLTRB(2, 2, 6, 2),
                child: AppKitView(
                  key: ValueKey('ql_${rev}_${innerRadius}_$localPath'),
                  viewType: 'com.pasteferry.app/ql_preview_view',
                  creationParams: {'path': localPath, 'cornerRadius': (innerRadius - 2).clamp(0.0, 20.0)},
                  creationParamsCodec: const StandardMessageCodec(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
