import 'dart:async';
import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart'
    show getDirectoryPath, openFiles;
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../gen/pasteferry/v1/daemon.pb.dart';
import '../i18n.dart';
import '../icons.dart';
import '../main.dart';
import '../pixel_art.dart';
import '../pixel_theme.dart';
import '../platform.dart';
import '../theme.dart';
import '../widgets/backdrop.dart';
import '../widgets/common.dart';
import '../widgets/record_viewer/file_preview_pane.dart';
import '../widgets/send_dialog.dart' show revealLabel;

/// 共享空间页面：完全复用隔空贴统一的 PageHeader / GroupBox / SettingRow /
/// SmallSwitch / Segmented / SearchField / Notice / StatusDot / IconAction 视觉体系。
/// 见 design/shared-space.md。
class SharedSpacePage extends StatefulWidget {
  const SharedSpacePage({super.key});

  @override
  State<SharedSpacePage> createState() => _SharedSpacePageState();
}

class _SharedSpacePageState extends State<SharedSpacePage> {
  String _currentDir = '';
  String _query = '';
  final _searchCtrl = TextEditingController();
  Timer? _searchDebounce;

  List<SharedSpaceEntryItem> _entries = const [];
  bool _loadingEntries = false;
  int _lastLoadedRevision = -1;
  bool _dragging = false;
  bool _busy = false;
  String? _draftDir;
  SharedSpaceEntryItem? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshAll();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshAll() async {
    final state = AppScope.read(context);
    try {
      await state.refreshSharedSpaceStatus();
    } catch (_) {
      // 状态加载失败由页面提示
    }
    if (mounted) {
      await _loadEntries();
    }
  }

  Future<void> _loadEntries() async {
    final state = AppScope.read(context);
    final st = state.sharedSpace;
    if (st == null || !st.enabled) {
      if (mounted) {
        setState(() {
          _entries = const [];
          _selected = null;
          _loadingEntries = false;
        });
      }
      return;
    }
    setState(() => _loadingEntries = true);
    try {
      final resp = await state.listSharedSpaceEntries(
        parentDir: _currentDir,
        query: _query,
      );
      if (!mounted) return;
      SharedSpaceEntryItem? nextSelected;
      if (_selected != null) {
        for (final it in resp.entries) {
          if (it.relPath == _selected!.relPath && !it.isDir && it.localExists) {
            nextSelected = it;
            break;
          }
        }
      }
      setState(() {
        _entries = resp.entries;
        _selected = nextSelected;
        _loadingEntries = false;
        _lastLoadedRevision = st.revision.toInt();
      });
    } catch (_) {
      if (mounted) setState(() => _loadingEntries = false);
    }
  }

  String _shortPath(String path) {
    final home =
        Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
    if (home != null && home.isNotEmpty && path.startsWith(home)) {
      return '~${path.substring(home.length)}';
    }
    return path;
  }

  String _timeText(int unixSec) {
    if (unixSec <= 0) return '';
    return relativeTime(DateTime.fromMillisecondsSinceEpoch(unixSec * 1000));
  }

