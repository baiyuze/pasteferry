import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';

import '../../gen/pasteferry/v1/daemon.pb.dart';
import '../../i18n.dart';
import '../../icons.dart';
import '../../platform.dart';
import '../../theme.dart';
import '../backdrop.dart';
import '../send_dialog.dart' show revealLabel;
import 'file_preview_body.dart';
import 'preview_toolbar.dart';

/// 抽离的通用文件预览面板：封装头部操作栏（打开 / 访达显示 / 快速查看 / 关闭）+ [FilePreviewBody]。
/// 供复制记录、隔空传送与共享空间统一复用，支持代码、Markdown、HTML、图片、PDF、音视频、Office 文档、表格与压缩包。
class FilePreviewPane extends StatelessWidget {
  const FilePreviewPane({
    super.key,
    required this.title,
    required this.entries,
    required this.loadPreview,
    this.subtitle,
    this.localPath,
    this.ownerKey = '',
    this.onClose,
    this.extraActions = const [],
  });

  final String title;
  final String? subtitle;
  final String? localPath;
  final List<LocalFileEntry> entries;
  final FilePreviewLoader loadPreview;
  final String ownerKey;
  final VoidCallback? onClose;
  final List<Widget> extraActions;

  /// 将共享空间条目直接映射为 [LocalFileEntry] 以复用 [FilePreviewBody]。
  static LocalFileEntry entryFromSharedSpace(SharedSpaceEntryItem item) {
    return LocalFileEntry(
      name: item.name,
      relativePath: item.relPath,
      localPath: item.localPath,
      size: Int64(item.size.toInt()),
      isDir: item.isDir,
      previewKind: item.previewKind,
      imageIndex: -1,
      mimeType: item.mimeType,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final path = localPath ?? '';
    final canOpen = path.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: context.panel(p.surface),
        border: BorderDirectional(start: BorderSide(color: p.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(
              Insets.md,
              Insets.sm + 2,
              Insets.sm,
              Insets.sm + 2,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            child: PreviewToolbar(
              bottomGap: 0,
              leading: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: p.textDim,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              trailing: [
                ...extraActions,
                if (canOpen && Platform.isMacOS)
                  IconButton(
                    tooltip: '快速查看',
                    icon: Icon(AppIcons.eye, size: 16),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => quickLookFiles([path]),
                  ),
                if (canOpen)
                  IconButton(
                    tooltip: '用默认应用打开',
                    icon: Icon(AppIcons.openExternal, size: 16),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => openFile(path),
                  ),
                if (canOpen)
                  IconButton(
                    tooltip: revealLabel(context.l10n),
                    icon: Icon(AppIcons.folder, size: 16),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => revealFile(path),
                  ),
                if (onClose != null)
                  IconButton(
                    tooltip: '关闭预览',
                    icon: Icon(AppIcons.xmark, size: 16),
                    visualDensity: VisualDensity.compact,
                    onPressed: onClose,
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(Insets.md),
              child: FilePreviewBody(
                key: ValueKey('shared-preview-$ownerKey'),
                entries: entries,
                loadPreview: loadPreview,
                ownerKey: ownerKey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
