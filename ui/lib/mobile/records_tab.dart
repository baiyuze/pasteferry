import 'dart:io';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../gen/pasteferry/v1/daemon.pb.dart';
import '../i18n.dart';
import '../icons.dart';
import '../main.dart' show AppScope;
import '../records.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../pixel_theme.dart';
import 'host.dart';
import 'ui.dart';
import '../widgets/star_banner.dart';
import 'record_actions.dart';
import 'record_detail_page.dart';
import '../widgets/backdrop.dart';

/// 复制记录（design/phone-sync.md 3.2.4 节）：搜索、按类型筛选、列表；点开看详情，长按删除。
class RecordsTab extends StatefulWidget {
  const RecordsTab({super.key});

  @override
  State<RecordsTab> createState() => _RecordsTabState();
}

class _RecordsTabState extends State<RecordsTab> {
  RecordFilter _filter = RecordFilter.all;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l = context.l10n;
    final p = context.palette;
    final source = state.searching ? (state.searchResults ?? const <ClipRecord>[]) : state.records;
    final records = source.where(_filter.matches).toList();

    final groups = groupRecordsByDay(records);
    final now = DateTime.now();
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(child: MobileHeader(title: l.mTabRecords)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.md),
              child: Column(
                children: [
                  MobileSearchField(hint: l.searchHint, onChanged: state.search),
                  const SizedBox(height: Insets.md),
                  MobileSegmented<RecordFilter>(
                    value: _filter,
                    segments: [for (final f in RecordFilter.values) (f, f.label(l))],
                    onChanged: (f) => setState(() => _filter = f),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: LanNotice()),
          SliverToBoxAdapter(
            child: StarBanner(
              openUrl: Host.openUrl,
              padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.md),
            ),
          ),
          if (records.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.xl, Insets.xl, 96),
                child: EmptyState(
                  icon: AppIcons.clock,
                  title: state.searching
                      ? l.searchEmptyTitle(state.searchQuery)
                      : _filter == RecordFilter.all
                      ? l.historyEmptyTitle
                      : l.historyEmptyFilteredTitle,
                  description: state.searching ? l.searchEmptyBody : l.historyEmptySubtitle,
                ),
              ),
            )
          else ...[
            for (var g = 0; g < groups.length; g++) ...[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  Insets.lg + 4,
                  g == 0 ? 0 : Insets.md,
                  Insets.lg + 4,
                  Insets.xs + 2,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Text(
                        dayGroupLabel(groups[g].day, l, now: now),
                        style: context.text.labelMedium?.copyWith(
                          color: p.textDim,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${groups[g].records.length}',
                        style: context.text.labelSmall?.copyWith(color: p.textFaint),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  Insets.lg,
                  0,
                  Insets.lg,
                  g == groups.length - 1 ? Insets.xl : 0,
                ),
                sliver: DecoratedSliver(
                  decoration: BoxDecoration(
                    color: context.panel(p.surface),
                    borderRadius: BorderRadius.circular(context.shape.lg),
                    border: Border.all(color: p.border),
                  ),
                  sliver: SliverList.separated(
                    itemCount: groups[g].records.length,
                    // 分隔线从文字处开始：左边距 16 + 图标 40 + 间距 12
                    separatorBuilder: (_, _) => const ThemedDivider(indent: 68, height: 1),
                    itemBuilder: (context, i) => _RecordRow(
                      record: groups[g].records[i],
                      first: i == 0,
                      last: i == groups[g].records.length - 1,
                      query: state.searching ? state.searchQuery : null,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// 一行记录：左边类型图标（图片换成缩略图），中间内容与「来自 × · 大小 · 时间」，
/// 右边文字是「复制」，图片和文件是箭头（点开再复制、保存、分享）。和网页的一行一样。
class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record, required this.first, required this.last, this.query});

  final ClipRecord record;
  final bool first;
  final bool last;
  final String? query;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final p = context.palette;
    final l = context.l10n;
    final state = AppScope.of(context);
    final note = statusNote(r);
    final progress = state.progressOf(r.id);
    final media = isMedia(r);
    return InkWell(
      borderRadius: BorderRadius.vertical(
        top: first ? Radius.circular(context.shape.lg) : Radius.zero,
        bottom: last ? Radius.circular(context.shape.lg) : Radius.zero,
      ),
      onTap: () => openRecordDetail(context, r, query: query),
      onLongPress: () => confirmDelete(context, r),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(Insets.lg, Insets.md, Insets.sm, Insets.md),
        child: Row(
          children: [
            Align(alignment: Alignment.topCenter, child: RecordThumb(record: r)),
            const SizedBox(width: Insets.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contentTitle(r, query: query),
                    maxLines: media ? 1 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, height: 1.375),
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: recordSource(r),
                          style: r.outgoing ? TextStyle(color: p.accent) : null,
                        ),
                        TextSpan(
                          text: [
                            if (r.totalSize > 0) humanBytes(r.totalSize.toInt()),
                            relativeTime(recordTime(r)),
                          ].map((e) => ' · $e').join(),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: p.textDim),
                  ),
                  if (note != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        note,
                        style: TextStyle(
                          fontSize: 13,
                          color: r.status == ClipStatus.CLIP_STATUS_FAILED ? p.danger : p.textDim,
                        ),
                      ),
                    ),
                  if (r.status == ClipStatus.CLIP_STATUS_FETCHING) ...[
                    const SizedBox(height: 6),
                    ThemedProgressBar(value: progress, minHeight: 3, borderRadius: BorderRadius.circular(context.shape.scaled(2))),
                  ],
                ],
              ),
            ),
            const SizedBox(width: Insets.xs),
            if (media)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: Insets.xs),
                child: DirectionalIcon(AppIcons.chevronRight, size: 20, color: p.textFaint),
              )
            else
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
                onPressed: () => runRecordAction(context, r, RecordAction.copy),
                child: Text(l.mCopy),
              ),
          ],
        ),
      ),
    );
  }
}