  Future<String?> _pickAndValidateDir(String? initialDir) async {
    final dir = await getDirectoryPath(initialDirectory: initialDir);
    if (dir == null || !mounted) return null;
    final state = AppScope.read(context);
    try {
      final v = await state.validateSharedSpaceDir(dir);
      if (!mounted) return null;
      if (!v.ok) {
        showToast(
          context,
          v.errorMessage.isNotEmpty ? v.errorMessage : '无法使用此目录',
          error: true,
        );
        return null;
      }
      final warnings = <String>[];
      if (v.cloudDriveWarning) {
        warnings.add(
          '检测到该目录位于 ${v.cloudDriveName} 同步目录内，两套同步引擎同时运行可能导致冲突或重复上传，建议改用独立目录。',
        );
      }
      if (v.standardFolderWarning) {
        warnings.add('你选择的是系统标准目录根路径，建议在其下新建一个子文件夹作为共享空间。');
      }
      if (v.removableWarning) {
        warnings.add('检测到这是外置硬盘或网络卷，拔出或断连时同步会自动暂停，建议使用本机内置硬盘。');
      }
      if (v.nonEmpty) {
        warnings.add(
          '该文件夹已有 ${v.existingFiles} 个文件（共 ${humanBytes(v.existingBytes.toInt())}）。开启后将与对方共享空间双向合并，不会删除现有文件。',
        );
      }
      if (warnings.isNotEmpty) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => _StyledDialog(
            title: '确认使用该文件夹',
            width: 440,
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _shortPath(v.resolvedPath),
                  style: ctx.text.bodySmall?.copyWith(fontFamily: 'monospace'),
                ),
                const SizedBox(height: Insets.md),
                GroupBox(
                  children: [
                    for (final w in warnings)
                      Padding(
                        padding: const EdgeInsets.all(Insets.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              AppIcons.exclamationmarkCircle,
                              size: 16,
                              color: ctx.palette.warning,
                            ),
                            const SizedBox(width: Insets.sm),
                            Expanded(
                              child: Text(w, style: ctx.text.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('重新选择'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('确认使用'),
              ),
            ],
          ),
        );
        if (confirmed != true) return null;
      }
      return v.resolvedPath;
    } catch (e) {
      if (mounted) showToast(context, AppState.describeError(e), error: true);
      return null;
    }
  }

  Future<void> _setEnabled(bool enabled, {String? dir}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final req = UpdateSharedSpaceConfigRequest(enabled: enabled);
      if (dir != null && dir.isNotEmpty) {
        req.dir = dir;
      }
      await AppScope.read(context).updateSharedSpaceConfig(req);
      if (mounted) {
        _currentDir = '';
        await _loadEntries();
      }
    } catch (e) {
      if (mounted) showToast(context, AppState.describeError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importPaths(List<String> paths) async {
    if (paths.isEmpty) return;
    final state = AppScope.read(context);
    try {
      final resp = await state.importToSharedSpace(
        paths,
        targetDir: _currentDir,
        conflictPolicy: 'ask',
      );
      if (!mounted) return;
      if (resp.conflictNames.isNotEmpty) {
        final policy = await showDialog<String>(
          context: context,
          builder: (ctx) => _StyledDialog(
            title: '存在同名文件',
            width: 400,
            body: Text(
              '目标目录中已存在 ${resp.conflictNames.take(3).join("、")}'
              '${resp.conflictNames.length > 3 ? " 等 ${resp.conflictNames.length} 项" : ""}，要如何处理？',
              style: ctx.text.bodyMedium,
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx, null),
                child: const Text('取消'),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx, 'keep_both'),
                child: const Text('保留两者'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'overwrite'),
                child: const Text('覆盖'),
              ),
            ],
          ),
        );
        if (policy == null || !mounted) return;
        final resp2 = await state.importToSharedSpace(
          paths,
          targetDir: _currentDir,
          conflictPolicy: policy,
        );
        if (mounted && resp2.importedCount > 0) {
          showToast(context, '已复制 ${resp2.importedCount} 项到共享空间');
          await _loadEntries();
        }
        return;
      }
      if (resp.importedCount > 0) {
        showToast(context, '已复制 ${resp.importedCount} 项到共享空间');
        await _loadEntries();
      } else if (resp.skippedNames.isNotEmpty) {
        showToast(context, '该文件已在共享空间中');
      }
    } catch (e) {
      if (mounted) showToast(context, AppState.describeError(e), error: true);
    }
  }

  Future<void> _pickFilesToImport() async {
    final files = await openFiles();
    if (files.isEmpty || !mounted) return;
    await _importPaths(files.map((f) => f.path).toList());
  }

