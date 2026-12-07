import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../gen/pasteferry/v1/daemon.pb.dart';
import '../i18n.dart';
import '../icons.dart';
import '../main.dart' show AppScope;
import '../records.dart';
import '../theme.dart';
import '../pixel_art.dart';
import '../widgets/common.dart';
import '../widgets/record_viewer/file_preview_body.dart';
import '../widgets/record_viewer/fullscreen_image_viewer.dart';
import '../widgets/record_viewer/record_preview_pane.dart';
import 'host.dart';
import 'record_actions.dart';
import 'records_tab.dart' show confirmDelete;
import 'ui.dart';

/// 打开 Android 独立记录详情页（替代旧的受限底部抽屉）。
Future<void> openRecordDetail(BuildContext context, ClipRecord r, {String? query}) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RecordDetailPage(id: r.id, initial: r, query: query),
      ),
    );

/// 打开 Android 隔空传送已完成文件查看页。
Future<void> openTransferDetail(BuildContext context, Transfer t) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TransferDetailPage(transfer: t),
      ),
    );

class RecordDetailPage extends StatelessWidget {
  const RecordDetailPage({
    super.key,
    required this.id,
    required this.initial,
    this.query,
  });

  final String id;
  final ClipRecord initial;
  final String? query;

  Future<void> _openFirstFile(BuildContext context, ClipRecord r) async {
    final l = context.l10n;
    final state = AppScope.read(context);
    try {
      if (r.status != ClipStatus.CLIP_STATUS_READY) {
        await runRecordAction(context, r, RecordAction.copy);
        return;
      }
      final paths = await state.localPaths(r.id);
      if (paths.isEmpty) {
        if (context.mounted) showToast(context, l.previewFileMoved, error: true);
        return;
      }
      await Host.openFile(paths.first);
    } on PlatformException catch (e) {
      if (!context.mounted) return;
      showToast(context, e.code == 'no_app' ? l.previewNoApp : (e.message ?? l.previewNoApp), error: true);
    } catch (e) {
      if (context.mounted) showToast(context, AppState.describeError(e), error: true);
    }
  }

