import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../gen/pasteferry/v1/daemon.pb.dart';
import '../i18n.dart';
import '../main.dart';
import '../records.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/favorite_actions.dart';
import '../widgets/record_hover.dart';
import '../widgets/record_viewer/checkerboard.dart';
import '../widgets/record_viewer/preview_toolbar.dart';
import '../widgets/record_viewer/record_preview_pane.dart';
import '../widgets/star_banner.dart';
import '../icons.dart';
import '../platform.dart';
import '../pixel_theme.dart';
import '../pixel_art.dart';
import '../widgets/backdrop.dart';

export '../records.dart' show kindIcon, recordTitle, highlightMatches;

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  RecordFilter _filter = RecordFilter.all;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  AppState? _state;
  String? _selectedId;
  bool _splitEnabled = true;
  final ScrollController _listScroll = ScrollController();
  final Set<String> _collapsedDays = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _state = AppScope.read(context);
  }

  @override
  void dispose() {
    // 离开这一页就不再搜索，回来看到的是完整的列表
    _state?.search('', notify: false);
    _search.dispose();
    _searchFocus.dispose();
    _listScroll.dispose();
    super.dispose();
  }

  bool _matches(ClipRecord r) => _filter.matches(r);

  ClipRecord? _resolveSelected(List<ClipRecord>? records) {
    if (records == null || records.isEmpty) return null;
    if (_selectedId != null) {
      for (final r in records) {
        if (r.id == _selectedId) return r;
      }
    }
    return records.first;
  }

  void _stepSelection(List<ClipRecord>? records, int delta) {
    if (records == null || records.isEmpty) return;
    final cur = _resolveSelected(records);
    final idx = cur == null ? 0 : records.indexWhere((r) => r.id == cur.id);
    final next = (idx + delta).clamp(0, records.length - 1);
    final target = records[next];
    final t = recordTime(target);
    final key = recordDayKey(DateTime(t.year, t.month, t.day));
    setState(() {
      _selectedId = target.id;
      _collapsedDays.remove(key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final searching = state.searching;
    // 搜索结果还没回来时为 null，这时列表先空着，不闪一下「没有找到」
    final records = (searching ? state.searchResults : state.records)?.where(_matches).toList();
    final config = state.config;
    final ttl = config?.keepHistoryForever == true
        ? null
        : config?.historyTtlSeconds.toInt();
    final l = context.l10n;
    final count = state.records.length;
    final highlight = searching ? state.searchQuery : null;

    final page = LayoutBuilder(
      builder: (context, constraints) {
        final canSplit = constraints.maxWidth >= 720;
        final showSplit = canSplit && _splitEnabled && records != null && records.isNotEmpty;
        final selected = showSplit ? _resolveSelected(records) : null;

        Widget buildList({required EdgeInsets padding}) {
          final groups = groupRecordsByDay(records!);
          final p = context.palette;
          final now = DateTime.now();
          // 给右侧常驻滚动条留出空间，避免和卡片贴边
          final listPad = EdgeInsets.fromLTRB(
            padding.left,
            padding.top,
            padding.right + 12,
            padding.bottom + Insets.md,
          );
          return PreviewScrollbar(
            controller: _listScroll,
            child: CustomScrollView(
              controller: _listScroll,
              slivers: [
                for (var g = 0; g < groups.length; g++) ...[
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      listPad.left + 4,
                      g == 0 ? listPad.top : Insets.md,
                      listPad.right + 4,
                      Insets.xs + 2,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _DayGroupHeader(
                        label: dayGroupLabel(groups[g].day, l, now: now),
                        count: groups[g].records.length,
                        collapsed: !searching && _collapsedDays.contains(groups[g].key),
                        onToggle: searching
                            ? null
                            : () => setState(() {
                                  final key = groups[g].key;
                                  if (_collapsedDays.contains(key)) {
                                    _collapsedDays.remove(key);
                                  } else {
                                    _collapsedDays.add(key);
                                  }
                                }),
                      ),
                    ),
                  ),
                  if (searching || !_collapsedDays.contains(groups[g].key))
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        listPad.left,
                        0,
                        listPad.right,
                        g == groups.length - 1 ? listPad.bottom : 0,
                      ),
                      sliver: DecoratedSliver(
                        decoration: BoxDecoration(
                          color: context.panel(p.surface),
                          borderRadius: BorderRadius.circular(context.shape.md),
                          border: Border.all(color: p.border),
                        ),
                        sliver: SliverPadding(
                          padding: const EdgeInsets.all(Insets.xs),
                          sliver: SliverList.separated(
                            itemCount: groups[g].records.length,
                            separatorBuilder: (_, _) => const ThemedDivider(indent: 52, endIndent: 8),
                            itemBuilder: (_, i) {
                              final r = groups[g].records[i];
                              return _RecordRow(
                                record: r,
                                highlight: highlight,
                                selected: selected?.id == r.id,
                                enableHoverCard: !showSplit,
                                onSelect: () {
                                  if (showSplit) {
                                    setState(() => _selectedId = r.id);
                                  } else {
                                    showRecordViewerDialog(context, r.id, highlight: highlight);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: l.navHistory,
              subtitle: searching && records != null
                  ? l.searchResultCount(records.length)
                  : state.records.isEmpty
                      ? l.historyEmptySubtitle
                      : ttl == null
                          ? l.historyCount(count)
                          : l.historyCountKept(count, durationLabel(l, ttl)),
              actions: [
                if (canSplit && state.records.isNotEmpty)
                  IconAction(
                    icon: AppIcons.sidebarRight,
                    color: _splitEnabled ? context.palette.accent : null,
                    tooltip: l.previewTogglePane,
                    onTap: () => setState(() => _splitEnabled = !_splitEnabled),
                  ),
                // 搜索时不显示：清空的是全部记录，不只是搜到的这些，放在结果旁边容易误会
                if (state.records.isNotEmpty && !searching)
                  IconAction(
                    icon: AppIcons.trash,
                    tooltip: l.historyClearTooltip,
                    onTap: () => _confirmClear(context, state),
                  ),
              ],
            ),
            // 找记录的两个办法放在一起：搜索框占满剩下的宽度，类型筛选在右边。
            if (state.records.isNotEmpty || searching)
              Padding(
                padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.md),
                child: AdaptiveRow(
                  alignEnd: false,
                  gap: Insets.md,
                  runGap: Insets.sm,
                  children: [
                    SearchField(
                      controller: _search,
                      focusNode: _searchFocus,
                      hint: l.searchHint,
                      clearTooltip: l.searchClear,
                      onChanged: state.search,
                    ),
                    Segmented<RecordFilter>(
                      value: _filter,
                      segments: [for (final f in RecordFilter.values) (f, f.label(l))],
                      onChanged: (f) => setState(() => _filter = f),
                    ),
                  ],
                ),
              ),
            if (_needsPermission(state.status?.clipboardPermission))
              Padding(
                padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.md),
                child: _PermissionNotice(permission: state.status!.clipboardPermission),
              ),
            const StarBanner(
              openUrl: openUrl,
              padding: EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.md),
            ),
            Expanded(
              child: records == null
                  ? const SizedBox.shrink()
                  : records.isEmpty && searching
                  ? EmptyState(
                      icon: AppIcons.search,
                      title: l.searchEmptyTitle(state.searchQuery),
                      description: l.searchEmptyBody,
                    )
                  : records.isEmpty
                  ? EmptyState(
                      icon: _filter == RecordFilter.all ? AppIcons.docOnClipboard : AppIcons.filter,
                      title: _filter == RecordFilter.all ? l.historyEmptyTitle : l.historyEmptyFilteredTitle,
                      description: _filter == RecordFilter.all ? l.historyEmptyBody : null,
                    )
                  : showSplit
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.xl),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: (constraints.maxWidth * 0.43).clamp(300.0, 440.0),
                            child: buildList(padding: EdgeInsets.zero),
                          ),
                          const SizedBox(width: Insets.md),
                          Expanded(
                            child: Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: context.panel(context.palette.surface),
                                borderRadius: BorderRadius.circular(context.shape.md),
                                border: Border.all(color: context.palette.border),
                              ),
                              child: selected == null
                                  ? Center(
                                      child: Text(
                                        l.previewSelectPrompt,
                                        style: context.text.bodyMedium?.copyWith(color: context.palette.textDim),
                                      ),
                                    )
                                  : RecordPreviewPane(
                                      record: selected,
                                      details: state,
                                      highlight: highlight,
                                      onExpandDialog: () =>
                                          showRecordViewerDialog(context, selected.id, highlight: highlight),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : buildList(padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.xl)),
            ),
          ],
        );
      },
    );

    // ⌘F/Ctrl+F 跳到搜索框；焦点不在搜索框时 ↑/↓ 切换预览项、空格打开居中查看窗
    return CallbackShortcuts(
      bindings: {
        SingleActivator(LogicalKeyboardKey.keyF, meta: Platform.isMacOS, control: !Platform.isMacOS):
            _searchFocus.requestFocus,
        if (!_searchFocus.hasFocus) ...{
          const SingleActivator(LogicalKeyboardKey.arrowDown): () => _stepSelection(records, 1),
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => _stepSelection(records, -1),
          const SingleActivator(LogicalKeyboardKey.space): () {
            final cur = _resolveSelected(records);
            if (cur != null) showRecordViewerDialog(context, cur.id, highlight: highlight);
          },
        },
      },
      child: Focus(autofocus: true, child: page),
    );
  }

  static bool _needsPermission(ClipboardPermission? p) =>
      p == ClipboardPermission.CLIPBOARD_PERMISSION_DEFAULT ||
      p == ClipboardPermission.CLIPBOARD_PERMISSION_ASK ||
      p == ClipboardPermission.CLIPBOARD_PERMISSION_ALWAYS_DENY;

  Future<void> _confirmClear(BuildContext context, AppState state) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.clearConfirmTitle),
        content: Text([
          l.clearConfirmBody(Wording.thisDeviceInText),
          // 清空不影响收藏，说一声免得用户以为收藏也没了
          if (state.favorites.isNotEmpty) l.clearKeepsFavorites(state.favorites.length),
        ].join('\n\n')),
        actions: [
          OutlinedButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: ctx.palette.danger),
            child: Text(l.clear),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await state.deleteRecords(all: true);
      if (context.mounted) showToast(context, l.historyCleared);
    } catch (e) {
      if (context.mounted) showToast(context, AppState.describeError(e), error: true);
    }
  }
}

