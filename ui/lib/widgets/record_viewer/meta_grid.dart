import 'dart:io';

import 'package:flutter/material.dart';

import '../../gen/pasteferry/v1/daemon.pb.dart';
import '../../i18n.dart';
import '../../records.dart';
import '../../theme.dart';
import '../common.dart';

/// 单条元信息键值对（参考 UniClipboard 右栏的卡片式元信息）。
class MetaEntry {
  const MetaEntry(this.label, this.value);

  final String label;
  final String value;
}

class RecordMetaGrid extends StatelessWidget {
  const RecordMetaGrid({super.key, required this.entries, this.compact = false});

  final List<MetaEntry> entries;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    return LayoutBuilder(
      builder: (context, box) {
        final cols = compact
            ? 2
            : box.maxWidth >= 460
                ? 3
                : 2;
        const gap = Insets.sm;
        final itemWidth = ((box.maxWidth - gap * (cols - 1)) / cols).clamp(100.0, 260.0);
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final e in entries)
              Container(
                width: itemWidth,
                padding: EdgeInsets.symmetric(
                  horizontal: Insets.md,
                  vertical: compact ? Insets.xs + 2 : Insets.sm,
                ),
                decoration: BoxDecoration(
                  color: p.fill,
                  borderRadius: BorderRadius.circular(context.shape.sm),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      e.label,
                      style: context.text.labelSmall?.copyWith(color: p.textFaint),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      e.value,
                      style: context.text.labelMedium?.copyWith(color: p.text, fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 按记录与详情拼出统一的元信息卡片列表。
List<MetaEntry> buildRecordMetaEntries(
  BuildContext context,
  ClipRecord r,
  ClipDetail? detail, {
  String? extraSubtype,
}) {
  final l = context.l10n;
  final entries = <MetaEntry>[];

  final typeLabel = switch (r.kind) {
    _ when r.isLink => l.filterLink,
    ClipKind.CLIP_KIND_IMAGE => l.filterImage,
    ClipKind.CLIP_KIND_FILE => l.filterFile,
    ClipKind.CLIP_KIND_HTML => l.previewHtmlSource,
    _ => extraSubtype ?? l.filterText,
  };
  entries.add(MetaEntry(l.previewMetaType, typeLabel));

  if (r.totalSize > 0) {
    entries.add(MetaEntry(l.previewMetaSize, humanBytes(r.totalSize.toInt())));
  }
  entries.add(MetaEntry(l.previewMetaSource, recordSource(r)));

  final meta = detail?.hasImageMeta() == true ? detail!.imageMeta : null;
  if (meta != null && meta.width > 0 && meta.height > 0) {
    entries.add(MetaEntry(l.previewMetaDimensions, '${meta.width} × ${meta.height}'));
  }
  if (meta != null && meta.format.isNotEmpty) {
    entries.add(MetaEntry(l.previewMetaFormat, meta.format.toUpperCase()));
  }

  if (detail != null && detail.textLength > 0) {
    entries.add(MetaEntry(l.filterText, l.detailChars(detail.textLength)));
  }
  if (detail != null && detail.lineCount > 1) {
    entries.add(MetaEntry(l.previewWrapLines, l.previewLinesCount(detail.lineCount)));
  }

  if (detail != null && detail.sourcePaths.isNotEmpty) {
    final folder = _shortFolder(detail.sourcePaths.first);
    if (folder != null) entries.add(MetaEntry(l.previewMetaPath, folder));
  }

  if (r.favorite) {
    entries.add(MetaEntry(l.previewMetaRetention, l.previewPermanent));
  } else if (r.expiresAtUnix > 0) {
    final exp = DateTime.fromMillisecondsSinceEpoch(r.expiresAtUnix.toInt() * 1000);
    final diff = exp.difference(DateTime.now());
    if (diff.inSeconds > 0) {
      entries.add(MetaEntry(l.previewMetaRetention, durationLabel(l, diff.inSeconds)));
    }
  }
  return entries;
}

String? _shortFolder(String path) {
  if (path.isEmpty) return null;
  var dir = File(path).parent.path;
  final home = Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
  if (home != null && home.isNotEmpty && dir.startsWith(home)) {
    dir = '~${dir.substring(home.length)}';
  }
  return dir;
}