/// 列表里标题下面要补充的状态：还没下载、下载中、失败、过期。就绪时为 null
String? statusNote(ClipRecord r) {
  final l = appL10n;
  return switch (r.status) {
    ClipStatus.CLIP_STATUS_REMOTE_ONLY => l.mNotDownloaded,
    ClipStatus.CLIP_STATUS_FETCHING => l.mDownloading,
    ClipStatus.CLIP_STATUS_FAILED => l.transferFailed,
    ClipStatus.CLIP_STATUS_EXPIRED => l.expired,
    _ => null,
  };
}

/// 行首 40×40：图片显示缩略图，其他显示类型图标，和网页一样不加底色。
class RecordThumb extends StatelessWidget {
  const RecordThumb({super.key, required this.record, this.size = 40});

  final ClipRecord record;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final r = record;
    final image = r.status == ClipStatus.CLIP_STATUS_READY && r.imageCount > 0;
    final icon = Icon(kindIcon(r), size: 24, color: p.textDim);
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.shape.sm),
        child: image ? _Preview(clipId: r.id, fallback: Center(child: icon)) : Center(child: icon),
      ),
    );
  }
}

/// 记录里第一张图片。路径由 Go 核心给出（HEIC 之类先转成 PNG），按记录缓存
class _Preview extends StatelessWidget {
  const _Preview({required this.clipId, required this.fallback});

  final String clipId;
  final Widget fallback;

  static final _paths = <String, Future<String>>{};

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final path = _paths.putIfAbsent(clipId, () => state.imagePreview(clipId).then((g) => g.path));
    return FutureBuilder<String>(
      future: path,
      builder: (context, snap) {
        if (snap.hasError) {
          _paths.remove(clipId);
          return fallback;
        }
        if (!snap.hasData) return fallback;
        return Image.file(
          File(snap.data!),
          fit: BoxFit.cover,
          cacheWidth: 160,
          errorBuilder: (_, _, _) => fallback,
        );
      },
    );
  }
}

Future<void> confirmDelete(BuildContext context, ClipRecord r) async {
  final l = context.l10n;
  final state = AppScope.read(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.mDeleteConfirm),
      content: Text(contentTitle(r), maxLines: 3, overflow: TextOverflow.ellipsis),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: ctx.palette.danger),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.mDelete),
        ),
      ],
    ),
  );
  if (ok != true) return;
  try {
    await state.deleteRecords(ids: [r.id]);
    if (context.mounted) showToast(context, l.deleted);
  } catch (e) {
    if (context.mounted) showToast(context, AppState.describeError(e), error: true);
  }
}

/// 点开一条记录：跳入独立详情页（全文、高清图片/全屏缩放、多图滑动、文件/压缩包/文档预览与系统打开）。
Future<void> showRecordSheet(BuildContext context, ClipRecord r) => openRecordDetail(context, r);

