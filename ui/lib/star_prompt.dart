import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'daemon_client.dart';

/// 请用户去 GitHub 点 Star 的引导状态机。
///
/// 规则（尽量不打扰，同时避免遗漏后台静默同步的重度用户）：
/// - 装好满 [minDays] 天，并且累计同步/传送满 [minSyncs] 次才弹出里程碑弹窗；
/// - 「去点 Star」或「不再提示」之后永久关闭（弹窗、侧边栏入口、更新提示一并收起）；
/// - 「以后再说」隔 [snoozeDays] 天再弹一次，第二次再点就永久不再弹；
/// - 尚未点过 Star 也未关闭前，侧边栏底部可展示低打扰常驻入口（[showSidebarHint]）。
///
/// 状态只存在本机数据目录的 `star-prompt.json` 里，不上报。App 无从知道用户到底点没点，
/// 点了「去点 Star」就当点过了。
class StarPrompt {
  StarPrompt({this.path, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const url = 'https://github.com/baiyuze/pasteferry';
  static const minDays = 3;
  static const minSyncs = 20;
  static const snoozeDays = 7;

  /// 只存在内存里、不读写文件：跑测试时用，免得动到真实的数据目录
  StarPrompt.memory({DateTime Function()? now})
    : path = '',
      _now = now ?? DateTime.now;

  /// 为 null 时用数据目录里的默认位置；为空字符串时不读写文件
  final String? path;
  final DateTime Function() _now;
  /// 横幅该出现或收起时调用，由 AppState 接上 notifyListeners
  void Function()? onChanged;

  bool _loaded = false;
  int _firstUseUnix = 0;
  int _syncs = 0;
  int _snoozes = 0;
  int _snoozeUntilUnix = 0;
  bool _done = false;

  int get syncs => _syncs;
  bool get done => _done;

  int get _nowUnix => _now().millisecondsSinceEpoch ~/ 1000;

  bool get visible {
    if (!_loaded || _done || _syncs < minSyncs) return false;
    final now = _nowUnix;
    return now - _firstUseUnix >= minDays * 86400 && now >= _snoozeUntilUnix;
  }

  /// 桌面端侧边栏底部的轻量常驻入口：只要未点过 Star 且未明确关闭即可显示。
  bool get showSidebarHint => _loaded && !_done;

  File? get _file {
    final path = this.path ?? '${DaemonEndpoint.defaultDataDir()}${Platform.pathSeparator}star-prompt.json';
    return path.isEmpty ? null : File(path);
  }

  /// 读出上次的状态。第一次运行时记下首次使用时间。读写失败都不影响使用。
  Future<void> load() async {
    if (_loaded) return;
    await _readFromDisk();
    _loaded = true;
    if (_firstUseUnix <= 0) {
      _firstUseUnix = _nowUnix;
      await _save();
    }
    onChanged?.call();
  }

  /// 从磁盘重新同步状态：主窗口与快捷粘贴窗口是两个独立进程，共用同一份 `star-prompt.json`，
  /// 任一侧点过 Star 或关闭后，另一侧通过 [reload] 立刻同步，避免重复提示。
  Future<void> reload() async {
    if (_file == null) return;
    await _saving;
    final prevVisible = visible;
    final prevSidebar = showSidebarHint;
    final prevSyncs = _syncs;
    final prevDone = _done;
    await _readFromDisk();
    _loaded = true;
    if (_firstUseUnix <= 0) {
      _firstUseUnix = _nowUnix;
      await _save();
    }
    if (visible != prevVisible ||
        showSidebarHint != prevSidebar ||
        _syncs != prevSyncs ||
        _done != prevDone) {
      onChanged?.call();
    }
  }

  Future<void> _readFromDisk() async {
    final file = _file;
    try {
      if (file != null && await file.exists()) {
        final m = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        _firstUseUnix = (m['first_use_unix'] as num?)?.toInt() ?? _firstUseUnix;
        _syncs = (m['syncs'] as num?)?.toInt() ?? _syncs;
        _snoozes = (m['snoozes'] as num?)?.toInt() ?? _snoozes;
        _snoozeUntilUnix = (m['snooze_until_unix'] as num?)?.toInt() ?? _snoozeUntilUnix;
        _done = m['done'] as bool? ?? _done;
      }
    } catch (_) {
      // 文件坏了就保留当前状态或当第一次用
    }
  }

  /// 成功同步了一条（收到别的设备的、本机复制后发了出去，或完成一次文件传送）
  void recordSync({int count = 1}) {
    if (!_loaded || _done || count <= 0) return;
    final wasVisible = visible;
    _syncs += count;
    // 门槛以下每次都写盘；过门槛后每 5 次写一次，让里程碑弹窗展示更准确的真实次数
    if (_syncs <= minSyncs || _syncs % 5 == 0) _save();
    if (visible != wasVisible) onChanged?.call();
  }

  /// 用后台已存在的历史记录与已完成传送数兜底补齐计数，避免常驻后台、少开主窗口的重度用户一直达不到门槛。
  void syncFromHistory(int observedSyncs) {
    if (!_loaded || _done || observedSyncs <= _syncs) return;
    final wasVisible = visible;
    _syncs = observedSyncs;
    _save();
    if (visible != wasVisible) onChanged?.call();
  }

  /// 「去点 Star」：以后不再出现
  void starred() => _finish();

  /// 「×」：以后不再出现
  void dismiss() => _finish();

  /// 「以后再说」：第一次隔几天再提，第二次就不再提了
  void later() {
    if (_snoozes >= 1) {
      _finish();
      return;
    }
    _snoozes++;
    _snoozeUntilUnix = _nowUnix + snoozeDays * 86400;
    _save();
    onChanged?.call();
  }

  void _finish() {
    _done = true;
    _save();
    onChanged?.call();
  }

  // 写盘排队进行，免得两次写同时截断文件、写出半截内容
  Future<void> _saving = Future.value();

  Future<void> _save() => _saving = _saving.then((_) => _write());

  /// 等排队的写盘都做完
  @visibleForTesting
  Future<void> flushed() => _saving;

  Future<void> _write() async {
    final file = _file;
    if (file == null) return;
    try {
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'first_use_unix': _firstUseUnix,
          'syncs': _syncs,
          'snoozes': _snoozes,
          'snooze_until_unix': _snoozeUntilUnix,
          'done': _done,
        }),
      );
    } catch (_) {
      // 写不进去下次就再提一次，不值得打扰用户
    }
  }
}