/// 按天分组标题栏（如「今天 · 12」、「昨天 · 8」、「12月5日 · 4」），点击可折叠/展开。
class _DayGroupHeader extends StatelessWidget {
  const _DayGroupHeader({
    required this.label,
    required this.count,
    required this.collapsed,
    this.onToggle,
  });

  final String label;
  final int count;
  final bool collapsed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Row(
        children: [
          Text(
            label,
            style: context.text.labelMedium?.copyWith(
              color: p.textDim,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: p.fill,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: context.text.labelSmall?.copyWith(
                color: p.textFaint,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Spacer(),
          if (onToggle != null)
            Icon(
              collapsed ? AppIcons.chevronRight : Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: p.textFaint,
            ),
        ],
      ),
    );
    if (onToggle == null) return row;
    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(context.shape.sm),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(context.shape.sm),
        hoverColor: p.fill.withValues(alpha: 0.9),
        highlightColor: p.accent.withValues(alpha: 0.08),
        onTap: onToggle,
        child: row,
      ),
    );
  }
}

/// 读剪贴板需要用户授权。没授权时整个产品等于不工作，所以放在最显眼的位置。
class _PermissionNotice extends StatelessWidget {
  const _PermissionNotice({required this.permission});

  final ClipboardPermission permission;

  @override
  Widget build(BuildContext context) {
    final denied = permission == ClipboardPermission.CLIPBOARD_PERMISSION_ALWAYS_DENY;
    final l = context.l10n;
    return Notice(
      title: denied ? l.permDeniedTitle : l.permAskTitle,
      message: denied ? l.permDeniedBody : l.permAskBody,
      action: OutlinedButton(
        onPressed: () async {
          try {
            await AppScope.read(context).requestClipboardPermission();
          } catch (e) {
            if (context.mounted) showToast(context, AppState.describeError(e), error: true);
          }
        },
        child: Text(l.openSystemSettings),
      ),
    );
  }
}