  Future<void> _createFolder() async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => _StyledDialog(
        title: '新建文件夹',
        width: 360,
        body: TextField(
          contextMenuBuilder: textContextMenu,
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入文件夹名称'),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('创建'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name == null || name.isEmpty || !mounted) return;
    try {
      await AppScope.read(context).createSharedSpaceFolder(_currentDir, name);
      if (mounted) await _loadEntries();
    } catch (e) {
      if (mounted) showToast(context, AppState.describeError(e), error: true);
    }
  }

  Future<void> _deleteEntry(SharedSpaceEntryItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => _StyledDialog(
        title: '删除并同步到其他设备',
        width: 400,
        body: Text(
          '确定要删除「${item.name}」吗？\n该项会移入内置回收站保留，其他已配对电脑也会同步移除到各自的回收站。',
          style: ctx.text.bodyMedium,
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('移入回收站'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await AppScope.read(context).deleteSharedSpaceEntry(item.relPath);
      if (mounted) {
        if (_selected?.relPath == item.relPath) _selected = null;
        showToast(context, '已移入回收站');
        await _loadEntries();
      }
    } catch (e) {
      if (mounted) showToast(context, AppState.describeError(e), error: true);
    }
  }

  Future<void> _openSettingsDialog(SharedSpaceStatus st) async {
    var syncMode = st.syncMode.isEmpty ? 'realtime' : st.syncMode;
    var interval = [5, 15, 30, 60].contains(st.syncIntervalMinutes)
        ? st.syncIntervalMinutes
        : 15;
    var retention = [3, 7, 30].contains(st.trashRetentionDays)
        ? st.trashRetentionDays
        : 7;
    var currentDir = st.dir;
    final excluded = st.excludedPeers.toSet();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => _StyledDialog(
          title: '共享空间设置',
          width: 520,
          body: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 520),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GroupSection(
                    title: '文件夹与同步',
                    child: GroupBox(
                      children: [
                        SettingRow(
                          title: '本地共享文件夹',
                          description: _shortPath(currentDir),
                          child: OutlinedButton(
                            onPressed: () async {
                              final picked = await _pickAndValidateDir(
                                currentDir,
                              );
                              if (picked != null) {
                                setDlg(() => currentDir = picked);
                              }
                            },
                            child: const Text('更改…'),
                          ),
                        ),
                        SettingRow(
                          title: '同步模式',
                          description: switch (syncMode) {
                            'interval' => '关闭实时监听，按固定周期自动对账',
                            'manual' => '关闭实时监听，仅点击「立即同步」时对账',
                            _ => '监测本地文件夹变动，自动实时双向同步',
                          },
                          child: Segmented<String>(
                            value: syncMode,
                            segments: const [
                              ('realtime', '实时'),
                              ('interval', '定时周期'),
                              ('manual', '手动'),
                            ],
                            onChanged: (v) => setDlg(() => syncMode = v),
                          ),
                        ),
                        if (syncMode == 'interval')
                          SettingRow(
                            title: '同步周期',
                            child: Segmented<int>(
                              value: interval,
                              segments: const [
                                (5, '5 分'),
                                (15, '15 分'),
                                (30, '30 分'),
                                (60, '60 分'),
                              ],
                              onChanged: (v) => setDlg(() => interval = v),
                            ),
                          ),
                        SettingRow(
                          title: '回收站保留时间',
                          description: '同步删除的文件在此期限内可一键还原',
                          child: Segmented<int>(
                            value: retention,
                            segments: const [
                              (3, '3 天'),
                              (7, '7 天'),
                              (30, '30 天'),
                            ],
                            onChanged: (v) => setDlg(() => retention = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (st.peers.isNotEmpty)
                    GroupSection(
                      title: '参与共享的已配对设备',
                      footnote: '关闭某台设备后，只影响共享空间，不影响剪贴板同步和隔空传送。',
                      child: GroupBox(
                        children: [
                          for (final peer in st.peers)
                            SettingRow(
                              title: peer.deviceName,
                              description: peer.peerEnabled
                                  ? '对方已开启共享空间'
                                  : (peer.supported ? '对方未开启' : '需要更新版本'),
                              child: SmallSwitch(
                                value: !excluded.contains(peer.deviceId),
                                onChanged: (checked) {
                                  setDlg(() {
                                    if (checked) {
                                      excluded.remove(peer.deviceId);
                                    } else {
                                      excluded.add(peer.deviceId);
                                    }
                                  });
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  final req = UpdateSharedSpaceConfigRequest(
                    dir: currentDir,
                    syncMode: syncMode,
                    syncIntervalMinutes: interval,
                    trashRetentionDays: retention,
                    setExcludedPeers: true,
                    excludedPeers: excluded.toList(),
                  );
                  await AppScope.read(context).updateSharedSpaceConfig(req);
                  if (mounted) {
                    showToast(context, '设置已保存');
                    await _loadEntries();
                  }
                } catch (e) {
                  if (mounted) {
                    showToast(context, AppState.describeError(e), error: true);
                  }
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTrashDialog() async {
    final state = AppScope.read(context);
    var resp = await state.listSharedSpaceTrash();
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => _StyledDialog(
          title: '共享空间回收站',
          width: 540,
          headerExtra: resp.items.isNotEmpty
              ? OutlinedButton(
                  onPressed: () async {
                    await state.emptySharedSpaceTrash();
                    resp = await state.listSharedSpaceTrash();
                    setDlg(() {});
                  },
                  child: const Text('清空'),
                )
              : null,
          body: SizedBox(
            height: 360,
            child: resp.items.isEmpty
                ? EmptyState(
                    icon: AppIcons.trash,
                    title: '回收站是空的',
                    description: '同步删除的文件会在这里安全保留，可随时一键还原。',
                  )
                : GroupBox(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          itemCount: resp.items.length,
                          separatorBuilder: (_, _) =>
                              const ThemedDivider(indent: Insets.lg),
                          itemBuilder: (_, i) {
                            final it = resp.items[i];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Insets.lg,
                                vertical: Insets.sm + 2,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    it.isDir ? AppIcons.folder : AppIcons.doc,
                                    size: 16,
                                    color: ctx.palette.textDim,
                                  ),
                                  const SizedBox(width: Insets.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          it.relPath,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: ctx.text.labelLarge,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${humanBytes(it.size.toInt())} · '
                                          '由 ${it.deletedByName.isNotEmpty ? it.deletedByName : "本机"} 删除 · '
                                          '${_timeText(it.deletedAtUnix.toInt())}',
                                          style: ctx.text.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: Insets.sm),
                                  OutlinedButton(
                                    onPressed: () async {
                                      await state.restoreSharedSpaceTrash(
                                        it.id,
                                      );
                                      resp = await state.listSharedSpaceTrash();
                                      setDlg(() {});
                                      if (mounted) {
                                        showToast(context, '已还原「${it.name}」');
                                        await _loadEntries();
                                      }
                                    },
                                    child: const Text('还原'),
                                  ),
                                  const SizedBox(width: Insets.xs),
                                  IconAction(
                                    tooltip: '彻底删除',
                                    icon: AppIcons.trash,
                                    onTap: () async {
                                      await state.deleteSharedSpaceTrash(it.id);
                                      resp = await state.listSharedSpaceTrash();
                                      setDlg(() {});
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('关闭'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openActivityDialog() async {
    final state = AppScope.read(context);
    final resp = await state.listSharedSpaceEvents(limit: 120);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => _StyledDialog(
        title: '同步动态',
        width: 520,
        body: SizedBox(
          height: 360,
          child: resp.events.isEmpty
              ? EmptyState(icon: AppIcons.clock, title: '暂无同步动态')
              : GroupBox(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: resp.events.length,
                        separatorBuilder: (_, _) =>
                            const ThemedDivider(indent: Insets.lg),
                        itemBuilder: (_, i) {
                          final ev = resp.events[i];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Insets.lg,
                              vertical: Insets.sm + 2,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ev.relPath.isNotEmpty
                                      ? '${ev.relPath} · ${ev.message}'
                                      : ev.message,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: ctx.text.bodyMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _timeText(ev.atUnix.toInt()),
                                  style: ctx.text.bodySmall,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final st = state.sharedSpace;

    if (st != null &&
        st.enabled &&
        st.revision.toInt() != _lastLoadedRevision &&
        !_loadingEntries) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadEntries();
      });
    }

    if (st == null) {
      return const Center(child: ThemedSpinner(strokeWidth: 2.5));
    }

    if (!st.enabled) {
      return _buildOnboarding(context, st);
    }

    return _buildWorkspace(context, state, st);
  }

  Widget _buildOnboarding(BuildContext context, SharedSpaceStatus st) {
    final targetDir = _draftDir ?? (st.dir.isNotEmpty ? st.dir : st.defaultDir);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: '共享空间',
          subtitle: '已配对电脑之间的实时共享文件夹',
          actions: [
            SmallSwitch(
              value: false,
              onChanged: _busy ? null : (v) => _setEnabled(v, dir: targetDir),
            ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Insets.xl,
              Insets.sm,
              Insets.xl,
              Insets.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GroupSection(
                    title: '开始使用',
                    footnote: '同步删除的文件会自动移入内置回收站保留 7 天，不会永久丢失；仅限自己的已配对电脑互通。',
                    child: GroupBox(
                      children: [
                        SettingRow(
                          title: '共享文件夹位置',
                          description: _shortPath(targetDir),
                          child: OutlinedButton(
                            onPressed: () async {
                              final picked = await _pickAndValidateDir(
                                targetDir,
                              );
                              if (picked != null && mounted) {
                                setState(() => _draftDir = picked);
                              }
                            },
                            child: const Text('更改…'),
                          ),
                        ),
                        SettingRow(
                          title: '开启共享空间',
                          description:
                              '其他已配对电脑也打开开关后，拖入窗口或在访达里保存、修改和删除文件都会自动同步。',
                          child: FilledButton(
                            onPressed: _busy
                                ? null
                                : () => _setEnabled(true, dir: targetDir),
                            child: Text(_busy ? '正在启用…' : '开启并创建文件夹'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkspace(
    BuildContext context,
    AppState state,
    SharedSpaceStatus st,
  ) {
    final p = context.palette;
    final syncMode = st.syncMode.isEmpty ? 'realtime' : st.syncMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: '共享空间',
          subtitle: _shortPath(st.dir),
          actions: [
            OutlinedButton(
              onPressed: () => openFile(st.dir),
              child: const Text('打开文件夹'),
            ),
            IconAction(
              tooltip: '共享空间设置',
              icon: AppIcons.gear,
              onTap: () => _openSettingsDialog(st),
            ),
            SmallSwitch(
              value: true,
              onChanged: _busy ? null : (v) => _setEnabled(v),
            ),
          ],
        ),

        // 参与设备状态行（沿用 StatusDot，紧凑轻量）
        if (st.peers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.xl,
              0,
              Insets.xl,
              Insets.md,
            ),
            child: Wrap(
              spacing: Insets.md,
              runSpacing: Insets.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final peer in st.peers) _peerStatusDot(context, peer),
              ],
            ),
          ),

        // 熔断 / 目录异常 / 冲突提示条（复用 Notice 组件）
        if (st.circuitBreaker.triggered)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.xl,
              0,
              Insets.xl,
              Insets.md,
            ),
            child: Notice(
              title: '批量删除保护已触发',
              message:
                  '检测到移除了 ${st.circuitBreaker.deletedCount} 个文件（共 ${humanBytes(st.circuitBreaker.deletedBytes.toInt())}），已暂停对外同步删除。',
              iconColor: p.danger,
              action: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: () => openFile(st.dir),
                    child: const Text('检查文件夹'),
                  ),
                  const SizedBox(width: Insets.sm),
                  FilledButton(
                    onPressed: () async {
                      await state.confirmSharedSpaceCircuitBreaker(true);
                      if (mounted) await _loadEntries();
                    },
                    child: const Text('确认同步删除'),
                  ),
                ],
              ),
            ),
          ),
        if (!st.circuitBreaker.triggered &&
            (st.state == 'paused_root' ||
                st.state == 'paused_permission' ||
                st.errorCode.isNotEmpty))
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.xl,
              0,
              Insets.xl,
              Insets.md,
            ),
            child: Notice(
              title: '共享空间已暂停',
              message: st.errorDetail.isNotEmpty ? st.errorDetail : '请检查共享文件夹',
              action: OutlinedButton(
                onPressed: () => state.triggerSharedSpaceSync(),
                child: const Text('重试'),
              ),
            ),
          ),
        for (final c in st.conflicts)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.xl,
              0,
              Insets.xl,
              Insets.sm,
            ),
            child: Notice(
              title: '文件冲突：${c.relPath}',
              message: '已保留冲突副本 ${c.conflictPath.split("/").last}',
              action: Wrap(
                spacing: Insets.xs,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      await state.resolveSharedSpaceConflict(c.id, 'keep_both');
                      if (mounted) await _loadEntries();
                    },
                    child: const Text('保留两份'),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await state.resolveSharedSpaceConflict(
                        c.id,
                        'keep_original',
                      );
                      if (mounted) await _loadEntries();
                    },
                    child: const Text('留原件'),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await state.resolveSharedSpaceConflict(
                        c.id,
                        'keep_conflict',
                      );
                      if (mounted) await _loadEntries();
                    },
                    child: const Text('用副本替换'),
                  ),
                ],
              ),
            ),
          ),

        // 工具栏（与复制记录页同款 SearchField + Segmented + 紧凑按钮）
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.xl,
            0,
            Insets.xl,
            Insets.md,
          ),
          child: AdaptiveRow(
            minLead: 220,
            alignEnd: false,
            children: [
              Row(
                children: [
                  SearchField(
                    controller: _searchCtrl,
                    hint: '搜索共享空间…',
                    clearTooltip: '清除',
                    width: 200,
                    onChanged: (v) {
                      _searchDebounce?.cancel();
                      _searchDebounce = Timer(
                        const Duration(milliseconds: 220),
                        () {
                          if (!mounted) return;
                          setState(() => _query = v.trim());
                          _loadEntries();
                        },
                      );
                    },
                  ),
                  if (_currentDir.isNotEmpty && _query.isEmpty) ...[
                    const SizedBox(width: Insets.md),
                    Expanded(child: _breadcrumb(context)),
                  ],
                ],
              ),
              Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Segmented<String>(
                    value: syncMode,
                    segments: [
                      ('realtime', '实时'),
                      ('interval', '每 ${st.syncIntervalMinutes} 分'),
                      ('manual', '手动'),
                    ],
                    onChanged: (mode) async {
                      await state.updateSharedSpaceConfig(
                        UpdateSharedSpaceConfigRequest(syncMode: mode),
                      );
                    },
                  ),
                  OutlinedButton(
                    onPressed: _pickFilesToImport,
                    child: const Text('添加文件'),
                  ),
                  IconAction(
                    tooltip: '新建文件夹',
                    icon: AppIcons.plus,
                    onTap: _createFolder,
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await state.triggerSharedSpaceSync();
                      if (!mounted) return;
                      showToast(this.context, '已开始核对与同步');
                      await _loadEntries();
                    },
                    child: Text(
                      st.pendingRemoteCount > 0
                          ? '立即同步 (${st.pendingRemoteCount})'
                          : '立即同步',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const ThemedDivider(),

        // 主体：左文件列表（整区接受拖拽）+ 右侧复用预览面板
        Expanded(
          child: DropTarget(
            onDragEntered: (_) => setState(() => _dragging = true),
            onDragExited: (_) => setState(() => _dragging = false),
            onDragDone: (detail) {
              setState(() => _dragging = false);
              _importPaths(detail.files.map((f) => f.path).toList());
            },
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _entries.isEmpty && !_loadingEntries
                          ? _emptyDropZone(context)
                          : _entryList(context),
                    ),
                    if (_selected != null)
                      Expanded(
                        flex: 6,
                        child: FilePreviewPane(
                          title: _selected!.name,
                          subtitle:
                              '${humanBytes(_selected!.size.toInt())}'
                              '${_selected!.lastDeviceName.isNotEmpty ? " · ${_selected!.lastDeviceName}" : ""}',
                          localPath: _selected!.localPath,
                          ownerKey:
                              '${_selected!.relPath}@${_selected!.mtimeUnix}',
                          entries: [
                            FilePreviewPane.entryFromSharedSpace(_selected!),
                          ],
                          loadPreview:
                              ({
                                String relativePath = '',
                                int offset = 0,
                                int limit = 65536,
                              }) {
                                final targetRel = relativePath.isNotEmpty
                                    ? relativePath
                                    : _selected!.relPath;
                                return state.previewSharedSpaceFile(
                                  relativePath: targetRel,
                                  offset: offset,
                                  limit: limit,
                                );
                              },
                          onClose: () => setState(() => _selected = null),
                        ),
                      ),
                  ],
                ),
                if (_dragging)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        margin: const EdgeInsets.all(Insets.lg),
                        decoration: context.shape.box(
                          color: p.accent.withValues(alpha: 0.10),
                          border: p.accent,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(AppIcons.download, size: 28, color: p.accent),
                              const SizedBox(height: Insets.sm),
                              Text(
                                '松手复制到共享空间并同步',
                                style: context.text.titleSmall?.copyWith(
                                  color: p.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // 底部状态栏
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Insets.xl,
            vertical: Insets.sm,
          ),
          decoration: BoxDecoration(
            color: context.panel(p.surface),
            border: Border(top: BorderSide(color: p.border)),
          ),
          child: Row(
            children: [
              StatusDot(
                color: st.activeTransfers > 0 ? p.accent : p.online,
                label: st.activeTransfers > 0
                    ? '正在同步 ${st.activeFile} · ${(st.transferProgress * 100).round()}%'
                    : '共 ${st.totalFiles} 个文件（${humanBytes(st.totalBytes.toInt())}）'
                          '${st.lastSyncUnix > 0 ? " · 最近同步 ${_timeText(st.lastSyncUnix.toInt())}" : ""}',
              ),
              const Spacer(),
              TextButton(
                onPressed: _openActivityDialog,
                child: const Text('同步动态'),
              ),
              const SizedBox(width: Insets.xs),
              TextButton(
                onPressed: _openTrashDialog,
                child: Text(
                  st.trashCount > 0 ? '回收站 (${st.trashCount})' : '回收站',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _peerStatusDot(BuildContext context, SharedSpacePeerState peer) {
    final p = context.palette;
    final String statusText;
    final Color dotColor;
    if (peer.excluded) {
      statusText = '已排除';
      dotColor = p.textFaint;
    } else if (!peer.supported) {
      statusText = '需要更新';
      dotColor = p.warning;
    } else if (!peer.peerEnabled) {
      statusText = '未开启';
      dotColor = p.textFaint;
    } else if (!peer.online) {
      statusText = '离线';
      dotColor = p.textFaint;
    } else if (peer.connection == ConnectionKind.CONNECTION_KIND_RELAY) {
      statusText = '中转';
      dotColor = p.warning;
    } else {
      statusText = '直连';
      dotColor = p.online;
    }
    return StatusDot(
      color: dotColor,
      label: '${peer.deviceName} · $statusText',
    );
  }

  Widget _breadcrumb(BuildContext context) {
    final segs = _currentDir.split('/');
    final p = context.palette;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _currentDir = '';
                  _selected = null;
                });
                _loadEntries();
              },
              child: Text(
                '根目录',
                style: context.text.bodySmall?.copyWith(color: p.accent),
              ),
            ),
          ),
          for (var i = 0; i < segs.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text('/', style: context.text.bodySmall),
            ),
            MouseRegion(
              cursor: i == segs.length - 1
                  ? MouseCursor.defer
                  : SystemMouseCursors.click,
              child: GestureDetector(
                onTap: i == segs.length - 1
                    ? null
                    : () {
                        setState(() {
                          _currentDir = segs.sublist(0, i + 1).join('/');
                          _selected = null;
                        });
                        _loadEntries();
                      },
                child: Text(
                  segs[i],
                  style: context.text.bodySmall?.copyWith(
                    color: i == segs.length - 1 ? p.text : p.accent,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyDropZone(BuildContext context) {
    return EmptyState(
      icon: AppIcons.folder,
      title: _query.isNotEmpty ? '没有匹配的文件' : '把文件或文件夹拖到这里，立即同步',
      description: '也可以点击右上角「打开文件夹」，直接在本地目录里放文件、改文档或删除。',
      action: _query.isEmpty
          ? OutlinedButton(
              onPressed: _pickFilesToImport,
              child: const Text('选择文件…'),
            )
          : null,
    );
  }

  Widget _entryList(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              Insets.xl,
              Insets.md,
              Insets.xl,
              Insets.sm,
            ),
            itemCount: _entries.length,
            separatorBuilder: (_, _) =>
                const ThemedDivider(indent: Insets.md),
            itemBuilder: (_, i) {
              final item = _entries[i];
              return _EntryRow(
                item: item,
                selected: _selected?.relPath == item.relPath,
                timeText: _timeText(item.mtimeUnix.toInt()),
                onTap: () {
                  if (item.isDir) {
                    setState(() {
                      _currentDir = item.relPath;
                      _query = '';
                      _searchCtrl.clear();
                      _selected = null;
                    });
                    _loadEntries();
                  } else if (item.localExists) {
                    setState(() => _selected = item);
                  }
                },
                onDoubleTap: () {
                  if (!item.isDir &&
                      item.localExists &&
                      item.localPath.isNotEmpty) {
                    openFile(item.localPath);
                  }
                },
                onForceDownload: () async {
                  await AppScope.read(context).forceDownloadSharedSpaceEntry(
                    item.relPath,
                    allowRelay: true,
                  );
                  if (!mounted) return;
                  showToast(this.context, '已通过中转开始下载');
                },
                onDelete: () => _deleteEntry(item),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.xl,
            Insets.xs,
            Insets.xl,
            Insets.sm,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: context.shape.box(
              color: Colors.transparent,
              border: p.border,
              radius: context.shape.sm,
            ),
            child: Center(
              child: Text(
                '拖入文件或文件夹到这里即可复制并同步',
                style: context.text.bodySmall,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EntryRow extends StatefulWidget {
  const _EntryRow({
    required this.item,
    required this.selected,
    required this.timeText,
    required this.onTap,
    required this.onDoubleTap,
    required this.onForceDownload,
    required this.onDelete,
  });

  final SharedSpaceEntryItem item;
  final bool selected;
  final String timeText;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onForceDownload;
  final VoidCallback onDelete;

  @override
  State<_EntryRow> createState() => _EntryRowState();
}

class _EntryRowState extends State<_EntryRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final item = widget.item;

    final statusWidget = switch (item.syncStatus) {
      'downloading' => Text(
        '↓ ${(item.progress * 100).round()}%',
        style: context.text.bodySmall?.copyWith(color: p.accent),
      ),
      'paused_relay' => OutlinedButton(
        onPressed: widget.onForceDownload,
        child: const Text('中转挂起 · 下载'),
      ),
      'pending_sync' => Text('待同步', style: context.text.bodySmall),
      'hot_writing' => Tooltip(
        message: '检测到文件持续写入，已降低同步频率，停写后自动同步最新版',
        child: Text(
          '持续写入中',
          style: context.text.bodySmall?.copyWith(color: p.warning),
        ),
      ),
      'locked_retry' => Tooltip(
        message: item.statusDetail,
        child: Text(
          '程序占用中',
          style: context.text.bodySmall?.copyWith(color: p.warning),
        ),
      ),
      'missing_after_sync' => Tooltip(
        message: item.statusDetail,
        child: Text(
          '疑似被杀软拦截',
          style: context.text.bodySmall?.copyWith(color: p.danger),
        ),
      ),
      'conflict' => Icon(
        AppIcons.exclamationmarkCircle,
        size: 15,
        color: p.warning,
      ),
      _ => Icon(AppIcons.checkmark, size: 14, color: p.online),
    };

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onDoubleTap: widget.onDoubleTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Insets.sm,
            vertical: Insets.sm,
          ),
          decoration: BoxDecoration(
            color: widget.selected
                ? p.selection
                : (_hovered ? p.hover : Colors.transparent),
            borderRadius: BorderRadius.circular(context.shape.sm),
          ),
          child: Row(
            children: [
              Icon(
                item.isDir
                    ? AppIcons.folder
                    : (item.previewKind ==
                              FilePreviewKind.FILE_PREVIEW_KIND_IMAGE
                          ? AppIcons.photo
                          : AppIcons.doc),
                size: 16,
                color: item.isDir ? p.accent : p.textDim,
              ),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      item.isDir
                          ? '${item.childCount} 项'
                          : '${humanBytes(item.size.toInt())}'
                                '${widget.timeText.isNotEmpty ? " · ${widget.timeText}" : ""}'
                                '${item.lastDeviceName.isNotEmpty ? " · ${item.lastDeviceName}" : ""}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Insets.sm),
              statusWidget,
              if (_hovered || widget.selected) ...[
                const SizedBox(width: Insets.xs),
                if (item.localExists && item.localPath.isNotEmpty)
                  IconAction(
                    tooltip: revealLabel(context.l10n),
                    icon: AppIcons.openExternal,
                    onTap: () => revealFile(item.localPath),
                  ),
                if (item.localExists)
                  IconAction(
                    tooltip: '删除（移入回收站）',
                    icon: AppIcons.trash,
                    onTap: widget.onDelete,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 沿用配对对话框风格的统一桌面弹窗：顶部标题 + 右上角关闭图标 + 内容区 + 底部对齐按钮。
class _StyledDialog extends StatelessWidget {
  const _StyledDialog({
    required this.title,
    required this.body,
    required this.actions,
    this.width = 460,
    this.headerExtra,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final double width;
  final Widget? headerExtra;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Dialog(
      child: SizedBox(
        width: width,
        child: Padding(
          padding: const EdgeInsets.all(Insets.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(title, style: context.text.titleMedium),
                  ),
                  if (headerExtra != null) ...[
                    headerExtra!,
                    const SizedBox(width: Insets.sm),
                  ],
                  IconAction(
                    icon: AppIcons.xmark,
                    tooltip: l.close,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: Insets.lg),
              body,
              const SizedBox(height: Insets.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: Insets.sm),
                    actions[i],
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
