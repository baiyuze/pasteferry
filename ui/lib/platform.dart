import 'dart:io';

import 'package:flutter/services.dart';

import 'i18n.dart';
import 'mobile/host.dart';

const _desktopChannel = MethodChannel('com.pasteferry.app/lifecycle');

/// 随平台变化的叫法：Mac 上说「这台 Mac」，Windows 与 Linux 上说「这台电脑」。
abstract final class Wording {
  static final bool _win = !Platform.isMacOS;

  /// 说到本机时的叫法，用作标题
  static String get thisDevice => Platform.isAndroid
      ? appL10n.mThisPhone
      : _win
      ? appL10n.thisPcTitle
      : appL10n.thisMacTitle;

  /// 用在句子中间。中日文里「Mac」后面紧跟汉字，文案里已带好空格
  static String get thisDeviceInText => Platform.isAndroid
      ? appL10n.mThisPhoneInText
      : _win
      ? appL10n.thisPcInText
      : appL10n.thisMacInText;

  /// 说到配对双方时的叫法，用在句子中间：Windows、Linux 与手机上对方可能是 Mac，也可能是另一台电脑
  static String get bothDevicesInText => _win ? appL10n.bothDevices : appL10n.bothMacs;
}

/// 用默认浏览器打开网址。
void openUrl(String url) {
  if (Platform.isWindows) {
    // explorer 把网址交给默认浏览器；不经 cmd /c start，免得网址里的 & 被当成命令分隔符
    Process.run('explorer.exe', [url]);
  } else if (Platform.isLinux) {
    Process.run('xdg-open', [url]);
  } else {
    Process.run('open', [url]);
  }
}

/// 用户的「下载」文件夹。Linux 上这个文件夹按系统语言命名（比如「下载」），以 XDG 的设置为准。
String downloadsDir() {
  final env = Platform.environment;
  if (Platform.isWindows) return '${env['USERPROFILE']}\\Downloads';
  final home = env['HOME'] ?? '';
  if (Platform.isLinux) {
    final config = env['XDG_CONFIG_HOME'] ?? '$home/.config';
    try {
      for (final line in File('$config/user-dirs.dirs').readAsLinesSync()) {
        final m = RegExp(r'^XDG_DOWNLOAD_DIR="(.+)"$').firstMatch(line.trim());
        if (m != null) return m.group(1)!.replaceFirst(r'$HOME', home);
      }
    } on FileSystemException {
      // 没有这个文件就用默认的
    }
  }
  return '$home/Downloads';
}

/// 在访达、资源管理器或文件管理器里显示这个文件。Linux 上的文件管理器各不相同，打开它所在的文件夹。
void revealFile(String path) {
  if (Platform.isWindows) {
    Process.run('explorer.exe', ['/select,', path]);
  } else if (Platform.isLinux) {
    Process.run('xdg-open', [File(path).parent.path]);
  } else {
    Process.run('open', ['-R', path]);
  }
}

/// 用系统默认程序打开本机文件。
/// Windows 走主窗口原生 ShellExecuteExW（无关联时自动回退「选择打开方式」）；macOS 用 open；Linux 用 xdg-open。
Future<bool> openFile(String path) async {
  if (path.isEmpty) return false;
  if (Platform.isWindows) {
    try {
      final ok = await _desktopChannel.invokeMethod<bool>('openFile', {'path': path});
      if (ok == true) return true;
    } on MissingPluginException {
      // 快捷窗口或测试环境兜底
    } on PlatformException {
      // 回退 explorer
    }
    final res = await Process.run('explorer.exe', [path]);
    return res.exitCode == 0;
  }
  if (Platform.isLinux) {
    final res = await Process.run('xdg-open', [path]);
    return res.exitCode == 0;
  }
  if (Platform.isMacOS) {
    final res = await Process.run('open', [path]);
    return res.exitCode == 0;
  }
  return false;
}

