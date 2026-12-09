import 'dart:async';
import 'dart:io' show exit;

import 'package:flutter/material.dart';
import 'package:grpc/grpc.dart' show GrpcError, StatusCode;

import '../gen/pasteferry/v1/daemon.pb.dart';
import '../i18n.dart';
import '../icons.dart';
import '../main.dart';
import '../platform.dart';
import '../star_prompt.dart';
import '../theme.dart';
import '../pixel_theme.dart';
import 'common.dart';
import '../pixel_art.dart';

/// 打开更新窗口：先检查，有新版本时列出各版的更新日志，用户确认后下载、校验、安装并自动重新打开。
/// [initialChannel] 可指定先打开 'stable' 或 'beta' 通道（空字符串则按当前配置）。
Future<void> showUpdateDialog(
  BuildContext context, {
  String initialChannel = '',
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => UpdateDialog(initialChannel: initialChannel),
);

/// 安装开始后界面要退出，让更新助手替换文件。测试里换成不退出的实现。
@visibleForTesting
void Function() quitForUpdate = () => exit(0);

enum _Phase { checking, failed, upToDate, available, downloading, verifying, installing, downloadFailed }

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({super.key, this.initialChannel = ''});

  final String initialChannel;

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  _Phase _phase = _Phase.checking;
  UpdateInfo? _info;
  String? _error;
  late String _channel = widget.initialChannel;
  String _knownBetaVersion = '';
  String _knownStableVersion = '';
  int _done = 0, _total = 0;
  StreamSubscription<UpdateProgress>? _download;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _download?.cancel();
    super.dispose();
  }

  bool get _isBetaTarget => (_info?.latestVersion ?? '').contains('-');
  bool get _isDowngrade => _info?.isDowngrade ?? false;
  bool get _showChannelSwitcher {
    if (_phase != _Phase.available && _phase != _Phase.upToDate) return false;
    final state = AppScope.read(context);
    return _knownBetaVersion.isNotEmpty || _channel == 'beta' || state.runningBeta;
  }

  Future<void> _check({String? channel}) async {
    final targetChannel = channel ?? _channel;
    setState(() {
      _channel = targetChannel;
      _phase = _Phase.checking;
      _error = null;
    });
    final state = AppScope.read(context);
    final language = settingFromLocale(Localizations.localeOf(context));
    try {
      final info = await state.checkForUpdate(language, channel: targetChannel);
      if (!mounted) return;
      final resolvedChannel = info.channel.isNotEmpty ? info.channel : (targetChannel.isNotEmpty ? targetChannel : 'stable');
      setState(() {
        _info = info;
        _channel = resolvedChannel;
        if (resolvedChannel == 'beta') {
          if (info.latestVersion.contains('-')) {
            _knownBetaVersion = info.latestVersion;
          }
          if (info.alternateVersion.isNotEmpty) {
            _knownStableVersion = info.alternateVersion;
          }
        } else {
          if (info.latestVersion.isNotEmpty) {
            _knownStableVersion = info.latestVersion;
          }
          if (info.alternateVersion.isNotEmpty) {
            _knownBetaVersion = info.alternateVersion;
          }
        }
        _phase = (info.available || info.isDowngrade) ? _Phase.available : _Phase.upToDate;
      });
    } catch (e) {
      if (!mounted) return;
      final unsupported = e is GrpcError && e.code == StatusCode.unimplemented;
      setState(() {
        _phase = _Phase.failed;
        _error = unsupported ? context.l10n.updateUnsupportedBuild : context.l10n.updateCheckFailed;
      });
    }
  }

  void _startDownload() {
    final info = _info!;
    final state = AppScope.read(context);
    // 选了测试版安装时顺手打开测试版通道，选了退回正式版时切回正式版通道
    if (info.latestVersion.contains('-')) {
      unawaited(state.setUpdateChannel('beta').catchError((_) {}));
    } else if (info.isDowngrade) {
      unawaited(state.setUpdateChannel('stable').catchError((_) {}));
    }
    setState(() {
      _phase = _Phase.downloading;
      _done = 0;
      _total = info.downloadBytes.toInt();
    });
    _download = state.downloadUpdate(info.latestVersion).listen(
      (p) {
        if (!mounted) return;
        setState(() {
          if (p.done) {
            _phase = _Phase.verifying;
          } else {
            _done = p.downloaded.toInt();
            _total = p.total.toInt();
          }
        });
      },
      onError: (Object e) {
        if (mounted) setState(() => _phase = _Phase.downloadFailed);
      },
      onDone: () {
        if (!mounted) return;
        if (_phase == _Phase.verifying) {
          _install();
        } else if (_phase == _Phase.downloading) {
          setState(() => _phase = _Phase.downloadFailed);
        }
      },
      cancelOnError: true,
    );
  }

  Future<void> _cancelDownload() async {
    await _download?.cancel();
    _download = null;
    if (mounted) setState(() => _phase = _Phase.available);
  }

  Future<void> _install() async {
    setState(() => _phase = _Phase.installing);
    try {
      await AppScope.read(context).installUpdate(_info!.latestVersion);
      // 给用户一点时间看到「正在安装」，再退出让更新助手接手
      await Future<void>.delayed(const Duration(milliseconds: 600));
      quitForUpdate();
    } catch (e) {
      if (!mounted) return;
      final message = e is GrpcError ? (e.message ?? '') : e.toString();
      setState(() {
        _phase = _Phase.failed;
        _error = context.l10n.updateInstallFailed(message);
      });
    }
  }

  Future<void> _skip() async {
    final version = _info!.latestVersion;
    final state = AppScope.read(context);
    Navigator.pop(context);
    try {
      await state.skipUpdate(version);
    } catch (_) {
      // 跳过只是不再提示，记不住也不影响使用
    }
  }

  void _openDownloadPage() => openUrl(downloadPageUrl(Localizations.localeOf(context)));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final info = _info;
    final titleText = switch (_phase) {
      _Phase.upToDate || _Phase.checking || _Phase.failed => l.updateCheck,
      _ when _isDowngrade => l.updateDowngradeTitle(info!.latestVersion),
      _ => l.updateAvailableTitle(info!.latestVersion),
    };
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(titleText)),
          if (_isBetaTarget && _phase != _Phase.checking && _phase != _Phase.failed && _phase != _Phase.upToDate)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: p.warning.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(context.shape.scaled(99)),
                border: Border.all(color: p.warning.withValues(alpha: 0.45)),
              ),
              child: Text(
                'BETA',
                style: context.text.labelSmall?.copyWith(color: p.warning, fontWeight: FontWeight.w700, letterSpacing: 0.5),
              ),
            ),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_showChannelSwitcher) ...[
              _channelSwitcher(context),
              const SizedBox(height: Insets.md),
            ],
            _body(context),
          ],
        ),
      ),
      actions: _actions(context),
    );
  }

  Widget _channelSwitcher(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final selected = _channel == 'beta' ? 'beta' : 'stable';
    Widget tab(String key, String label, {String? badge}) {
      final active = selected == key;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(context.shape.sm),
          onTap: active ? null : () => _check(channel: key),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 6),
            decoration: BoxDecoration(
              color: active ? p.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(context.shape.sm),
              border: active ? Border.all(color: p.border) : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium?.copyWith(
                      color: active ? p.text : p.textDim,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (badge != null && badge.isNotEmpty) ...[
                  const SizedBox(width: 5),
                  Text(
                    badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: key == 'beta' ? p.warning : p.textFaint,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(context.shape.md),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          tab('stable', l.updateChannelStable, badge: _knownStableVersion.isNotEmpty ? _knownStableVersion : null),
          const SizedBox(width: 3),
          tab('beta', l.updateChannelBeta, badge: _knownBetaVersion.isNotEmpty ? _knownBetaVersion : null),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final info = _info;
    switch (_phase) {
      case _Phase.checking:
        return _busy(context, l.updateChecking);
      case _Phase.failed:
        return Text(_error ?? '', style: context.text.bodyMedium?.copyWith(color: p.danger));
      case _Phase.upToDate:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.updateUpToDate(info!.currentVersion), style: context.text.bodyMedium),
            _starFooter(context),
          ],
        );
      case _Phase.downloading:
        final fraction = _total > 0 ? (_done / _total).clamp(0.0, 1.0) : null;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.updateDownloading(humanBytes(_done), humanBytes(_total)), style: context.text.bodyMedium),
            const SizedBox(height: Insets.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(context.shape.scaled(3)),
              child: ThemedProgressBar(value: fraction, minHeight: 6, color: p.accent, backgroundColor: p.fill),
            ),
          ],
        );
      case _Phase.verifying:
        return _busy(context, l.updateVerifying);
      case _Phase.installing:
        return _busy(context, info!.installKind == 'linux-deb' ? l.updateInstallingPassword : l.updateInstalling);
      case _Phase.downloadFailed:
        return Text(l.updateDownloadFailed, style: context.text.bodyMedium?.copyWith(color: p.danger));
      case _Phase.available:
        return _notes(context, info!);
    }
  }

  Widget _busy(BuildContext context, String text) => Row(
        children: [
          const SizedBox(width: 18, height: 18, child: ThemedSpinner(strokeWidth: 2)),
          const SizedBox(width: Insets.md),
          Expanded(child: Text(text, style: context.text.bodyMedium)),
        ],
      );

  /// 比当前新的各版更新日志：落后不止一版时逐版列出，每版分「新增」与「修复」。
  Widget _notes(BuildContext context, UpdateInfo info) {
    final l = context.l10n;
    final p = context.palette;
    final blocker = switch (info.installBlocker) {
      '' => null,
      'dev' => l.updateBlockedDev,
      'must_move' => l.updateBlockedMustMove,
      'read_only' => l.updateBlockedReadOnly,
      _ => l.updateBlockedUnsupported,
    };
    final several = info.releases.length > 1;
    Widget list(String title, List<String> items) => Padding(
          padding: const EdgeInsets.only(top: Insets.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.labelMedium),
              const SizedBox(height: 4),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('·  ', style: context.text.bodyMedium?.copyWith(color: p.textDim)),
                      Expanded(child: Text(item, style: context.text.bodyMedium)),
                    ],
                  ),
                ),
            ],
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.updateCurrentSize(info.currentVersion, humanBytes(info.downloadBytes.toInt())),
          style: context.text.bodySmall,
        ),
        if (_isBetaTarget) ...[
          const SizedBox(height: Insets.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
            decoration: BoxDecoration(
              color: p.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(context.shape.sm),
              border: Border.all(color: p.warning.withValues(alpha: 0.35)),
            ),
            child: Text(l.updateBetaNotice, style: context.text.bodySmall?.copyWith(color: p.text)),
          ),
        ] else if (_isDowngrade) ...[
          const SizedBox(height: Insets.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
            decoration: BoxDecoration(
              color: p.fill,
              borderRadius: BorderRadius.circular(context.shape.sm),
              border: Border.all(color: p.border),
            ),
            child: Text(l.updateDowngradeNotice(info.latestVersion), style: context.text.bodySmall?.copyWith(color: p.text)),
          ),
        ],
        const SizedBox(height: Insets.md),
        ConstrainedBox(
          // 最小窗口只有 560 高：日志区让出标题、说明与按钮的位置，其余滚动
          constraints: BoxConstraints(maxHeight: (MediaQuery.sizeOf(context).height - 340).clamp(96.0, 320.0)),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final r in info.releases) ...[
                  if (several)
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.sm),
                      child: Text(r.date.isEmpty ? r.version : '${r.version}  ·  ${r.date}', style: context.text.titleSmall),
                    ),
                  if (r.changes.isNotEmpty) list(l.updateNew, r.changes),
                  if (r.fixes.isNotEmpty) list(l.updateFixed, r.fixes),
                ],
                _starFooter(context),
              ],
            ),
          ),
        ),
        if (blocker != null) ...[
          const SizedBox(height: Insets.md),
          Text(blocker, style: context.text.bodySmall?.copyWith(color: p.warning)),
        ],
      ],
    );
  }

  /// 更新窗口底部的顺手 Star 提示：尚未点过 Star 或关闭时展示，点完立即收起。
  Widget _starFooter(BuildContext context) {
    final state = AppScope.of(context);
    if (state.starPrompt.done) return const SizedBox.shrink();
    final l = context.l10n;
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: Insets.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.shape.sm),
        onTap: () {
          state.starPrompt.starred();
          openUrl(StarPrompt.url);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
          decoration: BoxDecoration(
            color: p.fill,
            borderRadius: BorderRadius.circular(context.shape.sm),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              Icon(AppIcons.star, size: 15, color: p.accent),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  l.starUpdateHint,
                  style: context.text.bodySmall?.copyWith(color: p.textDim),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final l = context.l10n;
    final info = _info;
    void close() => Navigator.pop(context);
    switch (_phase) {
      case _Phase.checking:
        return [TextButton(onPressed: close, child: Text(l.cancel))];
      case _Phase.failed:
        return [
          if (info != null && info.available) TextButton(onPressed: _openDownloadPage, child: Text(l.updateOpenDownload)),
          TextButton(onPressed: close, child: Text(l.close)),
          FilledButton(onPressed: _check, child: Text(l.retry)),
        ];
      case _Phase.upToDate:
        return [FilledButton(onPressed: close, child: Text(l.close))];
      case _Phase.available:
        if (info!.installBlocker.isNotEmpty) {
          return [
            TextButton(onPressed: close, child: Text(l.updateLater)),
            FilledButton(onPressed: _openDownloadPage, child: Text(l.updateOpenDownload)),
          ];
        }
        final installLabel = _isDowngrade
            ? l.updateDowngradeAction
            : _isBetaTarget
                ? l.updateBetaInstall
                : l.updateInstall;
        return [
          if (!_isDowngrade) TextButton(onPressed: _skip, child: Text(l.updateSkip)),
          TextButton(onPressed: close, child: Text(l.updateLater)),
          FilledButton(onPressed: _startDownload, child: Text(installLabel)),
        ];
      case _Phase.downloading:
        return [TextButton(onPressed: _cancelDownload, child: Text(l.cancel))];
      case _Phase.verifying:
      case _Phase.installing:
        return const [];
      case _Phase.downloadFailed:
        return [
          TextButton(onPressed: _openDownloadPage, child: Text(l.updateOpenDownload)),
          TextButton(onPressed: close, child: Text(l.close)),
          FilledButton(onPressed: _startDownload, child: Text(l.retry)),
        ];
    }
  }
}
