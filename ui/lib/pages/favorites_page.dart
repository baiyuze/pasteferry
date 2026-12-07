import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../gen/pasteferry/v1/daemon.pb.dart';
import '../i18n.dart';
import '../icons.dart';
import '../main.dart';
import '../records.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/favorite_actions.dart';
import '../widgets/record_hover.dart';
import '../widgets/record_viewer/checkerboard.dart';
import '../widgets/record_viewer/record_preview_pane.dart';
import '../pixel_theme.dart';
import '../pixel_art.dart';
import '../widgets/backdrop.dart';

/// 收藏：另存的一份，不会被自动清理。见 design/quick-paste-and-favorites.md 第 3 节。
///
/// 布局与复制记录页一样。每一行只有两个操作：放进剪贴板、取消收藏（放回复制记录，可以撤销）。
/// 没有删除：想删掉的先取消收藏，再到复制记录里删。
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  RecordFilter _filter = RecordFilter.all;
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  AppState? _state;
  String? _selectedId;
  bool _splitEnabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _state = AppScope.read(context);
  }

  @override
  void dispose() {
    // 离开这一页就不再搜索，回来看到的是完整的列表
    _state?.searchFavorites('', notify: false);
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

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
    setState(() => _selectedId = records[next].id);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final searching = state.searchingFavorites;
    final all = state.favorites;
    final records = (searching ? state.favoriteResults : all)?.where(_filter.matches).toList();
    final l = context.l10n;
    final highlight = searching ? state.favoriteQuery : null;

    final page = LayoutBuilder(
      builder: (context, constraints) {
        final canSplit = constraints.maxWidth >= 720;
        final showSplit = canSplit && _splitEnabled && records != null && records.isNotEmpty;
        final selected = showSplit ? _resolveSelected(records) : null;

        Widget buildList({required EdgeInsets padding}) => CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: padding,
                  sliver: DecoratedSliver(
                    decoration: BoxDecoration(
                      color: context.panel(context.palette.surface),
                      borderRadius: BorderRadius.circular(context.shape.md),
                      border: Border.all(color: context.palette.border),
                    ),
                    sliver: SliverPadding(
                      padding: const EdgeInsets.all(Insets.xs),
                      sliver: SliverList.separated(
                        itemCount: records!.length,
                        separatorBuilder: (_, _) => const ThemedDivider(indent: 52, endIndent: 8),
                        itemBuilder: (_, i) {
                          final r = records[i];
                          return _FavoriteRow(
                            key: ValueKey(r.id),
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
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageHeader(
              title: l.navFavorites,
              subtitle: searching && records != null
                  ? l.searchResultCount(records.length)
                  : all.isEmpty
                      ? null
                      : l.favoritesSubtitle(all.length, humanBytes(state.favoritesBytes)),
              actions: [
                if (canSplit && all.isNotEmpty)
                  IconAction(
                    icon: AppIcons.sidebarRight,
                    color: _splitEnabled ? context.palette.accent : null,
                    tooltip: l.previewTogglePane,
                    onTap: () => setState(() => _splitEnabled = !_splitEnabled),
                  ),
              ],
            ),
            if (all.isNotEmpty || searching)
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
                      hint: l.favoritesSearchHint,
                      clearTooltip: l.searchClear,
                      onChanged: state.searchFavorites,
                    ),
                    Segmented<RecordFilter>(
                      value: _filter,
                      segments: [for (final f in RecordFilter.values) (f, f.label(l))],
                      onChanged: (f) => setState(() => _filter = f),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: records == null
                  ? const SizedBox.shrink()
                  : records.isEmpty && searching
                      ? EmptyState(
                          icon: AppIcons.search,
                          title: l.searchEmptyTitle(state.favoriteQuery),
                          description: l.searchEmptyBody,
                        )
                      : records.isEmpty
                          ? EmptyState(
                              icon: all.isEmpty ? AppIcons.star : AppIcons.filter,
                              title: all.isEmpty ? l.favoritesEmptyTitle : l.historyEmptyFilteredTitle,
                              description: all.isEmpty ? l.favoritesEmptyBody : null,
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
}

class _FavoriteRow extends StatefulWidget {
  const _FavoriteRow({
    super.key,
    required this.record,
    this.highlight,
    this.selected = false,
    this.enableHoverCard = true,
    required this.onSelect,
  });

  final ClipRecord record;
  final String? highlight;
  final bool selected;
  final bool enableHoverCard;
  final VoidCallback onSelect;

  @override
  State<_FavoriteRow> createState() => _FavoriteRowState();
}

class _FavoriteRowState extends State<_FavoriteRow> {
  bool _hovered = false;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final child = _content(context);
    if (!widget.enableHoverCard) return child;
    return RecordHover(record: widget.record, details: AppScope.read(context), child: child);
  }

  Widget _content(BuildContext context) {
    final r = widget.record;
    final p = context.palette;
    final l = context.l10n;
    final state = AppScope.of(context);
    final detail = switch (r.status) {
      ClipStatus.CLIP_STATUS_FETCHING => l.favoriteSaving,
      ClipStatus.CLIP_STATUS_FAILED => r.error.isEmpty ? l.transferFailed : r.error,
      _ => null,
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
                    Text(recordMeta(r), style: context.text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (detail != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: r.status == ClipStatus.CLIP_STATUS_FAILED ? p.danger : p.textDim,
                        ),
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

  Widget _trailing(BuildContext context, ClipRecord r) {
    final l = context.l10n;
    if (_busy) {
      return const SizedBox(width: 16, height: 16, child: ThemedSpinner(strokeWidth: 2));
    }
    final unfavorite = IconAction(
      icon: AppIcons.starFill,
      color: context.palette.accent,
      tooltip: l.unfavoriteAction,
      onTap: () => toggleFavorite(context, AppScope.read(context), r),
    );
    // 重命名：悬停时才显示，和「放进剪贴板」一样不占眼
    final rename = Visibility(
      visible: _hovered,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: IconAction(
        icon: AppIcons.pencil,
        tooltip: l.renameAction,
        onTap: () => renameFavorite(context, AppScope.read(context), r),
      ),
    );
    switch (r.status) {
      case ClipStatus.CLIP_STATUS_FETCHING:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 72, child: ThemedProgressBar(minHeight: 3)),
            const SizedBox(width: Insets.sm),
            rename,
            unfavorite,
          ],
        );
      case ClipStatus.CLIP_STATUS_FAILED:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton(
              // 再收藏一次就是重新另存：下载失败的重新下载，复制失败的重新复制
              onPressed: () => _run(() => AppScope.read(context).setFavorite(r.id, true), null),
              child: Text(l.retry),
            ),
            const SizedBox(width: Insets.xs),
            rename,
            unfavorite,
          ],
        );
      default:
        final compactSplit = !widget.enableHoverCard;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Visibility(
              visible: _hovered,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: compactSplit
                  ? IconAction(
                      icon: AppIcons.copy,
                      tooltip: l.putOnClipboard,
                      onTap: () => _run(() => AppScope.read(context).applyToClipboard(r.id), l.putOnClipboardDone),
                    )
                  : TextButton(
                      onPressed: () => _run(() => AppScope.read(context).applyToClipboard(r.id), l.putOnClipboardDone),
                      child: Text(l.putOnClipboard),
                    ),
            ),
            rename,
            unfavorite,
          ],
        );
    }
  }

  Future<void> _run(Future<void> Function() action, String? success) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted && success != null) showToast(context, success);
    } catch (e) {
      if (mounted) showToast(context, AppState.describeError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