class _RecordRow extends StatefulWidget {
  const _RecordRow({
    required this.record,
    this.highlight,
    this.selected = false,
    this.enableHoverCard = true,
    required this.onSelect,
  });

  final ClipRecord record;

  /// 搜索词：标题里匹配的部分标出来
  final String? highlight;
  final bool selected;
  final bool enableHoverCard;
  final VoidCallback onSelect;

  @override
  State<_RecordRow> createState() => _RecordRowState();
}

class _RecordRowState extends State<_RecordRow> {
  bool _hovered = false;
  bool _busy = false;

  // 窄屏/单列模式下保留悬停提示框；宽屏分栏模式下右侧已常驻完整预览，不再叠浮层
  @override
  Widget build(BuildContext context) {
    final child = _content(context);
    if (!widget.enableHoverCard) return child;
    return RecordHover(record: widget.record, details: AppScope.read(context), child: child);
  }

  Widget _content(BuildContext context) {
    final r = widget.record;
    final p = context.palette;
    final state = AppScope.of(context);
    final outcome = state.clipboardResultOf(r.id);
    final clipboardFailed = r.status == ClipStatus.CLIP_STATUS_READY && r.error.isNotEmpty;
    final detail = switch (r.status) {
      ClipStatus.CLIP_STATUS_REMOTE_ONLY => context.l10n.notReceived,
      ClipStatus.CLIP_STATUS_FETCHING => context.l10n.receivingStatus,
      ClipStatus.CLIP_STATUS_FAILED => r.error.isEmpty ? context.l10n.transferFailed : r.error,
      _ when clipboardFailed => '${context.l10n.clipboardWriteFailed}\n${r.error}',
      _ => switch (outcome?.outcome) {
        ClipboardWriteOutcome.CLIPBOARD_WRITE_OUTCOME_PRESERVED => context.l10n.receivedPreserved,
        ClipboardWriteOutcome.CLIPBOARD_WRITE_OUTCOME_FAILED => context.l10n.clipboardWriteFailed,
        _ => null,
      },
    };
    final selectedBar = context.shape.pixel && widget.selected;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onSelect,
        borderRadius: BorderRadius.circular(context.shape.sm),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
          decoration: selectedBar
              ? BoxDecoration(
                  color: p.selection,
                  border: BorderDirectional(start: BorderSide(color: p.accent, width: 3)),
                )
              : BoxDecoration(
                  color: widget.selected
                      ? p.accent.withValues(alpha: 0.12)
                      : (_hovered ? p.hover : Colors.transparent),
                  borderRadius: BorderRadius.circular(context.shape.sm),
                ),
          child: Row(
            children: [
              // 像素主题：悬停的一行左边出现闪动的 ▶
              if (context.shape.pixel) SizedBox(width: 10, child: _hovered ? const PixelCursor() : null),
              RecordLeadingThumb(record: r, details: state, size: 32, iconSize: 18),
              const SizedBox(width: Insets.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: highlightMatches(
                          recordTitle(r, query: widget.highlight),
                          widget.highlight,
                          TextStyle(backgroundColor: p.accent.withValues(alpha: 0.28)),
                        ),
                      ),
                      style: context.text.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      recordMeta(r),
                      style: context.text.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detail != null) ...[
                      const SizedBox(height: 2),
                      Tooltip(
                        message: outcome?.error.isNotEmpty == true ? outcome!.error : detail,
                        child: Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(color:
                            clipboardFailed || r.status == ClipStatus.CLIP_STATUS_FAILED || outcome?.outcome == ClipboardWriteOutcome.CLIPBOARD_WRITE_OUTCOME_FAILED
                              ? p.danger : p.textDim)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Insets.md),
              _trailing(context, r),
            ],
          ),
        ),
      ),
    );
  }

  /// 星标：已收藏的一直亮着，没收藏的悬停时才出现。
  Widget _star(BuildContext context, ClipRecord r) {
    final l = context.l10n;
    return Visibility(
      visible: _hovered || r.favorited,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: IconAction(
        icon: r.favorited ? AppIcons.starFill : AppIcons.star,
        color: r.favorited ? context.palette.accent : null,
        tooltip: r.favorited ? l.unfavoriteAction : l.favoriteAction,
        onTap: () => toggleFavorite(context, AppScope.read(context), r),
      ),
    );
  }

  Widget _trailing(BuildContext context, ClipRecord r) {
    final p = context.palette;
    final l = context.l10n;
    if (_busy) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: ThemedSpinner(strokeWidth: 2),
      );
    }
    switch (r.status) {
      case ClipStatus.CLIP_STATUS_REMOTE_ONLY:
        // 超过自动同步阈值的大文件：只有元数据，需要时再拉。收藏它也会先下载
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _star(context, r),
            const SizedBox(width: Insets.xs),
            OutlinedButton(
              onPressed: () => _run(() => AppScope.read(context).fetch(r.id), l.fetchStarted),
              child: Text(l.fetch),
            ),
          ],
        );
      case ClipStatus.CLIP_STATUS_FETCHING:
        // 知道总量时显示真实进度，否则显示不确定进度
        return SizedBox(
          width: 72,
          child: ThemedProgressBar(
            minHeight: 3,
            value: AppScope.of(context).progressOf(r.id),
          ),
        );
      case ClipStatus.CLIP_STATUS_FAILED:
        return Tooltip(
          message: r.error.isEmpty ? l.transferFailed : r.error,
          child: OutlinedButton(
            onPressed: () => _run(() => AppScope.read(context).fetch(r.id), l.fetchStarted),
            child: Text(l.retry),
          ),
        );
      case ClipStatus.CLIP_STATUS_EXPIRED:
        return Text(l.expired, style: context.text.bodySmall?.copyWith(color: p.textFaint));
      default:
        // 选中行或悬停行显示「放入剪贴板」与删除，未选中行保持占位不挤动标题
        Widget hoverOnly(Widget child) => Visibility(
              visible: widget.selected ||
                  _hovered ||
                  r.error.isNotEmpty ||
                  (AppScope.of(context).clipboardResultOf(r.id)?.outcome != null &&
                      AppScope.of(context).clipboardResultOf(r.id)?.outcome != ClipboardWriteOutcome.CLIPBOARD_WRITE_OUTCOME_APPLIED),
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: child,
            );
        final compactSplit = !widget.enableHoverCard;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _star(context, r),
            if (compactSplit)
              hoverOnly(IconAction(
                icon: AppIcons.copy,
                tooltip: l.putOnClipboard,
                onTap: () =>
                    _run(() => AppScope.read(context).applyToClipboard(r.id), l.putOnClipboardDone),
              ))
            else
              hoverOnly(TextButton(
                onPressed: () =>
                    _run(() => AppScope.read(context).applyToClipboard(r.id), l.putOnClipboardDone),
                child: Text(l.putOnClipboard),
              )),
            hoverOnly(IconAction(
              icon: AppIcons.trash,
              tooltip: l.deleteRecord,
              onTap: () => _run(() => AppScope.read(context).deleteRecords(ids: [r.id]), l.deleted),
            )),
          ],
        );
    }
  }

  Future<void> _run(Future<void> Function() action, String success) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) showToast(context, success);
    } catch (e) {
      if (mounted) showToast(context, AppState.describeError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