/// macOS 原生 Quick Look（空格快速查看）；其他平台回退系统默认程序打开。
Future<bool> quickLookFiles(List<String> paths, {int index = 0}) async {
  final valid = paths.where((p) => p.isNotEmpty).toList(growable: false);
  if (valid.isEmpty) return false;
  final clamped = index.clamp(0, valid.length - 1);
  if (Platform.isMacOS) {
    try {
      final ok = await _desktopChannel.invokeMethod<bool>('quickLook', {
        'paths': valid,
        'index': clamped,
      });
      if (ok == true) return true;
    } on MissingPluginException {
      // 兜底 openFile
    } on PlatformException {
      // 兜底 openFile
    }
  }
  return openFile(valid[clamped]);
}

/// 平台零依赖系统封面缩略图：Windows 走 IShellItemImageFactory（PDF/视频/Office）。
Future<String?> desktopFileThumbnail(String path, {int maxSize = 512}) async {
  if (!Platform.isWindows || path.isEmpty) return null;
  try {
    final got = await _desktopChannel.invokeMethod<String>('fileThumbnail', {
      'path': path,
      'maxSize': maxSize,
    });
    return (got != null && got.isNotEmpty) ? got : null;
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}

/// 跨端系统原生 PDF 单页渲染结果。
class PdfPageRenderResult {
  const PdfPageRenderResult({
    required this.path,
    required this.pageCount,
    required this.page,
    this.width = 0,
    this.height = 0,
  });

  final String path;
  final int pageCount;
  final int page;
  final int width;
  final int height;
}

final Map<String, int> _linuxPdfPageCountCache = {};

/// 跨端原生 PDF 页面渲染（0 MB 第三方引擎捆绑）：
/// - macOS：原生 PDFKit
/// - Android：原生 PdfRenderer
/// - Linux：系统预装 pdftoppm / pdfinfo
/// - Windows：若装有 pdftoppm 支持多页，否则走系统 Shell 高清首页渲染
/// 是否运行在快捷粘贴窗口进程（`--picker` / `PasteFerryPicker.app`）。
/// 快捷窗口是不抢焦点的轻量辅助进程，不注册主窗口的原生内联视图（WKWebView / QLPreviewView / 媒体纹理通道），
/// 预览组件据此自动走纯 Flutter 降级渲染，避免出现未注册 AppKitView 导致的空白框。
bool isPickerProcess = false;

Future<PdfPageRenderResult?> renderPdfPage(
  String path, {
  required int page,
  int maxSize = 1440,
}) async {
  if (path.isEmpty) return null;
  if (Platform.isAndroid) {
    try {
      final m = await Host.pdfPage(path, page: page, maxSize: maxSize);
      final outPath = m?['path'] as String?;
      if (outPath == null || outPath.isEmpty) return null;
      return PdfPageRenderResult(
        path: outPath,
        pageCount: (m?['pageCount'] as num?)?.toInt() ?? 1,
        page: (m?['page'] as num?)?.toInt() ?? page,
        width: (m?['width'] as num?)?.toInt() ?? 0,
        height: (m?['height'] as num?)?.toInt() ?? 0,
      );
    } on MissingPluginException {
      // 快捷窗口（PasteFerryPicker.app）未注册主窗口通道，退回系统缩略图保证 PDF 首页可预览
      if (page == 0) {
        final thumb = await desktopFileThumbnail(path, maxSize: maxSize);
        if (thumb != null) {
          return PdfPageRenderResult(path: thumb, pageCount: 1, page: 0);
        }
      }
      return null;
    } on PlatformException {
      return null;
    }
  }
  if (Platform.isMacOS) {
    try {
      final m = await _desktopChannel.invokeMapMethod<String, Object?>('pdfPage', {
        'path': path,
        'page': page,
        'maxSize': maxSize,
      });
      final outPath = m?['path'] as String?;
      if (outPath == null || outPath.isEmpty) return null;
      return PdfPageRenderResult(
        path: outPath,
        pageCount: (m?['pageCount'] as num?)?.toInt() ?? 1,
        page: (m?['page'] as num?)?.toInt() ?? page,
        width: (m?['width'] as num?)?.toInt() ?? 0,
        height: (m?['height'] as num?)?.toInt() ?? 0,
      );
    } on MissingPluginException {
      // 快捷窗口（PasteFerryPicker.app）未注册主窗口通道，退回系统缩略图保证 PDF 首页可预览
      if (page == 0) {
        final thumb = await desktopFileThumbnail(path, maxSize: maxSize);
        if (thumb != null) {
          return PdfPageRenderResult(path: thumb, pageCount: 1, page: 0);
        }
      }
      return null;
    } on PlatformException {
      return null;
    }
  }
  if (Platform.isLinux) {
    return _renderPdfWithPoppler(path, page: page, maxSize: maxSize);
  }
  if (Platform.isWindows) {
    final poppler = await _renderPdfWithPoppler(path, page: page, maxSize: maxSize);
    if (poppler != null) return poppler;
    if (page == 0) {
      final thumb = await desktopFileThumbnail(path, maxSize: maxSize);
      if (thumb != null) {
        return PdfPageRenderResult(path: thumb, pageCount: 1, page: 0);
      }
    }
    return null;
  }
  return null;
}

Future<PdfPageRenderResult?> _renderPdfWithPoppler(
  String path, {
  required int page,
  required int maxSize,
}) async {
  try {
    final f = File(path);
    if (!await f.exists()) return null;
    final stat = await f.stat();
    final cacheKey = '$path|${stat.size}|${stat.modified.millisecondsSinceEpoch}';
    var total = _linuxPdfPageCountCache[cacheKey];
    if (total == null) {
      final info = await Process.run('pdfinfo', [path]);
      if (info.exitCode == 0) {
        final match = RegExp(r'^Pages:\s+(\d+)', multiLine: true).firstMatch('${info.stdout}');
        if (match != null) {
          total = int.tryParse(match.group(1)!) ?? 1;
        }
      }
      total ??= 1;
      if (_linuxPdfPageCountCache.length > 64) _linuxPdfPageCountCache.clear();
      _linuxPdfPageCountCache[cacheKey] = total;
    }
    final clamped = page.clamp(0, total - 1);
    final dir = Directory('${Directory.systemTemp.path}${Platform.pathSeparator}PasteFerry-preview');
    await dir.create(recursive: true);
    final tag = '${cacheKey.hashCode.toUnsigned(32).toRadixString(16)}_p${clamped}_$maxSize';
    final prefix = '${dir.path}${Platform.pathSeparator}pdf_$tag';
    final outPath = '$prefix.png';
    if (!await File(outPath).exists()) {
      final res = await Process.run('pdftoppm', [
        '-png',
        '-singlefile',
        '-scale-to',
        '$maxSize',
        '-f',
        '${clamped + 1}',
        '-l',
        '${clamped + 1}',
        path,
        prefix,
      ]);
      if (res.exitCode != 0 || !await File(outPath).exists()) return null;
    }
    return PdfPageRenderResult(path: outPath, pageCount: total, page: clamped);
  } catch (_) {
    return null;
  }
}

/// 跨端系统原生硬件解码音视频播放器信息（macOS AVPlayer / Android MediaPlayer）。
class NativeMediaInfo {
  const NativeMediaInfo({
    required this.playerId,
    required this.durationMs,
    required this.width,
    required this.height,
    required this.hasVideo,
    required this.hasAudio,
    this.textureId,
    this.rotationQuarterTurns = 0,
  });

  final int playerId;
  final int? textureId;
  final int durationMs;
  final int width;
  final int height;
  final bool hasVideo;
  final bool hasAudio;
  final int rotationQuarterTurns;
}

class NativeMediaStatus {
  const NativeMediaStatus({
    required this.positionMs,
    required this.durationMs,
    required this.playing,
    required this.completed,
  });

  final int positionMs;
  final int durationMs;
  final bool playing;
  final bool completed;
}

bool get supportsNativeInlineMedia => !isPickerProcess && (Platform.isMacOS || Platform.isAndroid);

bool get supportsNativeInlineWebView => !isPickerProcess && (Platform.isMacOS || Platform.isAndroid);

bool get supportsNativeInlineQuickLook => !isPickerProcess && Platform.isMacOS;

Future<NativeMediaInfo?> nativeMediaOpen(String path) async {
  if (!supportsNativeInlineMedia || path.isEmpty) return null;
  try {
    final m = Platform.isAndroid
        ? await Host.mediaOpen(path)
        : await _desktopChannel.invokeMapMethod<String, Object?>('mediaOpen', {'path': path});
    if (m == null) return null;
    final pid = (m['playerId'] as num?)?.toInt();
    if (pid == null) return null;
    return NativeMediaInfo(
      playerId: pid,
      textureId: (m['textureId'] as num?)?.toInt(),
      durationMs: (m['durationMs'] as num?)?.toInt() ?? 0,
      width: (m['width'] as num?)?.toInt() ?? 0,
      height: (m['height'] as num?)?.toInt() ?? 0,
      hasVideo: m['hasVideo'] == true,
      hasAudio: m['hasAudio'] == true,
      rotationQuarterTurns: (m['rotationQuarterTurns'] as num?)?.toInt() ?? 0,
    );
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}

Future<void> nativeMediaPlay(int playerId) async {
  try {
    if (Platform.isAndroid) {
      await Host.mediaPlay(playerId);
    } else if (Platform.isMacOS) {
      await _desktopChannel.invokeMethod<void>('mediaPlay', {'playerId': playerId});
    }
  } on MissingPluginException {
    // 忽略测试环境
  } on PlatformException {
    // 忽略已销毁句柄
  }
}

Future<void> nativeMediaPause(int playerId) async {
  try {
    if (Platform.isAndroid) {
      await Host.mediaPause(playerId);
    } else if (Platform.isMacOS) {
      await _desktopChannel.invokeMethod<void>('mediaPause', {'playerId': playerId});
    }
  } on MissingPluginException {
    // 忽略
  } on PlatformException {
    // 忽略
  }
}

Future<void> nativeMediaSeek(int playerId, int positionMs) async {
  try {
    if (Platform.isAndroid) {
      await Host.mediaSeek(playerId, positionMs);
    } else if (Platform.isMacOS) {
      await _desktopChannel.invokeMethod<void>('mediaSeek', {
        'playerId': playerId,
        'positionMs': positionMs,
      });
    }
  } on MissingPluginException {
    // 忽略
  } on PlatformException {
    // 忽略
  }
}

Future<void> nativeMediaSetVolume(int playerId, double volume) async {
  try {
    if (Platform.isAndroid) {
      await Host.mediaSetVolume(playerId, volume);
    } else if (Platform.isMacOS) {
      await _desktopChannel.invokeMethod<void>('mediaSetVolume', {
        'playerId': playerId,
        'volume': volume,
      });
    }
  } on MissingPluginException {
    // 忽略
  } on PlatformException {
    // 忽略
  }
}

Future<NativeMediaStatus?> nativeMediaStatus(int playerId) async {
  try {
    final m = Platform.isAndroid
        ? await Host.mediaStatus(playerId)
        : Platform.isMacOS
            ? await _desktopChannel.invokeMapMethod<String, Object?>('mediaStatus', {'playerId': playerId})
            : null;
    if (m == null) return null;
    return NativeMediaStatus(
      positionMs: (m['positionMs'] as num?)?.toInt() ?? 0,
      durationMs: (m['durationMs'] as num?)?.toInt() ?? 0,
      playing: m['playing'] == true,
      completed: m['completed'] == true,
    );
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}

Future<void> nativeMediaDispose(int playerId) async {
  try {
    if (Platform.isAndroid) {
      await Host.mediaDispose(playerId);
    } else if (Platform.isMacOS) {
      await _desktopChannel.invokeMethod<void>('mediaDispose', {'playerId': playerId});
    }
  } on MissingPluginException {
    // 忽略
  } on PlatformException {
    // 忽略
  }
}

/// 隐藏主窗口或退到后台时，主动通知原生侧销毁视频解码器、WebView 与 QuickLook 视图释放内存。
Future<void> releaseNativePreviews() async {
  try {
    if (Platform.isAndroid) {
      await Host.releasePreviews();
    } else {
      await _desktopChannel.invokeMethod<void>('releasePreviews');
    }
  } on MissingPluginException {
    // 忽略测试环境
  } on PlatformException {
    // 忽略
  }
}