  void _openFullScreen(BuildContext context, ClipRecord r, int index, int count) {
    final state = AppScope.read(context);
    final l = context.l10n;
    showFullScreenImage(
      context,
      clipId: r.id,
      details: state,
      initialIndex: index,
      totalCount: count,
      title: contentTitle(r),
      bottomActions: (ctx, currentPath) => [
        _FullScreenAction(
          icon: AppIcons.copy,
          label: l.mCopy,
          onTap: () => runRecordAction(ctx, r, RecordAction.copy),
        ),
        _FullScreenAction(
          icon: AppIcons.download,
          label: l.save,
          onTap: () async {
            if (currentPath != null && currentPath.isNotEmpty) {
              try {
                await Host.save([currentPath]);
                if (ctx.mounted) showToast(ctx, l.mSaved);
              } catch (_) {
                if (ctx.mounted) showToast(ctx, l.mSaveMediaFailed, error: true);
              }
            } else {
              await runRecordAction(ctx, r, RecordAction.save);
            }
          },
        ),
        _FullScreenAction(
          icon: AppIcons.share,
          label: l.mShare,
          onTap: () async {
            if (currentPath != null && currentPath.isNotEmpty) {
              try {
                await Host.share([currentPath]);
              } catch (_) {
                if (ctx.mounted) showToast(ctx, l.mShareMediaFailed, error: true);
              }
            } else {
              await runRecordAction(ctx, r, RecordAction.share);
            }
          },
        ),
        if (currentPath != null && currentPath.isNotEmpty)
          _FullScreenAction(
            icon: AppIcons.openExternal,
            label: l.previewOpenFile,
            onTap: () async {
              try {
                await Host.openFile(currentPath);
              } on PlatformException catch (e) {
                if (ctx.mounted) {
                  showToast(ctx, e.code == 'no_app' ? l.previewNoApp : (e.message ?? l.previewNoApp), error: true);
                }
              }
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final r = state.recordById(id) ?? initial;
    final l = context.l10n;
    final p = context.palette;
    final media = isMedia(r);
    final busy = r.status == ClipStatus.CLIP_STATUS_FETCHING;
    final expired = r.status == ClipStatus.CLIP_STATUS_EXPIRED;
    const buttonSize = Size(0, 44);

    final titleText = switch (r.kind) {
      _ when r.isLink => l.filterLink,
      ClipKind.CLIP_KIND_IMAGE => l.filterImage,
      ClipKind.CLIP_KIND_FILE => l.filterFile,
      _ => l.filterText,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: l.deleteRecord,
            icon: Icon(AppIcons.trash, color: p.danger),
            onPressed: () async {
              final nav = Navigator.of(context);
              await confirmDelete(context, r);
              if (state.recordById(id) == null && nav.mounted) nav.pop();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RecordPreviewPane(
              record: r,
              details: state,
              highlight: query,
              mobile: true,
              downloadProgress: state.progressOf(r.id),
              onOpenImageFullScreen: (idx, count) => _openFullScreen(context, r, idx, count),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.surface,
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: buttonSize),
                      onPressed: (busy || expired) ? null : () => runRecordAction(context, r, RecordAction.copy),
                      icon: Icon(AppIcons.copy, size: 20),
                      label: Text(l.mCopy),
                    ),
                    if (r.isLink && !expired) ...[
                      const SizedBox(height: Insets.sm),
                      FilledButton.icon(
                        style: secondaryButtonStyle(context).copyWith(minimumSize: const WidgetStatePropertyAll(buttonSize)),
                        onPressed: () async {
                          final d = await state.clipDetail(r.id);
                          final url = (d.text.isNotEmpty ? d.text : r.textPreview).trim();
                          if (url.isNotEmpty) await Host.openUrl(url);
                        },
                        icon: Icon(AppIcons.openExternal, size: 20),
                        label: Text(l.previewOpenInBrowser),
                      ),
                    ],
                    if (media && !expired) ...[
                      const SizedBox(height: Insets.sm),
                      Row(
                        children: [
                          if (r.status == ClipStatus.CLIP_STATUS_READY) ...[
                            Expanded(
                              child: FilledButton.icon(
                                style: secondaryButtonStyle(context).copyWith(minimumSize: const WidgetStatePropertyAll(buttonSize)),
                                onPressed: busy ? null : () => _openFirstFile(context, r),
                                icon: Icon(AppIcons.openExternal, size: 18),
                                label: Text(l.previewOpenFile),
                              ),
                            ),
                            const SizedBox(width: Insets.sm),
                          ],
                          Expanded(
                            child: FilledButton.icon(
                              style: secondaryButtonStyle(context).copyWith(minimumSize: const WidgetStatePropertyAll(buttonSize)),
                              onPressed: busy ? null : () => runRecordAction(context, r, RecordAction.save),
                              icon: Icon(AppIcons.download, size: 18),
                              label: Text(l.save),
                            ),
                          ),
                          const SizedBox(width: Insets.sm),
                          Expanded(
                            child: FilledButton.icon(
                              style: secondaryButtonStyle(context).copyWith(minimumSize: const WidgetStatePropertyAll(buttonSize)),
                              onPressed: busy ? null : () => runRecordAction(context, r, RecordAction.share),
                              icon: Icon(AppIcons.share, size: 18),
                              label: Text(l.mShare),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TransferDetailPage extends StatefulWidget {
  const TransferDetailPage({super.key, required this.transfer});

  final Transfer transfer;

  @override
  State<TransferDetailPage> createState() => _TransferDetailPageState();
}

class _TransferDetailPageState extends State<TransferDetailPage> {
  Future<PreviewFileResponse>? _top;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _top ??= AppScope.read(context).previewTransferFile(widget.transfer.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final l = context.l10n;
    final p = context.palette;
    final t = widget.transfer;
    final paths = t.paths.where((x) => x.isNotEmpty).toList();
    const buttonSize = Size(0, 44);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.items.isEmpty ? l.navSend : t.items.first.name),
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<PreviewFileResponse>(
              future: _top,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(Insets.xl),
                      child: Text(AppState.describeError(snap.error!), style: context.text.bodyMedium),
                    ),
                  );
                }
                if (!snap.hasData) return const Center(child: ThemedSpinner(strokeWidth: 2));
                final entries = snap.data!.hasDir() ? snap.data!.dir.entries : const <LocalFileEntry>[];
                return ListView(
                  padding: const EdgeInsets.all(Insets.lg),
                  children: [
                    Text(
                      '${t.deviceName} · ${humanBytes(t.totalBytes.toInt())}',
                      style: context.text.bodySmall?.copyWith(color: p.textDim),
                    ),
                    const SizedBox(height: Insets.md),
                    FilePreviewBody(
                      entries: entries,
                      loadPreview: ({String relativePath = '', int offset = 0, int limit = 65536}) =>
                          state.previewTransferFile(t.id, relativePath: relativePath, offset: offset, limit: limit),
                    ),
                  ],
                );
              },
            ),
          ),
          if (paths.isNotEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(top: BorderSide(color: p.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: secondaryButtonStyle(context).copyWith(minimumSize: const WidgetStatePropertyAll(buttonSize)),
                          onPressed: () async {
                            try {
                              await Host.save(paths);
                              if (context.mounted) showToast(context, l.mSaved);
                            } catch (_) {
                              if (context.mounted) showToast(context, l.mSaveMediaFailed, error: true);
                            }
                          },
                          icon: Icon(AppIcons.download, size: 18),
                          label: Text(l.save),
                        ),
                      ),
                      const SizedBox(width: Insets.md),
                      Expanded(
                        child: FilledButton.icon(
                          style: secondaryButtonStyle(context).copyWith(minimumSize: const WidgetStatePropertyAll(buttonSize)),
                          onPressed: () async {
                            try {
                              await Host.share(paths);
                            } catch (_) {
                              if (context.mounted) showToast(context, l.mShareMediaFailed, error: true);
                            }
                          },
                          icon: Icon(AppIcons.share, size: 18),
                          label: Text(l.mShare),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FullScreenAction extends StatelessWidget {
  const _FullScreenAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
