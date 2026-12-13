import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart'
    show getDirectoryPath, openFiles;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

/// 共享空间页面：对齐复制记录页的卡片列表 + 默认右侧分栏预览 + 真实虚线拖拽区 + 紧凑设备摘要。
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
  final _searchFocus = FocusNode();
  final _pageFocus = FocusNode();
  final Map<String, GlobalKey> _rowKeys = {};
  Timer? _searchDebounce;

  List<SharedSpaceEntryItem> _entries = const [];
  bool _loadingEntries = false;
  int _lastLoadedRevision = -1;
  bool _dragging = false;
  bool _busy = false;
  bool _splitEnabled = false;
  String? _draftDir;
  String? _selectedRelPath;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocusChange);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshAll();
    });
  }

  void _onSearchFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchFocus.removeListener(_onSearchFocusChange);
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _pageFocus.dispose();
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
          _selectedRelPath = null;
          _lastLoadedRevision = -1;
          _loadingEntries = false;
        });
      }
      return;
    }
    final targetRevision = st.revision.toInt();
    setState(() => _loadingEntries = true);
    try {
      final resp = await state.listSharedSpaceEntries(
        parentDir: _currentDir,
        query: _query,
      );
      if (!mounted) return;
      setState(() {
        _entries = resp.entries;
        _loadingEntries = false;
        _lastLoadedRevision = targetRevision;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingEntries = false;
          // 防止 RPC 失败时 build() 死循环重复拉取；等下次 revision 变更或用户手动刷新再重试
          _lastLoadedRevision = targetRevision;
        });
      }
    }
  }

  SharedSpaceEntryItem? _resolveSelected() {
    if (_entries.isEmpty || _selectedRelPath == null) return null;
    for (final it in _entries) {
      if (it.relPath == _selectedRelPath) return it;
    }
    return null;
  }

  void _clearSelection() {
    if (_searchFocus.hasFocus) {
      _searchFocus.unfocus();
    }
    if (_selectedRelPath != null || _splitEnabled) {
      setState(() {
        _selectedRelPath = null;
        _splitEnabled = false;
      });
    }
    _pageFocus.requestFocus();
  }

  void _openDir(String relPath) {
    setState(() {
      _currentDir = relPath;
      _query = '';
      _searchCtrl.clear();
      _selectedRelPath = null;
      _splitEnabled = false;
    });
    _pageFocus.requestFocus();
    _loadEntries();
  }

  void _goParentDir() {
    if (_currentDir.isEmpty) return;
    final segs = _currentDir.split('/');
    segs.removeLast();
    _openDir(segs.join('/'));
  }

  void _stepSelection(int delta) {
    if (_entries.isEmpty) return;
    final curIdx = _selectedRelPath == null
        ? -1
        : _entries.indexWhere((e) => e.relPath == _selectedRelPath);
    final nextIdx = curIdx < 0
        ? (delta > 0 ? 0 : _entries.length - 1)
        : (curIdx + delta).clamp(0, _entries.length - 1);
    final target = _entries[nextIdx];
    setState(() {
      _selectedRelPath = target.relPath;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _rowKeys[target.relPath]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 120),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  void _activateSelected({required bool canSplit}) {
    final selected = _resolveSelected();
    if (selected == null) return;
    if (selected.isDir) {
      _openDir(selected.relPath);
      return;
    }
    if (!selected.localExists) return;
    if (canSplit) {
      if (!_splitEnabled) {
        setState(() => _splitEnabled = true);
      } else if (selected.localPath.isNotEmpty) {
        openFile(selected.localPath);
      }
    } else if (selected.localPath.isNotEmpty) {
      openFile(selected.localPath);
    }
  }

  String _shortPath(String path) {
    final home =
        Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
    if (home != null && home.isNotEmpty) {
      final matched = Platform.isWindows
          ? path.toLowerCase().startsWith(home.toLowerCase())
          : path.startsWith(home);
      if (matched) {
        return '~${path.substring(home.length)}';
      }
    }
    return path;
  }

  String get _fileManagerName {
    if (Platform.isMacOS) return '访达';
    if (Platform.isWindows) return '资源管理器';
    return '文件管理器';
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
        _selectedRelPath = null;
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
        if (_selectedRelPath == item.relPath) _selectedRelPath = null;
        showToast(context, '已移入回收站');
        await _loadEntries();
      }
    } catch (e) {
      if (mounted) showToast(context, AppState.describeError(e), error: true);
    }
  }

  Future<void> _openPeersDialog(SharedSpaceStatus st) async {
    final excluded = st.excludedPeers.toSet();
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => _StyledDialog(
          title: '共享空间设备状态',
          width: 460,
          body: st.peers.isEmpty
              ? EmptyState(
                  icon: AppIcons.deviceLaptop,
                  title: '还没有已配对的电脑',
                  description: '在「设备」页完成配对并打开共享空间开关后，文件即可自动双向同步。',
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: SingleChildScrollView(
                    child: GroupSection(
                      title: '已配对设备（${st.peers.length}）',
                      footnote: '两端都开启共享空间开关才会同步；关掉某台设备不影响剪贴板和隔空传送。',
                      child: GroupBox(
                        children: [
                          for (final peer in st.peers)
                            SettingRow(
                              title: peer.deviceName,
                              description: _peerStatusDescription(peer),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _peerStatusDotOnly(ctx, peer),
                                  const SizedBox(width: Insets.md),
                                  SmallSwitch(
                                    value: !excluded.contains(peer.deviceId),
                                    onChanged: (checked) async {
                                      setDlg(() {
                                        if (checked) {
                                          excluded.remove(peer.deviceId);
                                        } else {
                                          excluded.add(peer.deviceId);
                                        }
                                      });
                                      await AppScope.read(
                                        context,
                                      ).updateSharedSpaceConfig(
                                        UpdateSharedSpaceConfigRequest(
                                          setExcludedPeers: true,
                                          excludedPeers: excluded.toList(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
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
                              description: _peerStatusDescription(peer),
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
                : Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: ctx.shape.box(
                      color: ctx.panel(ctx.palette.surface),
                      border: ctx.palette.border,
                      radius: ctx.shape.md,
                    ),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
              : Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: ctx.shape.box(
                    color: ctx.panel(ctx.palette.surface),
                    border: ctx.palette.border,
                    radius: ctx.shape.md,
                  ),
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
              child: GroupSection(
                title: '开始使用',
                footnote: '同步删除的文件会自动移入内置回收站保留 7 天，不会永久丢失；仅限自己的已配对电脑互通。',
                child: GroupBox(
                  children: [
                    SettingRow(
                      title: '共享文件夹位置',
                      description: _shortPath(targetDir),
                      child: OutlinedButton(
                        onPressed: () async {
                          final picked = await _pickAndValidateDir(targetDir);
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
                          '其他已配对电脑也打开开关后，拖入窗口或在$_fileManagerName里保存、修改和删除文件都会自动同步。',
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final canSplit = constraints.maxWidth >= 720;
        final selected = _resolveSelected();
        final previewItem =
            (selected != null && !selected.isDir && selected.localExists)
            ? selected
            : null;
        final showPreview = canSplit && _splitEnabled && previewItem != null;

        final workspace = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 简洁高级的顶部标题区：路径与设备状态收拢为可点击的精致胶囊；点击空白处取消选中
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _clearSelection,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Insets.xl,
                  40,
                  Insets.xl,
                  Insets.md,
                ),
                child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('共享空间', style: context.text.headlineSmall),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: Insets.sm,
                          runSpacing: Insets.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _QuietPill(
                              icon: AppIcons.folder,
                              label: _shortPath(st.dir),
                              tooltip: '在$_fileManagerName中打开共享文件夹',
                              onTap: () => openFile(st.dir),
                            ),
                            if (st.peers.isNotEmpty)
                              _peerSummaryPill(context, st),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Insets.md),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (st.pendingRemoteCount > 0)
                        FilledButton(
                          onPressed: () async {
                            await state.triggerSharedSpaceSync();
                            if (!mounted) return;
                            showToast(this.context, '已开始同步');
                            await _loadEntries();
                          },
                          child: Text('同步 (${st.pendingRemoteCount})'),
                        )
                      else
                        IconAction(
                          tooltip: '立即同步与核对',
                          icon: AppIcons.arrowClockwise,
                          onTap: () async {
                            await state.triggerSharedSpaceSync();
                            if (!mounted) return;
                            showToast(this.context, '已开始核对与同步');
                            await _loadEntries();
                          },
                        ),
                      const SizedBox(width: 2),
                      if (canSplit && previewItem != null)
                        IconAction(
                          tooltip: _splitEnabled ? '收起预览栏' : '展开预览栏',
                          icon: AppIcons.sidebarRight,
                          color: _splitEnabled ? p.accent : null,
                          onTap: () =>
                              setState(() => _splitEnabled = !_splitEnabled),
                        ),
                      const SizedBox(width: 2),
                      IconAction(
                        tooltip: '共享空间设置',
                        icon: AppIcons.gear,
                        onTap: () => _openSettingsDialog(st),
                      ),
                      const SizedBox(width: Insets.sm),
                      SmallSwitch(
                        value: true,
                        onChanged: _busy ? null : (v) => _setEnabled(v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ),

            // 熔断 / 目录异常 / 冲突告警条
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
                      OutlinedButton(
                        onPressed: () async {
                          await state.confirmSharedSpaceCircuitBreaker(false);
                          if (mounted) await _loadEntries();
                        },
                        child: const Text('取消并恢复'),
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
                  message: st.errorDetail.isNotEmpty
                      ? st.errorDetail
                      : '请检查共享文件夹',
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
                          await state.resolveSharedSpaceConflict(
                            c.id,
                            'keep_both',
                          );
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

            // 精简工具栏（只保留搜索 + 同步模式 + 添加）
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Insets.xl,
                0,
                Insets.xl,
                Insets.md,
              ),
              child: AdaptiveRow(
                minLead: 200,
                alignEnd: false,
                children: [
                  Row(
                    children: [
                      SearchField(
                        controller: _searchCtrl,
                        focusNode: _searchFocus,
                        hint: '搜索共享空间…',
                        clearTooltip: '清除',
                        width: 210,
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
                      PopupMenuButton<String>(
                        tooltip: '添加内容到共享空间',
                        onSelected: (v) {
                          if (v == 'files') _pickFilesToImport();
                          if (v == 'folder') _createFolder();
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'files', child: Text('添加文件…')),
                          PopupMenuItem(value: 'folder', child: Text('新建文件夹…')),
                        ],
                        child: Container(
                          height: 28,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: context.shape.box(
                            color: context.panel(p.surface),
                            border: p.border,
                            radius: context.shape.sm,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(AppIcons.plus, size: 13, color: p.text),
                              const SizedBox(width: 4),
                              Text('添加', style: context.text.labelMedium),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 主体工作区：左白底卡片列表 + 真实虚线拖拽卡 | 右常驻预览面板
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
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: _clearSelection,
                            child: _entries.isEmpty && !_loadingEntries
                                ? _emptyDropCard(context)
                                : _cardEntryList(context, selected),
                          ),
                        ),
                        if (showPreview)
                          Expanded(
                            flex: 6,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                0,
                                0,
                                Insets.xl,
                                Insets.md,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  context.shape.md,
                                ),
                                child: Container(
                                  decoration: context.shape.box(
                                    color: context.panel(p.surface),
                                    border: p.border,
                                    radius: context.shape.md,
                                  ),
                                  child: FilePreviewPane(
                                    title: previewItem.name,
                                    subtitle:
                                        '${humanBytes(previewItem.size.toInt())}'
                                        '${previewItem.lastDeviceName.isNotEmpty ? " · ${previewItem.lastDeviceName}" : ""}',
                                    localPath: previewItem.localPath,
                                    ownerKey:
                                        '${previewItem.relPath}@${previewItem.mtimeUnix}',
                                    entries: [
                                      FilePreviewPane.entryFromSharedSpace(
                                        previewItem,
                                      ),
                                    ],
                                    loadPreview:
                                        ({
                                          String relativePath = '',
                                          int offset = 0,
                                          int limit = 65536,
                                        }) {
                                          final targetRel =
                                              relativePath.isNotEmpty
                                              ? relativePath
                                              : previewItem.relPath;
                                          return state.previewSharedSpaceFile(
                                            relativePath: targetRel,
                                            offset: offset,
                                            limit: limit,
                                          );
                                        },
                                    onClose: () =>
                                        setState(() => _splitEnabled = false),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (_dragging)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              Insets.xl,
                              0,
                              Insets.xl,
                              Insets.md,
                            ),
                            child: _DashedBox(
                              color: p.accent,
                              fillColor: p.accent.withValues(alpha: 0.10),
                              radius: context.shape.md,
                              strokeWidth: 1.8,
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      AppIcons.download,
                                      size: 28,
                                      color: p.accent,
                                    ),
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
                      ),
                  ],
                ),
              ),
            ),

            // 柔和平衡的底栏
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Insets.xl,
                vertical: Insets.sm + 2,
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
                  _QuietPill(
                    icon: AppIcons.clock,
                    label: '同步动态',
                    onTap: _openActivityDialog,
                  ),
                  const SizedBox(width: Insets.sm),
                  _QuietPill(
                    icon: AppIcons.trash,
                    label: st.trashCount > 0 ? '回收站 (${st.trashCount})' : '回收站',
                    onTap: _openTrashDialog,
                  ),
                ],
              ),
            ),
          ],
        );

        return CallbackShortcuts(
          bindings: {
            SingleActivator(
              LogicalKeyboardKey.keyF,
              meta: Platform.isMacOS,
              control: !Platform.isMacOS,
            ): _searchFocus.requestFocus,
            if (!_searchFocus.hasFocus) ...{
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  _stepSelection(1),
              const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                  _stepSelection(-1),
              const SingleActivator(LogicalKeyboardKey.enter): () =>
                  _activateSelected(canSplit: canSplit),
              const SingleActivator(LogicalKeyboardKey.numpadEnter): () =>
                  _activateSelected(canSplit: canSplit),
              const SingleActivator(LogicalKeyboardKey.escape): () {
                if (_selectedRelPath != null || _splitEnabled) {
                  _clearSelection();
                } else if (_currentDir.isNotEmpty) {
                  _goParentDir();
                }
              },
              const SingleActivator(LogicalKeyboardKey.backspace): () {
                if (_currentDir.isNotEmpty) {
                  _goParentDir();
                }
              },
            },
          },
          child: Focus(
            focusNode: _pageFocus,
            autofocus: true,
            child: workspace,
          ),
        );
      },
    );
  }

  Widget _peerSummaryPill(BuildContext context, SharedSpaceStatus st) {
    final p = context.palette;
    final total = st.peers.length;
    final active = st.peers.where((e) => e.active).length;
    final needUpdate = st.peers
        .where((e) => !e.supported && !e.excluded)
        .length;

    final Color dotColor;
    final String label;
    if (active > 0) {
      dotColor = p.online;
      label = '$active/$total 台电脑同步中';
    } else if (needUpdate == total) {
      dotColor = p.warning;
      label = '$total 台已配对电脑需更新';
    } else {
      dotColor = p.textFaint;
      label = '0/$total 台已开启同步';
    }

    return _QuietPill(
      dotColor: dotColor,
      label: label,
      trailingIcon: AppIcons.chevronDown,
      tooltip: '查看和管理参与共享空间的设备',
      onTap: () => _openPeersDialog(st),
    );
  }

  String _peerStatusDescription(SharedSpacePeerState peer) {
    if (peer.excluded) return '已从共享空间排除';
    if (!peer.supported) return '对方版本较旧，更新后即可加入共享空间';
    if (!peer.peerEnabled) return '对方尚未打开共享空间开关';
    if (!peer.online) return '当前离线，上线后自动补齐差异';
    if (peer.connection == ConnectionKind.CONNECTION_KIND_RELAY) {
      return '已连通（经中转，小文件自动同步）';
    }
    return '已直连，实时双向同步中';
  }

  Widget _peerStatusDotOnly(BuildContext context, SharedSpacePeerState peer) {
    final p = context.palette;
    if (peer.excluded) return StatusDot(color: p.textFaint, label: '已排除');
    if (!peer.supported) return StatusDot(color: p.warning, label: '需更新');
    if (!peer.peerEnabled) return StatusDot(color: p.textFaint, label: '未开启');
    if (!peer.online) return StatusDot(color: p.textFaint, label: '离线');
    if (peer.connection == ConnectionKind.CONNECTION_KIND_RELAY) {
      return StatusDot(color: p.warning, label: '中转');
    }
    return StatusDot(color: p.online, label: '直连');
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
                  _selectedRelPath = null;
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
                          _selectedRelPath = null;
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

  Widget _emptyDropCard(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Insets.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440, maxHeight: 260),
          child: MouseRegion(
            cursor: _query.isEmpty
                ? SystemMouseCursors.click
                : MouseCursor.defer,
            child: GestureDetector(
              onTap: _query.isEmpty ? _pickFilesToImport : null,
              child: _DashedBox(
                color: p.border,
                fillColor: context.panel(p.surface.withValues(alpha: 0.7)),
                radius: context.shape.lg,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(Insets.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: p.accent.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(
                              context.shape.md,
                            ),
                          ),
                          child: Icon(
                            AppIcons.folder,
                            size: 22,
                            color: p.accent,
                          ),
                        ),
                        const SizedBox(height: Insets.md),
                        Text(
                          _query.isNotEmpty ? '没有匹配的文件' : '拖入文件或文件夹，立即同步',
                          style: context.text.titleSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _query.isNotEmpty
                              ? '换个关键词试试，或清空搜索框查看全部文件。'
                              : '点击这里选择文件，或点击上方路径直接在$_fileManagerName里增删改。',
                          textAlign: TextAlign.center,
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardEntryList(BuildContext context, SharedSpaceEntryItem? selected) {
    final p = context.palette;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.lg, Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 白底圆角文件列表卡片（与复制记录页同一质感与内边距）
          Container(
            clipBehavior: Clip.antiAlias,
            padding: const EdgeInsets.all(Insets.xs),
            decoration: context.shape.box(
              color: context.panel(p.surface),
              border: p.border,
              radius: context.shape.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < _entries.length; i++) ...[
                  if (i > 0) const ThemedDivider(indent: 52, endIndent: 8),
                  _EntryRow(
                    key: _rowKeys.putIfAbsent(
                      _entries[i].relPath,
                      () => GlobalKey(),
                    ),
                    item: _entries[i],
                    selected: selected?.relPath == _entries[i].relPath,
                    timeText: _timeText(_entries[i].mtimeUnix.toInt()),
                    onTap: () {
                      final item = _entries[i];
                      _pageFocus.requestFocus();
                      if (item.isDir) {
                        _openDir(item.relPath);
                      } else if (item.localExists) {
                        setState(() {
                          _selectedRelPath = item.relPath;
                          _splitEnabled = true;
                        });
                      } else {
                        setState(() {
                          _selectedRelPath = item.relPath;
                          _splitEnabled = false;
                        });
                      }
                    },
                    onDoubleTap: () {
                      final item = _entries[i];
                      if (!item.isDir &&
                          item.localExists &&
                          item.localPath.isNotEmpty) {
                        openFile(item.localPath);
                      }
                    },
                    onForceDownload: () async {
                      await AppScope.read(
                        context,
                      ).forceDownloadSharedSpaceEntry(
                        _entries[i].relPath,
                        allowRelay: true,
                      );
                      if (!mounted) return;
                      showToast(this.context, '已通过中转开始下载');
                    },
                    onDelete: () => _deleteEntry(_entries[i]),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Insets.md),
          // 紧贴列表下方的精致虚线投放卡片（不再漂在底部 600px 空白下）
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: _pickFilesToImport,
              child: _DashedBox(
                color: p.border,
                fillColor: context.panel(p.surface.withValues(alpha: 0.45)),
                radius: context.shape.md,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Insets.lg,
                    vertical: Insets.md + 2,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(AppIcons.plus, size: 14, color: p.textDim),
                      const SizedBox(width: Insets.sm),
                      Text(
                        '拖入文件或文件夹到这里即可复制并同步 · 或点此添加',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatefulWidget {
  const _EntryRow({
    super.key,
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

  (IconData, Color, String) _typeVisual(
    BuildContext context,
    SharedSpaceEntryItem item,
  ) {
    final p = context.palette;
    if (item.isDir) return (AppIcons.folder, p.accent, '文件夹');
    final ext = item.name.contains('.')
        ? item.name.split('.').last.toUpperCase()
        : '';
    return switch (item.previewKind) {
      FilePreviewKind.FILE_PREVIEW_KIND_IMAGE => (
        AppIcons.photo,
        const Color(0xFF0E9F6E),
        ext,
      ),
      FilePreviewKind.FILE_PREVIEW_KIND_MEDIA => (
        AppIcons.eye,
        const Color(0xFF7C3AED),
        ext,
      ),
      FilePreviewKind.FILE_PREVIEW_KIND_PDF => (
        AppIcons.docRichtext,
        const Color(0xFFDC2626),
        'PDF',
      ),
      FilePreviewKind.FILE_PREVIEW_KIND_DOCUMENT => (
        AppIcons.docRichtext,
        p.accent,
        ext,
      ),
      FilePreviewKind.FILE_PREVIEW_KIND_TABLE => (
        AppIcons.doc,
        const Color(0xFF15803D),
        ext,
      ),
      FilePreviewKind.FILE_PREVIEW_KIND_ARCHIVE => (
        AppIcons.archive,
        const Color(0xFFD97706),
        ext,
      ),
      FilePreviewKind.FILE_PREVIEW_KIND_TEXT => (
        AppIcons.textAlignLeft,
        const Color(0xFF4B5563),
        ext,
      ),
      _ => (AppIcons.doc, p.textDim, ext),
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final item = widget.item;
    final (icon, tint, extTag) = _typeVisual(context, item);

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
      'skipped_invalid_name' => Tooltip(
        message: item.statusDetail.isNotEmpty
            ? item.statusDetail
            : '文件名不兼容当前系统，请重命名',
        child: Text(
          '文件名不兼容',
          style: context.text.bodySmall?.copyWith(color: p.warning),
        ),
      ),
      'skipped_too_large' => Tooltip(
        message: item.statusDetail.isNotEmpty
            ? item.statusDetail
            : '超过单文件大小上限，请使用「隔空传送」',
        child: Text(
          '超过大小上限',
          style: context.text.bodySmall?.copyWith(color: p.warning),
        ),
      ),
      'skipped_cloud_placeholder' => Tooltip(
        message: item.statusDetail.isNotEmpty
            ? item.statusDetail
            : '云盘纯云端占位符，已跳过同步',
        child: Text(
          '云盘占位符',
          style: context.text.bodySmall?.copyWith(color: p.textDim),
        ),
      ),
      'permission_denied' => Tooltip(
        message: item.statusDetail.isNotEmpty
            ? item.statusDetail
            : '无权限读写此文件',
        child: Text(
          '无权限',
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

    final selectedBar = context.shape.pixel && widget.selected;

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
            horizontal: Insets.md,
            vertical: Insets.sm + 2,
          ),
          decoration: selectedBar
              ? BoxDecoration(
                  color: p.selection,
                  border: BorderDirectional(
                    start: BorderSide(color: p.accent, width: 3),
                  ),
                )
              : BoxDecoration(
                  color: widget.selected
                      ? p.accent.withValues(alpha: 0.12)
                      : (_hovered ? p.hover : Colors.transparent),
                  borderRadius: BorderRadius.circular(context.shape.sm),
                ),
          child: Row(
            children: [
              // 34x34 柔和色块类型徽章
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(context.shape.sm + 1),
                ),
                child: Icon(icon, size: 17, color: tint),
              ),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.isDir
                          ? '${item.childCount} 项'
                          : '${extTag.isNotEmpty && extTag.length <= 6 ? "$extTag · " : ""}'
                                '${humanBytes(item.size.toInt())}'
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
              if (_hovered || widget.selected) ...[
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
                const SizedBox(width: Insets.xs),
              ],
              statusWidget,
            ],
          ),
        ),
      ),
    );
  }
}

/// 柔和轻量可点击胶囊（用于路径、设备摘要、底栏入口）。
class _QuietPill extends StatefulWidget {
  const _QuietPill({
    required this.label,
    required this.onTap,
    this.icon,
    this.dotColor,
    this.trailingIcon,
    this.tooltip,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? dotColor;
  final IconData? trailingIcon;
  final String? tooltip;

  @override
  State<_QuietPill> createState() => _QuietPillState();
}

class _QuietPillState extends State<_QuietPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final body = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: _hovered ? p.hover : p.fill.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(context.shape.sm),
            border: Border.all(color: _hovered ? p.border : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.dotColor != null) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: context.shape.circle(color: widget.dotColor!),
                ),
                const SizedBox(width: 6),
              ],
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 13, color: p.textDim),
                const SizedBox(width: 5),
              ],
              Text(
                widget.label,
                style: context.text.bodySmall?.copyWith(
                  color: _hovered ? p.text : p.textDim,
                ),
              ),
              if (widget.trailingIcon != null) ...[
                const SizedBox(width: 4),
                Icon(widget.trailingIcon, size: 11, color: p.textFaint),
              ],
            ],
          ),
        ),
      ),
    );
    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: body);
    }
    return body;
  }
}

/// 真实虚线圆角容器，用于拖拽投放区。
class _DashedBox extends StatelessWidget {
  const _DashedBox({
    required this.color,
    required this.fillColor,
    required this.radius,
    required this.child,
    this.strokeWidth = 1.2,
  });

  final Color color;
  final Color fillColor;
  final double radius;
  final double strokeWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRectPainter(
        color: color,
        radius: radius,
        strokeWidth: strokeWidth,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  const _DashedRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dash = 5.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final next = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth;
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
