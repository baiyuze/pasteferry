import 'package:flutter/services.dart';

/// Android 宿主（Kotlin，`android/app/src/main/kotlin/com/pasteferry/app/MainActivity.kt`）提供的几件事。
/// 记录、发送、配对、设置都经 gRPC 直接和 Go 核心说，这里只有 Go 核心做不了的：
/// 启停核心、后台保持连接、保存到相册与「下载」、系统分享、通知与电池优化的权限。
abstract final class Host {
  static const _channel = MethodChannel('pasteferry/host');

  /// 启动 Go 核心（已在运行时什么也不做），返回它的数据目录：daemon.json 就在里面
  static Future<String> start() async {
    final got = await _channel.invokeMapMethod<String, Object?>('start');
    return got!['dataDir']! as String;
  }

  static Future<bool> keepAlive() async => await _channel.invokeMethod<bool>('keepAlive') ?? true;

  static Future<void> setKeepAlive(bool on) => _channel.invokeMethod('setKeepAlive', on);

  /// 图片存进相册，其他文件存进「下载/PasteFerry」。返回存下的文件数
  static Future<int> save(List<String> paths) async =>
      await _channel.invokeMethod<int>('save', {'paths': paths}) ?? 0;

  static Future<void> share(List<String> paths) => _channel.invokeMethod('share', {'paths': paths});

  /// granted、denied（还能请求）或 blocked（只能去系统设置里打开）
  static Future<String> notifications() async =>
      await _channel.invokeMethod<String>('notifications') ?? 'denied';

  static Future<String> requestNotifications() async =>
      await _channel.invokeMethod<String>('requestNotifications') ?? 'denied';

  /// 不受电池优化限制
  static Future<bool> batteryUnrestricted() async =>
      await _channel.invokeMethod<bool>('batteryUnrestricted') ?? false;

  static Future<void> requestBatteryUnrestricted() => _channel.invokeMethod('requestBatteryUnrestricted');

  /// 用系统浏览器打开链接（检查更新时下载 APK）
  static Future<bool> openUrl(String url) async =>
      await _channel.invokeMethod<bool>('openUrl', {'url': url}) ?? false;

  /// 用系统其他 App 打开文件（Intent.ACTION_VIEW + FileProvider）。
  /// 找不到可打开的应用时抛 PlatformException(code: 'no_app')。
  static Future<bool> openFile(String path) async =>
      await _channel.invokeMethod<bool>('openFile', {'path': path}) ?? false;

  /// 系统原生缩略图（PDF 首页 / 视频封面），返回 {'path': ..., 'pageCount'?: ...} 或 null。
  static Future<Map<String, Object?>?> fileThumbnail(String path, {int maxSize = 512}) async {
    final got = await _channel.invokeMapMethod<String, Object?>('fileThumbnail', {
      'path': path,
      'maxSize': maxSize,
    });
    return got;
  }

  /// Android PdfRenderer 渲染指定页，返回 {'path': ..., 'pageCount': ..., 'page': ...} 或 null。
  static Future<Map<String, Object?>?> pdfPage(String path, {required int page, int maxSize = 1280}) async {
    final got = await _channel.invokeMapMethod<String, Object?>('pdfPage', {
      'path': path,
      'page': page,
      'maxSize': maxSize,
    });
    return got;
  }

  static Future<Map<String, Object?>?> mediaOpen(String path) =>
      _channel.invokeMapMethod<String, Object?>('mediaOpen', {'path': path});

  static Future<void> mediaPlay(int playerId) =>
      _channel.invokeMethod<void>('mediaPlay', {'playerId': playerId});

  static Future<void> mediaPause(int playerId) =>
      _channel.invokeMethod<void>('mediaPause', {'playerId': playerId});

  static Future<void> mediaSeek(int playerId, int positionMs) =>
      _channel.invokeMethod<void>('mediaSeek', {'playerId': playerId, 'positionMs': positionMs});

  static Future<void> mediaSetVolume(int playerId, double volume) =>
      _channel.invokeMethod<void>('mediaSetVolume', {'playerId': playerId, 'volume': volume});

  static Future<Map<String, Object?>?> mediaStatus(int playerId) =>
      _channel.invokeMapMethod<String, Object?>('mediaStatus', {'playerId': playerId});

  static Future<void> mediaDispose(int playerId) =>
      _channel.invokeMethod<void>('mediaDispose', {'playerId': playerId});

  static Future<void> releasePreviews() => _channel.invokeMethod<void>('releasePreviews');

  /// 当前网络是 Wi-Fi 或有线网
  static Future<bool> onLan() async => await _channel.invokeMethod<bool>('onLan') ?? true;

  /// 系统照片多选器 / 文档多选器。文件在后台导入缓存后才返回。
  static Future<List<PickedFile>> pickFiles({required bool photos}) async {
    final files = await _channel.invokeListMethod<Object?>('pickFiles', {'photos': photos}) ?? [];
    return [for (final file in files) PickedFile.fromMap(file! as Map)];
  }
}

class PickedFile {
  PickedFile.fromMap(Map file)
      : path = file['path'] as String,
        name = file['name'] as String,
        size = file['size'] as int,
        id = file['id'] as String;

  final String path;
  final String name;
  final int size;
  final String id;
}
