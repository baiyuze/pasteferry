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
import '../platform.dart';
import '../theme.dart';
import '../widgets/backdrop.dart';
import '../widgets/common.dart';
import '../widgets/record_viewer/file_preview_pane.dart';
import '../widgets/send_dialog.dart' show revealLabel;

/// 共享空间页面：左侧独立入口，支持目录配置、总开关、实时/周期/手动同步、
/// 拖拽复制放入、直接操作本地目录、复用复制记录内容预览、回收站还原与冲突处理。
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
    } catch (e) {
      if (mounted) {
        setState(() => _loadingEntries = false);
      }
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

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String _formatTime(int unixSec) {
    if (unixSec <= 0) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(unixSec * 1000);
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes} 分钟前';
    if (diff.inHours < 24) return '${diff.inHours} 小时前';
    return '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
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
          '检测到该目录位于 ${v.cloudDriveName} 同步目录内，两个同步引擎同时工作可能导致冲突或重复上传，强烈建议改用独立目录。',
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
          '该文件夹已有 ${v.existingFiles} 个文件（共 ${_formatBytes(v.existingBytes.toInt())}）。开启后将与对方共享空间双向合并，不会删除现有文件。',
        );
      }
      if (warnings.isNotEmpty) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('确认使用该文件夹'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _shortPath(v.resolvedPath),
                    style: ctx.text.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: ctx.palette.textDim,
                    ),
                  ),
                  const SizedBox(height: Insets.md),
                  for (final w in warnings) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          AppIcons.exclamationmarkCircle,
                          size: 16,
                          color: ctx.palette.warning,
                        ),
                        const SizedBox(width: Insets.sm),
                        Expanded(child: Text(w, style: ctx.text.bodyMedium)),
                      ],
                    ),
                    const SizedBox(height: Insets.sm),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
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
          builder: (ctx) => AlertDialog(
            title: const Text('存在同名文件'),
            content: Text(
              '目标目录中已存在 ${resp.conflictNames.take(3).join("、")}'
              '${resp.conflictNames.length > 3 ? " 等 ${resp.conflictNames.length} 项" : ""}，要如何处理？',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, null),
                child: const Text('取消'),
              ),
              TextButton(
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
      builder: (ctx) => AlertDialog(
        title: const Text('新建文件夹'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: '输入文件夹名称'),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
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
      builder: (ctx) => AlertDialog(
        title: const Text('删除并同步到其他设备'),
        content: Text(
          '确定要删除「${item.name}」吗？\n该项会移入回收站保留，其他已配对电脑也会同步移除到各自的回收站。',
        ),
        actions: [
          TextButton(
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
    var interval = st.syncIntervalMinutes > 0 ? st.syncIntervalMinutes : 15;
    var retention = st.trashRetentionDays > 0 ? st.trashRetentionDays : 7;
    var currentDir = st.dir;
    final excluded = st.excludedPeers.toSet();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('共享空间设置'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('本地共享文件夹', style: ctx.text.titleSmall),
                  const SizedBox(height: Insets.xs),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _shortPath(currentDir),
                          overflow: TextOverflow.ellipsis,
                          style: ctx.text.bodySmall?.copyWith(
                            color: ctx.palette.textDim,
                          ),
                        ),
                      ),
                      const SizedBox(width: Insets.sm),
                      OutlinedButton(
                        onPressed: () async {
                          final picked = await _pickAndValidateDir(currentDir);
                          if (picked != null) {
                            setDlg(() => currentDir = picked);
                          }
                        },
                        child: const Text('更改…'),
                      ),
                    ],
                  ),
                  const SizedBox(height: Insets.lg),
                  Text('同步模式', style: ctx.text.titleSmall),
                  const SizedBox(height: Insets.xs),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'realtime', label: Text('实时')),
                      ButtonSegment(value: 'interval', label: Text('定时周期')),
                      ButtonSegment(value: 'manual', label: Text('手动')),
                    ],
                    selected: {syncMode},
                    onSelectionChanged: (s) => setDlg(() => syncMode = s.first),
                  ),
                  if (syncMode == 'interval') ...[
                    const SizedBox(height: Insets.sm),
                    Row(
                      children: [
                        const Text('同步周期：'),
                        const SizedBox(width: Insets.sm),
                        DropdownButton<int>(
                          value: [5, 15, 30, 60].contains(interval)
                              ? interval
                              : 15,
                          items: const [
                            DropdownMenuItem(value: 5, child: Text('每 5 分钟')),
                            DropdownMenuItem(value: 15, child: Text('每 15 分钟')),
                            DropdownMenuItem(value: 30, child: Text('每 30 分钟')),
                            DropdownMenuItem(value: 60, child: Text('每 60 分钟')),
                          ],
                          onChanged: (v) {
                            if (v != null) setDlg(() => interval = v);
                          },
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: Insets.lg),
                  Text('回收站保留时间', style: ctx.text.titleSmall),
                  const SizedBox(height: Insets.xs),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 3, label: Text('3 天')),
                      ButtonSegment(value: 7, label: Text('7 天')),
                      ButtonSegment(value: 30, label: Text('30 天')),
                    ],
                    selected: {
                      [3, 7, 30].contains(retention) ? retention : 7,
                    },
                    onSelectionChanged: (s) =>
                        setDlg(() => retention = s.first),
                  ),
                  if (st.peers.isNotEmpty) ...[
                    const SizedBox(height: Insets.lg),
                    Text('参与共享的已配对设备', style: ctx.text.titleSmall),
                    const SizedBox(height: Insets.xs),
                    for (final peer in st.peers)
                      CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: !excluded.contains(peer.deviceId),
                        title: Text(peer.deviceName),
                        subtitle: Text(
                          peer.peerEnabled
                              ? '对方已开启共享空间'
                              : (peer.supported ? '对方未开启' : '需要更新版本'),
                          style: ctx.text.bodySmall?.copyWith(
                            color: ctx.palette.textDim,
                          ),
                        ),
                        onChanged: (checked) {
                          setDlg(() {
                            if (checked == true) {
                              excluded.remove(peer.deviceId);
                            } else {
                              excluded.add(peer.deviceId);
                            }
                          });
                        },
                      ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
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
        builder: (ctx, setDlg) => AlertDialog(
          title: Row(
            children: [
              const Expanded(child: Text('共享空间回收站')),
              if (resp.items.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    await state.emptySharedSpaceTrash();
                    resp = await state.listSharedSpaceTrash();
                    setDlg(() {});
                  },
                  child: const Text('清空'),
                ),
            ],
          ),
          content: SizedBox(
            width: 520,
            height: 360,
            child: resp.items.isEmpty
                ? Center(
                    child: Text(
                      '回收站是空的\n同步删除的文件会在这里安全保留',
                      textAlign: TextAlign.center,
                      style: ctx.text.bodyMedium?.copyWith(
                        color: ctx.palette.textDim,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: resp.items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final it = resp.items[i];
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          it.isDir ? AppIcons.folder : AppIcons.doc,
                          size: 18,
                        ),
                        title: Text(
                          it.relPath,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${_formatBytes(it.size.toInt())} · '
                          '由 ${it.deletedByName.isNotEmpty ? it.deletedByName : "本机"} 删除 · '
                          '${_formatTime(it.deletedAtUnix.toInt())}',
                          style: ctx.text.bodySmall?.copyWith(
                            color: ctx.palette.textDim,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () async {
                                await state.restoreSharedSpaceTrash(it.id);
                                resp = await state.listSharedSpaceTrash();
                                setDlg(() {});
                                if (mounted) {
                                  showToast(context, '已还原「${it.name}」');
                                  await _loadEntries();
                                }
                              },
                              child: const Text('还原'),
                            ),
                            IconButton(
                              tooltip: '彻底删除',
                              icon: Icon(AppIcons.trash, size: 15),
                              onPressed: () async {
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
          actions: [
            TextButton(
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
      builder: (ctx) => AlertDialog(
        title: const Text('同步动态'),
        content: SizedBox(
          width: 520,
          height: 360,
          child: resp.events.isEmpty
              ? Center(
                  child: Text(
                    '暂无同步动态',
                    style: ctx.text.bodyMedium?.copyWith(
                      color: ctx.palette.textDim,
                    ),
                  ),
                )
              : ListView.separated(
                  itemCount: resp.events.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final ev = resp.events[i];
                    return ListTile(
                      dense: true,
                      title: Text(
                        ev.relPath.isNotEmpty
                            ? '${ev.relPath} · ${ev.message}'
                            : ev.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        _formatTime(ev.atUnix.toInt()),
                        style: ctx.text.bodySmall?.copyWith(
                          color: ctx.palette.textDim,
                        ),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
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
      return const Center(child: CircularProgressIndicator());
    }

    if (!st.enabled) {
      return _buildOnboarding(context, st);
    }

    return _buildWorkspace(context, state, st);
  }

  Widget _buildOnboarding(BuildContext context, SharedSpaceStatus st) {
    final p = context.palette;
    final targetDir = _draftDir ?? (st.dir.isNotEmpty ? st.dir : st.defaultDir);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _headerBar(
          context,
          title: '共享空间',
          trailing: Switch(
            value: false,
            onChanged: _busy ? null : (v) => _setEnabled(v, dir: targetDir),
          ),
        ),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                padding: const EdgeInsets.all(Insets.xl),
                decoration: BoxDecoration(
                  color: context.panel(p.surface),
                  borderRadius: BorderRadius.circular(context.shape.lg),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: p.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(context.shape.md),
                      ),
                      child: Icon(AppIcons.folder, size: 28, color: p.accent),
                    ),
                    const SizedBox(height: Insets.md),
                    Text('跨设备实时共享空间', style: context.text.titleMedium),
                    const SizedBox(height: Insets.sm),
                    Text(
                      '在本机选定一个共享文件夹并打开开关。其他已配对电脑也打开后，'
                      '无论是直接拖到这个窗口，还是在访达里保存、修改或删除文件，都会自动同步。',
                      textAlign: TextAlign.center,
                      style: context.text.bodyMedium?.copyWith(
                        color: p.textDim,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: Insets.lg),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Insets.md,
                        vertical: Insets.sm,
                      ),
                      decoration: BoxDecoration(
                        color: p.fill,
                        borderRadius: BorderRadius.circular(context.shape.sm),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        children: [
                          Icon(AppIcons.folder, size: 16, color: p.textDim),
                          const SizedBox(width: Insets.sm),
                          Expanded(
                            child: Text(
                              _shortPath(targetDir),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall,
                            ),
                          ),
                          TextButton(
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
                        ],
                      ),
                    ),
                    const SizedBox(height: Insets.lg),
                    FilledButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _setEnabled(true, dir: targetDir),
                      icon: Icon(AppIcons.sync, size: 16),
                      label: Text(_busy ? '正在启用…' : '开启共享空间并创建文件夹'),
                    ),
                    const SizedBox(height: Insets.md),
                    Text(
                      '同步删除的文件会自动移入内置回收站保留 7 天，不会永久丢失；仅限自己的已配对电脑互通。',
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall?.copyWith(color: p.textDim),
                    ),
                  ],
                ),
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
    final modeLabel = switch (syncMode) {
      'interval' => '每 ${st.syncIntervalMinutes} 分钟',
      'manual' => '手动同步',
      _ => '实时同步',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _headerBar(
          context,
          title: '共享空间',
          subtitle: _shortPath(st.dir),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton.icon(
                onPressed: () => openFile(st.dir),
                icon: Icon(AppIcons.folder, size: 15),
                label: const Text('打开文件夹'),
              ),
              const SizedBox(width: Insets.sm),
              IconButton(
                tooltip: '共享空间设置',
                icon: Icon(AppIcons.gear, size: 18),
                onPressed: () => _openSettingsDialog(st),
              ),
              const SizedBox(width: Insets.xs),
              Switch(
                value: true,
                onChanged: _busy ? null : (v) => _setEnabled(v),
              ),
            ],
          ),
        ),
        // 参与设备状态栏
        if (st.peers.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Insets.lg,
              vertical: Insets.xs + 2,
            ),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            child: Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '已配对设备：',
                  style: context.text.bodySmall?.copyWith(color: p.textDim),
                ),
                for (final peer in st.peers) _peerChip(context, peer),
              ],
            ),
          ),
        // 熔断 / 目录异常 / 冲突告警横幅
        if (st.circuitBreaker.triggered) _circuitBreakerBanner(context, st),
        if (!st.circuitBreaker.triggered &&
            (st.state == 'paused_root' ||
                st.state == 'paused_permission' ||
                st.errorCode.isNotEmpty))
          _errorBanner(context, st),
        for (final c in st.conflicts) _conflictBanner(context, c),

        // 工具栏：面包屑 / 搜索 / 添加 / 同步模式 / 立即同步
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.lg,
            Insets.sm,
            Insets.lg,
            Insets.sm,
          ),
          child: Row(
            children: [
              Expanded(child: _breadcrumbOrSearch(context)),
              const SizedBox(width: Insets.sm),
              SizedBox(
                width: 180,
                height: 32,
                child: TextField(
                  controller: _searchCtrl,
                  style: context.text.bodySmall,
                  decoration: InputDecoration(
                    hintText: '搜索文件名…',
                    prefixIcon: Icon(AppIcons.search, size: 14),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: Icon(AppIcons.clearField, size: 14),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                              _loadEntries();
                            },
                          ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: Insets.sm,
                      vertical: 6,
                    ),
                  ),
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
              ),
              const SizedBox(width: Insets.sm),
              OutlinedButton.icon(
                onPressed: _pickFilesToImport,
                icon: Icon(AppIcons.plus, size: 15),
                label: const Text('添加文件'),
              ),
              const SizedBox(width: Insets.xs),
              IconButton(
                tooltip: '新建文件夹',
                icon: Icon(AppIcons.folder, size: 17),
                onPressed: _createFolder,
              ),
              const SizedBox(width: Insets.xs),
              PopupMenuButton<String>(
                tooltip: '切换同步模式',
                onSelected: (v) async {
                  final parts = v.split(':');
                  final req = UpdateSharedSpaceConfigRequest(
                    syncMode: parts[0],
                  );
                  if (parts.length == 2) {
                    req.syncIntervalMinutes = int.parse(parts[1]);
                  }
                  await state.updateSharedSpaceConfig(req);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'realtime', child: Text('实时同步（默认）')),
                  PopupMenuItem(value: 'interval:5', child: Text('每 5 分钟同步')),
                  PopupMenuItem(value: 'interval:15', child: Text('每 15 分钟同步')),
                  PopupMenuItem(value: 'interval:30', child: Text('每 30 分钟同步')),
                  PopupMenuItem(value: 'interval:60', child: Text('每 60 分钟同步')),
                  PopupMenuItem(value: 'manual', child: Text('仅手动同步')),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Insets.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(context.shape.sm),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(modeLabel, style: context.text.bodySmall),
                      const SizedBox(width: 4),
                      Icon(AppIcons.chevronDown, size: 13),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: Insets.xs),
              FilledButton.tonalIcon(
                onPressed: () async {
                  await state.triggerSharedSpaceSync();
                  if (!mounted) return;
                  showToast(this.context, '已开始核对与同步');
                  await _loadEntries();
                },
                icon: Icon(AppIcons.arrowClockwise, size: 14),
                label: Text(
                  st.pendingRemoteCount > 0
                      ? '立即同步 (${st.pendingRemoteCount})'
                      : '立即同步',
                ),
              ),
            ],
          ),
        ),

        // 主体：左文件区（含全区拖拽）+ 右内容预览面板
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
                              '${_formatBytes(_selected!.size.toInt())}'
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
                        margin: const EdgeInsets.all(Insets.md),
                        decoration: BoxDecoration(
                          color: p.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(context.shape.md),
                          border: Border.all(color: p.accent, width: 2),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(AppIcons.download, size: 32, color: p.accent),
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
            horizontal: Insets.lg,
            vertical: Insets.sm,
          ),
          decoration: BoxDecoration(
            color: context.panel(p.surface),
            border: Border(top: BorderSide(color: p.border)),
          ),
          child: Row(
            children: [
              Icon(
                st.activeTransfers > 0
                    ? AppIcons.sync
                    : AppIcons.checkmarkCircle,
                size: 14,
                color: st.activeTransfers > 0 ? p.accent : p.online,
              ),
              const SizedBox(width: Insets.xs),
              Expanded(
                child: Text(
                  st.activeTransfers > 0
                      ? '正在同步 ${st.activeFile} · ${(st.transferProgress * 100).round()}%'
                      : '共 ${st.totalFiles} 个文件（${_formatBytes(st.totalBytes.toInt())}）'
                            '${st.lastSyncUnix > 0 ? " · 最近同步 ${_formatTime(st.lastSyncUnix.toInt())}" : ""}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(color: p.textDim),
                ),
              ),
              TextButton(
                onPressed: _openActivityDialog,
                child: const Text('同步动态'),
              ),
              const SizedBox(width: Insets.xs),
              TextButton.icon(
                onPressed: _openTrashDialog,
                icon: Icon(AppIcons.trash, size: 14),
                label: Text(
                  st.trashCount > 0 ? '回收站 (${st.trashCount})' : '回收站',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _headerBar(
    BuildContext context, {
    required String title,
    String? subtitle,
    required Widget trailing,
  }) {
    final p = context.palette;
    return Container(
      padding: EdgeInsets.fromLTRB(
        Insets.lg,
        Platform.isMacOS ? 36 : Insets.md,
        Insets.lg,
        Insets.md,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(color: p.textDim),
                  ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _peerChip(BuildContext context, SharedSpacePeerState peer) {
    final p = context.palette;
    final String statusText;
    final Color dotColor;
    if (peer.excluded) {
      statusText = '已排除';
      dotColor = p.textDim;
    } else if (!peer.supported) {
      statusText = '需要更新';
      dotColor = p.warning;
    } else if (!peer.peerEnabled) {
      statusText = '未开启';
      dotColor = p.textDim;
    } else if (!peer.online) {
      statusText = '离线';
      dotColor = p.textDim;
    } else if (peer.connection == ConnectionKind.CONNECTION_KIND_RELAY) {
      statusText = '中转';
      dotColor = p.warning;
    } else {
      statusText = '直连';
      dotColor = p.online;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            '${peer.deviceName} · $statusText',
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _circuitBreakerBanner(BuildContext context, SharedSpaceStatus st) {
    final p = context.palette;
    final cb = st.circuitBreaker;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.lg,
        vertical: Insets.sm,
      ),
      color: p.danger.withValues(alpha: 0.12),
      child: Row(
        children: [
          Icon(AppIcons.exclamationmarkCircle, size: 18, color: p.danger),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              '批量删除保护已触发：检测到移除了 ${cb.deletedCount} 个文件（共 ${_formatBytes(cb.deletedBytes.toInt())}），'
              '已暂停对外同步删除，请先核查本地文件夹。',
              style: context.text.bodySmall,
            ),
          ),
          TextButton(
            onPressed: () => openFile(st.dir),
            child: const Text('检查文件夹'),
          ),
          FilledButton(
            onPressed: () async {
              await AppScope.read(
                context,
              ).confirmSharedSpaceCircuitBreaker(true);
              if (mounted) await _loadEntries();
            },
            child: const Text('确认同步删除'),
          ),
        ],
      ),
    );
  }

  Widget _errorBanner(BuildContext context, SharedSpaceStatus st) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.lg,
        vertical: Insets.sm,
      ),
      color: p.warning.withValues(alpha: 0.14),
      child: Row(
        children: [
          Icon(AppIcons.exclamationmarkCircle, size: 16, color: p.warning),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              st.errorDetail.isNotEmpty ? st.errorDetail : '共享空间暂时暂停',
              style: context.text.bodySmall,
            ),
          ),
          TextButton(
            onPressed: () => AppScope.read(context).triggerSharedSpaceSync(),
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  Widget _conflictBanner(BuildContext context, SharedSpaceConflict c) {
    final p = context.palette;
    final state = AppScope.read(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.lg,
        vertical: Insets.xs + 2,
      ),
      color: p.warning.withValues(alpha: 0.10),
      child: Row(
        children: [
          Icon(AppIcons.exclamationmarkCircle, size: 16, color: p.warning),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              '文件冲突：${c.relPath}（已保留副本 ${c.conflictPath.split("/").last}）',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall,
            ),
          ),
          TextButton(
            onPressed: () async {
              await state.resolveSharedSpaceConflict(c.id, 'keep_both');
              if (mounted) await _loadEntries();
            },
            child: const Text('保留两份'),
          ),
          TextButton(
            onPressed: () async {
              await state.resolveSharedSpaceConflict(c.id, 'keep_original');
              if (mounted) await _loadEntries();
            },
            child: const Text('留原件'),
          ),
          TextButton(
            onPressed: () async {
              await state.resolveSharedSpaceConflict(c.id, 'keep_conflict');
              if (mounted) await _loadEntries();
            },
            child: const Text('用副本替换'),
          ),
        ],
      ),
    );
  }

  Widget _breadcrumbOrSearch(BuildContext context) {
    if (_query.isNotEmpty) {
      return Text('搜索结果：“$_query”', style: context.text.bodySmall);
    }
    final segs = _currentDir.isEmpty ? const <String>[] : _currentDir.split('/');
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          InkWell(
            onTap: _currentDir.isEmpty
                ? null
                : () {
                    setState(() {
                      _currentDir = '';
                      _selected = null;
                    });
                    _loadEntries();
                  },
            child: Text(
              '根目录',
              style: context.text.bodySmall?.copyWith(
                fontWeight: _currentDir.isEmpty
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ),
          for (var i = 0; i < segs.length; i++) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Text('/'),
            ),
            InkWell(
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
                  fontWeight: i == segs.length - 1
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyDropZone(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Container(
        margin: const EdgeInsets.all(Insets.xl),
        padding: const EdgeInsets.all(Insets.xl),
        constraints: const BoxConstraints(maxWidth: 460),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.shape.md),
          border: Border.all(color: p.border, style: BorderStyle.solid),
          color: context.panel(p.fill.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.folder, size: 36, color: p.textDim),
            const SizedBox(height: Insets.md),
            Text(
              _query.isNotEmpty ? '没有匹配的文件' : '把文件或文件夹拖到这里，立即同步',
              style: context.text.titleSmall,
            ),
            const SizedBox(height: Insets.xs),
            Text(
              '也可以点击右上角「打开文件夹」，直接在本地目录里放文件、改文档或删除。',
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(color: p.textDim),
            ),
            if (_query.isEmpty) ...[
              const SizedBox(height: Insets.md),
              FilledButton.tonalIcon(
                onPressed: _pickFilesToImport,
                icon: Icon(AppIcons.plus, size: 15),
                label: const Text('选择文件…'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _entryList(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md),
            itemCount: _entries.length,
            separatorBuilder: (_, _) => Divider(height: 1, color: p.border),
            itemBuilder: (_, i) {
              final item = _entries[i];
              final isSelected = _selected?.relPath == item.relPath;
              return _entryRow(context, item, isSelected);
            },
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(
            Insets.md,
            Insets.xs,
            Insets.md,
            Insets.sm,
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.shape.sm),
            border: Border.all(color: p.border),
          ),
          child: Center(
            child: Text(
              '拖入文件或文件夹到这里即可复制并同步',
              style: context.text.bodySmall?.copyWith(color: p.textDim),
            ),
          ),
        ),
      ],
    );
  }

  Widget _entryRow(
    BuildContext context,
    SharedSpaceEntryItem item,
    bool selected,
  ) {
    final p = context.palette;
    final state = AppScope.read(context);

    final statusBadge = switch (item.syncStatus) {
      'downloading' => Text(
        '↓ ${(item.progress * 100).round()}%',
        style: context.text.bodySmall?.copyWith(color: p.accent),
      ),
      'paused_relay' => TextButton(
        onPressed: () async {
          await state.forceDownloadSharedSpaceEntry(
            item.relPath,
            allowRelay: true,
          );
          if (!mounted) return;
          showToast(this.context, '已通过中转开始下载');
        },
        style: TextButton.styleFrom(
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        child: const Text('中转挂起 · 下载'),
      ),
      'pending_sync' => Text(
        '待同步',
        style: context.text.bodySmall?.copyWith(color: p.textDim),
      ),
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

    return Material(
      color: selected ? p.accent.withValues(alpha: 0.10) : Colors.transparent,
      borderRadius: BorderRadius.circular(context.shape.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.shape.sm),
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
          if (!item.isDir && item.localExists && item.localPath.isNotEmpty) {
            openFile(item.localPath);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Insets.sm,
            vertical: Insets.sm,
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
                size: 18,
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
                      style: context.text.bodyMedium,
                    ),
                    Text(
                      item.isDir
                          ? '${item.childCount} 项'
                          : '${_formatBytes(item.size.toInt())}'
                                '${item.mtimeUnix > 0 ? " · ${_formatTime(item.mtimeUnix.toInt())}" : ""}'
                                '${item.lastDeviceName.isNotEmpty ? " · ${item.lastDeviceName}" : ""}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(color: p.textDim),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Insets.sm),
              statusBadge,
              const SizedBox(width: Insets.xs),
              if (item.localExists && item.localPath.isNotEmpty)
                IconButton(
                  tooltip: revealLabel(context.l10n),
                  icon: Icon(AppIcons.openExternal, size: 14),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => revealFile(item.localPath),
                ),
              if (item.localExists)
                IconButton(
                  tooltip: '删除（移入回收站）',
                  icon: Icon(AppIcons.trash, size: 14),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _deleteEntry(item),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
