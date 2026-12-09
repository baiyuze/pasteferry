import 'dart:convert';
import 'dart:io';

/// 检查更新（手机上）。
///
/// 更新清单固定在 pasteferry.cc 与 Gitee 两个地址，里面只有「最新版本号」；
/// 安装包文件名不带版本号，所以下载地址也是固定的，直接打开浏览器下载即可。
/// 不依赖桌面端那套按平台解析安装包的逻辑。
class UpdateCheck {
  static const manifestUrls = [
    'https://pasteferry.cc/updates/latest.json',
    'https://gitee.com/baiyuze/pasteferry/raw/main/updates/latest.json',
  ];

  static const betaManifestUrls = [
    'https://pasteferry.cc/updates/beta.json',
    'https://gitee.com/baiyuze/pasteferry/raw/main/updates/beta.json',
  ];

  /// 正式版安装包地址：文件名固定，永远指向最新版
  static const apkUrl =
      'https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-android-arm64.apk';

  /// 指定版本（如测试版）的 APK 下载地址。
  static String apkUrlForVersion(String version) {
    if (version.contains('-')) {
      return 'https://github.com/baiyuze/pasteferry/releases/download/v$version/PasteFerry-android-arm64.apk';
    }
    return apkUrl;
  }

  /// 返回最新正式版版本号；全都取不到时返回 null
  static Future<String?> latest() => _firstOf(manifestUrls);

  /// 返回最新测试版版本号；尚未发布或取不到时返回 null
  static Future<String?> latestBeta() => _firstOf(betaManifestUrls);

  static Future<String?> _firstOf(List<String> urls) async {
    for (final url in urls) {
      final v = await _read(url);
      if (v != null) return v;
    }
    return null;
  }

  static Future<String?> _read(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(Uri.parse(url));
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join();
      final json = jsonDecode(body);
      final latest = json is Map ? json['latest'] : null;
      return latest is String && latest.isNotEmpty ? latest : null;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// a 是否比 b 新（遵循 SemVer，预发布号比同号正式版旧，beta.10 > beta.2）。
  static bool isNewer(String a, String b) => compare(a, b) > 0;

  static int compare(String a, String b) {
    (List<int>, String) parse(String s) {
      final clean = s.trim().replaceFirst(RegExp(r'^v'), '');
      final dash = clean.indexOf('-');
      final coreStr = dash >= 0 ? clean.substring(0, dash) : clean;
      final pre = dash >= 0 ? clean.substring(dash + 1) : '';
      final nums = coreStr
          .split('.')
          .map((x) => int.tryParse(x) ?? 0)
          .toList();
      while (nums.length < 3) {
        nums.add(0);
      }
      return (nums, pre);
    }

    final (xa, preA) = parse(a);
    final (xb, preB) = parse(b);
    for (var i = 0; i < 3; i++) {
      if (xa[i] != xb[i]) return xa[i].compareTo(xb[i]);
    }
    if (preA == preB) return 0;
    if (preA.isEmpty) return 1;
    if (preB.isEmpty) return -1;
    final pa = preA.split('.'), pb = preB.split('.');
    final n = pa.length < pb.length ? pa.length : pb.length;
    for (var i = 0; i < n; i++) {
      if (pa[i] == pb[i]) continue;
      final na = int.tryParse(pa[i]), nb = int.tryParse(pb[i]);
      if (na != null && nb != null) return na.compareTo(nb);
      if (na != null) return -1;
      if (nb != null) return 1;
      return pa[i].compareTo(pb[i]);
    }
    return pa.length.compareTo(pb.length);
  }
}
