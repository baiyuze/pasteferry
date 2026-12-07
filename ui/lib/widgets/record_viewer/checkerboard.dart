import 'dart:io';

import 'package:flutter/material.dart';

import '../../gen/pasteferry/v1/daemon.pb.dart';
import '../../records.dart';
import '../../theme.dart';
import '../record_hover.dart';

/// 透明图片预览的棋盘格底纹（纯 CustomPainter 绘制，零资源包体增量）。
class Checkerboard extends StatelessWidget {
  const Checkerboard({
    super.key,
    required this.child,
    this.squareSize = 10,
    this.enabled = true,
    this.darkBackdrop = false,
  });

  final Widget child;
  final double squareSize;
  final bool enabled;
  final bool darkBackdrop;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final dark = darkBackdrop || Theme.of(context).brightness == Brightness.dark;
    final a = dark ? const Color(0xFF1F2227) : const Color(0xFFF3F4F6);
    final b = dark ? const Color(0xFF2B2F36) : const Color(0xFFE3E6EB);
    return CustomPaint(
      painter: _CheckerPainter(a: a, b: b, size: squareSize),
      child: child,
    );
  }
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter({required this.a, required this.b, required this.size});

  final Color a;
  final Color b;
  final double size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final paintA = Paint()..color = a;
    final paintB = Paint()..color = b;
    canvas.drawRect(Offset.zero & canvasSize, paintA);
    final cols = (canvasSize.width / size).ceil();
    final rows = (canvasSize.height / size).ceil();
    for (var y = 0; y < rows; y++) {
      for (var x = (y.isEven ? 0 : 1); x < cols; x += 2) {
        canvas.drawRect(Rect.fromLTWH(x * size, y * size, size, size), paintB);
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter old) =>
      old.a != a || old.b != b || old.size != size;
}

/// 跨端列表缩略图缓存（LRU 上限 120 条，避免长时间滚动内存增长）。
class RecordThumbCache {
  static const _maxEntries = 120;
  static final _paths = <String, Future<String?>>{};

  static Future<String?> load(RecordDetails details, String clipId) {
    final existing = _paths.remove(clipId);
    if (existing != null) {
      _paths[clipId] = existing;
      return existing;
    }
    final fut = Future<GetImagePreviewResponse>.sync(() => details.imagePreview(clipId))
        .then<String?>((r) {
          if (r.path.isNotEmpty && File(r.path).existsSync()) return r.path;
          return null;
        })
        .catchError((Object _) {
          _paths.remove(clipId);
          return null;
        });
    _paths[clipId] = fut;
    while (_paths.length > _maxEntries) {
      _paths.remove(_paths.keys.first);
    }
    return fut;
  }

  static void evict(String clipId) => _paths.remove(clipId);
}

/// 桌面与移动端共用的行首图标 / 缩略图组件：就绪图片显示圆角缩略图，其余显示类型图标。
class RecordLeadingThumb extends StatelessWidget {
  const RecordLeadingThumb({
    super.key,
    required this.record,
    required this.details,
    this.size = 32,
    this.iconSize = 18,
  });

  final ClipRecord record;
  final RecordDetails details;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final r = record;
    final showImg = r.status == ClipStatus.CLIP_STATUS_READY &&
        r.imageCount > 0 &&
        (r.kind == ClipKind.CLIP_KIND_IMAGE || r.items.length == 1);
    final fallback = Icon(kindIcon(r), size: iconSize, color: p.textDim);
    if (!showImg) {
      return SizedBox.square(dimension: size, child: Center(child: fallback));
    }
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.shape.scaled(5)),
        child: FutureBuilder<String?>(
          future: RecordThumbCache.load(details, r.id),
          builder: (context, snap) {
            final path = snap.data;
            if (path == null) return Center(child: fallback);
            return Image.file(
              File(path),
              fit: BoxFit.cover,
              cacheWidth: (size * 3).round(),
              errorBuilder: (_, _, _) => Center(child: fallback),
            );
          },
        ),
      ),
    );
  }
}
