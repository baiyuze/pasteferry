import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme.dart';

/// 适合代码、JSON、HTML 源码的跨平台等宽字体。
String monospaceFamily(BuildContext context) {
  if (context.shape.pixel) return 'FusionPixelMono';
  if (Platform.isMacOS) return 'Menlo';
  if (Platform.isWindows) return 'Cascadia Mono';
  return 'monospace';
}

List<String> monospaceFallbacks(BuildContext context) {
  if (context.shape.pixel) return const ['FusionPixel'];
  if (Platform.isWindows) return const ['Consolas', 'Microsoft YaHei UI'];
  if (Platform.isMacOS) return const ['SF Mono', 'PingFang SC'];
  return const ['DejaVu Sans Mono', 'Noto Sans Mono CJK SC'];
}

/// 纯本地解析的单个颜色值（#RGB / #RGBA / #RRGGBB / #RRGGBBAA / rgb() / rgba() / hsl()）。
class ParsedColor {
  const ParsedColor(this.color);

  final Color color;

  int get r => (color.r * 255).round().clamp(0, 255);
  int get g => (color.g * 255).round().clamp(0, 255);
  int get b => (color.b * 255).round().clamp(0, 255);
  double get a => color.a;

  String get hex {
    String h(int v) => v.toRadixString(16).toUpperCase().padLeft(2, '0');
    final alpha = (a * 255).round().clamp(0, 255);
    return alpha == 255 ? '#${h(r)}${h(g)}${h(b)}' : '#${h(r)}${h(g)}${h(b)}${h(alpha)}';
  }

  String get rgb {
    if ((a * 100).round() == 100) return 'rgb($r, $g, $b)';
    return 'rgba($r, $g, $b, ${a.toStringAsFixed(2)})';
  }

  String get hsl {
    final c = HSLColor.fromColor(color);
    final h = c.hue.round();
    final s = (c.saturation * 100).round();
    final l = (c.lightness * 100).round();
    if ((a * 100).round() == 100) return 'hsl($h, $s%, $l%)';
    return 'hsla($h, $s%, $l%, ${a.toStringAsFixed(2)})';
  }

  static final _hexRe = RegExp(r'^#([0-9a-fA-F]{3}|[0-9a-fA-F]{4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$');
  static final _rgbRe = RegExp(
    r'^rgba?\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})(?:\s*,\s*(0|1|0?\.\d+))?\s*\)$',
    caseSensitive: false,
  );
  static final _hslRe = RegExp(
    r'^hsla?\(\s*(\d{1,3}(?:\.\d+)?)\s*,\s*(\d{1,3}(?:\.\d+)?)%\s*,\s*(\d{1,3}(?:\.\d+)?)%(?:\s*,\s*(0|1|0?\.\d+))?\s*\)$',
    caseSensitive: false,
  );

  static ParsedColor? tryParse(String raw) {
    final s = raw.trim();
    if (s.isEmpty || s.length > 48 || s.contains('\n')) return null;

    final hexMatch = _hexRe.firstMatch(s);
    if (hexMatch != null) {
      final h = hexMatch.group(1)!;
      if (h.length == 3 || h.length == 4) {
        final r = int.parse(h[0] * 2, radix: 16);
        final g = int.parse(h[1] * 2, radix: 16);
        final b = int.parse(h[2] * 2, radix: 16);
        final a = h.length == 4 ? int.parse(h[3] * 2, radix: 16) : 255;
        return ParsedColor(Color.fromARGB(a, r, g, b));
      }
      final r = int.parse(h.substring(0, 2), radix: 16);
      final g = int.parse(h.substring(2, 4), radix: 16);
      final b = int.parse(h.substring(4, 6), radix: 16);
      final a = h.length == 8 ? int.parse(h.substring(6, 8), radix: 16) : 255;
      return ParsedColor(Color.fromARGB(a, r, g, b));
    }

    final rgbMatch = _rgbRe.firstMatch(s);
    if (rgbMatch != null) {
      final r = int.parse(rgbMatch.group(1)!);
      final g = int.parse(rgbMatch.group(2)!);
      final b = int.parse(rgbMatch.group(3)!);
      if (r > 255 || g > 255 || b > 255) return null;
      final a = rgbMatch.group(4) == null ? 1.0 : double.parse(rgbMatch.group(4)!);
      return ParsedColor(Color.fromRGBO(r, g, b, a.clamp(0.0, 1.0)));
    }

    final hslMatch = _hslRe.firstMatch(s);
    if (hslMatch != null) {
      final h = double.parse(hslMatch.group(1)!) % 360;
      final sat = double.parse(hslMatch.group(2)!) / 100.0;
      final lit = double.parse(hslMatch.group(3)!) / 100.0;
      if (sat > 1.0 || lit > 1.0) return null;
      final a = hslMatch.group(4) == null ? 1.0 : double.parse(hslMatch.group(4)!);
      return ParsedColor(HSLColor.fromAHSL(a.clamp(0.0, 1.0), h, sat, lit).toColor());
    }
    return null;
  }
}

/// 纯本地解析的 JSON（不超 128 KB 且以 { 或 [ 开头才尝试解码，避免卡顿）。
String? tryFormatJson(String raw) {
  final s = raw.trim();
  if (s.length < 2 || s.length > 128 * 1024) return null;
  final first = s.codeUnitAt(0);
  if (first != 0x7b && first != 0x5b) return null; // '{' or '['
  try {
    final decoded = jsonDecode(s);
    if (decoded is Map || decoded is List) {
      return const JsonEncoder.withIndent('  ').convert(decoded);
    }
  } catch (_) {}
  return null;
}

/// 纯本地解析的 URL 结构（零外网请求）。
class ParsedUrl {
  const ParsedUrl({
    required this.uri,
    required this.host,
    required this.path,
    required this.params,
  });

  final Uri uri;
  final String host;
  final String path;
  final List<(String, String)> params;

  static ParsedUrl? tryParse(String raw) {
    final s = raw.trim();
    if (s.isEmpty || s.contains('\n')) return null;
    final uri = Uri.tryParse(s);
    if (uri == null || !uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https') || uri.host.isEmpty) {
      return null;
    }
    final params = <(String, String)>[];
    uri.queryParametersAll.forEach((k, values) {
      for (final v in values) {
        params.add((k, v));
      }
    });
    return ParsedUrl(
      uri: uri,
      host: uri.hasPort ? '${uri.host}:${uri.port}' : uri.host,
      path: uri.path.isEmpty ? '/' : uri.path,
      params: params,
    );
  }
}

/// 启发式判断文本是否像代码/命令片段，用于默认开启等宽字体。
bool looksLikeCode(String text) {
  final s = text.trim();
  if (s.isEmpty || s.length > 100 * 1024) return false;
  final lines = s.split('\n');
  if (lines.length == 1) {
    return RegExp(r'^(git|docker|kubectl|npm|pnpm|yarn|cargo|go|flutter|python3?|curl|ssh|sudo|brew|apt|pip)\s+').hasMatch(s);
  }
  var score = 0;
  final sample = lines.take(math.min(lines.length, 30));
  for (final l in sample) {
    final t = l.trim();
    if (t.endsWith('{') || t.endsWith(';') || t == '}' || t == '};') score += 2;
    if (RegExp(r'^(func |def |class |import |package |const |let |var |final |return |SELECT |CREATE |FROM |#include )').hasMatch(t)) {
      score += 2;
    }
    if (l.startsWith('  ') || l.startsWith('\t')) score += 1;
  }
  return score >= 4;
}
