import 'dart:io';

import 'package:pasteferry_ui/app_state.dart';
import 'package:pasteferry_ui/gen/pasteferry/v1/daemon.pb.dart';
import 'package:pasteferry_ui/main.dart';
import 'package:pasteferry_ui/widgets/record_viewer/record_preview_pane.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class PreviewState extends AppState {
  PreviewState(this.path, {ClipStatus status = ClipStatus.CLIP_STATUS_READY, List<ClipRecord>? records}) {
    debugSeed(
      status: Status(signalingConnected: true),
      config: Config(),
      self: Device(id: 'self'),
      records: records ??
          [
            ClipRecord(
              id: 'image',
              kind: ClipKind.CLIP_KIND_IMAGE,
              status: status,
              textPreview: '测试图片',
              originDeviceName: '测试电脑',
              imageCount: 1,
            ),
          ],
    );
  }
  String path;
  List<String> names = const [];
  int previewCalls = 0;
  int fetchCalls = 0;
  int clipboardCalls = 0;
  bool failPreview = false;
  bool failFetch = false;

  @override
  Future<ClipDetail> requestClipDetail(String clipId) async => ClipDetail();

  @override
  Future<ClipDetail> requestClipDetailPage(
    String clipId, {
    int textOffset = 0,
    int textLimit = 65536,
    bool includeHtml = false,
  }) async => ClipDetail();

  @override
  Future<PreviewFileResponse> requestPreviewFile(PreviewFileRequest req) async =>
      PreviewFileResponse(name: req.relativePath);

  @override
  Future<GetImagePreviewResponse> imagePreview(String clipId, {int index = 0}) async {
    previewCalls++;
    if (failPreview) throw StateError('图片已不在本机，可能已被清理');
    return GetImagePreviewResponse(
      path: path,
      count: names.isEmpty ? 1 : names.length,
      name: names.isEmpty ? '' : names[index],
    );
  }

  @override
  Future<void> applyToClipboard(String clipId) async {
    clipboardCalls++;
  }

  @override
  Future<void> fetchImagePreview(String clipId) async {
    fetchCalls++;
    if (failFetch) throw StateError('对方设备暂时离线');
    setStatus(ClipStatus.CLIP_STATUS_FETCHING);
  }

  void setStatus(ClipStatus status) => debugEvent(
    Event(clipUpdated: records.single.deepCopy()..status = status),
  );
}

/// 在窄窗口下点记录打开统一查看弹窗（测试 RecordViewerDialog 完整生命周期）。
Future<void> openPreviewDialog(WidgetTester tester, PreviewState state) async {
  tester.view.physicalSize = const Size(760, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(PasteFerryApp(state: state));
  await tester.pump();
  await tester.tap(find.textContaining('来自 测试电脑').first);
  await tester.pump(const Duration(milliseconds: 250));
  expect(find.byType(RecordViewerDialog), findsOneWidget);
}

Future<RawImage> decodedImage(WidgetTester tester) async {
  final finder = find.descendant(
    of: find.byKey(const ValueKey('image-preview-content')),
    matching: find.byType(RawImage),
  );
  for (var i = 0; i < 60; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    if (finder.evaluate().isNotEmpty) {
      final image = tester.widget<RawImage>(finder);
      if (image.image != null) return image;
    }
  }
  throw StateError('图片未成功解码');
}

void main() {
  testWidgets('点击图片记录可预览和关闭，不修改剪贴板', (tester) async {
    final state = PreviewState(
      File('test/fixtures/image-preview.png').absolute.path,
    );
    addTearDown(state.dispose);
    await openPreviewDialog(tester, state);
    final image = await decodedImage(tester);
    expect(image.image!.width, 16);
    expect(image.image!.height, 16);
    expect(image.fit, BoxFit.scaleDown);
    expect(state.clipboardCalls, 0);
    await tester.tap(find.byTooltip('关闭预览'));
    await tester.pumpAndSettle();
    expect(find.byType(RecordViewerDialog), findsNothing);
    expect(state.clipboardCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('收藏页里点收藏的图片能预览，不提示已被删除', (tester) async {
    final state = PreviewState(File('test/fixtures/image-preview.png').absolute.path, records: []);
    addTearDown(state.dispose);
    state.debugSeed(
      status: Status(signalingConnected: true),
      config: Config(),
      self: Device(id: 'self'),
      favorites: [
        ClipRecord(
          id: 'fav-image',
          kind: ClipKind.CLIP_KIND_IMAGE,
          status: ClipStatus.CLIP_STATUS_READY,
          originDeviceName: '测试电脑',
          imageCount: 1,
          favorite: true,
        ),
      ],
    );
    tester.view.physicalSize = const Size(760, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(PasteFerryApp(state: state));
    await tester.pump();
    await tester.tap(find.text('收藏').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('来自 测试电脑').first);
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byType(RecordViewerDialog), findsOneWidget);
    expect(find.text('这条图片记录已被删除'), findsNothing);
    final image = await decodedImage(tester);
    expect(image.image!.width, 16);
  });

  testWidgets('复制的几张图片文件点开后可以左右翻看', (tester) async {
    final state = PreviewState(
      File('test/fixtures/image-preview.png').absolute.path,
      records: [
        ClipRecord(
          id: 'photos',
          kind: ClipKind.CLIP_KIND_FILE,
          status: ClipStatus.CLIP_STATUS_READY,
          originDeviceName: '测试电脑',
          items: [ClipItem(name: 'a.heic'), ClipItem(name: 'b.jpg')],
          imageCount: 2,
        ),
      ],
    )..names = ['a.heic', 'b.jpg'];
    addTearDown(state.dispose);
    await openPreviewDialog(tester, state);
    await decodedImage(tester);
    expect(find.text('a.heic'), findsWidgets);
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.tap(find.byTooltip('下一张'));
    await tester.pump();
    await decodedImage(tester);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('b.jpg'), findsWidgets);
    expect(state.clipboardCalls, 0);
  });

  testWidgets('远端图片明确下载，进度结束后自动显示预览', (tester) async {
    final state = PreviewState(
      File('test/fixtures/image-preview.png').absolute.path,
      status: ClipStatus.CLIP_STATUS_REMOTE_ONLY,
    );
    addTearDown(state.dispose);
    await openPreviewDialog(tester, state);
    expect(find.text('图片尚未下载到这台电脑'), findsOneWidget);
    expect(state.previewCalls, 0);
    await tester.tap(find.text('下载并预览'));
    await tester.pump();
    expect(find.text('正在下载图片…'), findsOneWidget);
    expect(state.fetchCalls, 1);
    state.setStatus(ClipStatus.CLIP_STATUS_READY);
    await tester.pump();
    await decodedImage(tester);
    expect(state.clipboardCalls, 0);
  });

  testWidgets('下载失败显示原因并允许重试', (tester) async {
    final state = PreviewState('', status: ClipStatus.CLIP_STATUS_REMOTE_ONLY)
      ..failFetch = true;
    addTearDown(state.dispose);
    await openPreviewDialog(tester, state);
    await tester.tap(find.text('下载并预览'));
    await tester.pumpAndSettle();
    expect(find.text('对方设备暂时离线'), findsOneWidget);
    expect(find.text('下载并预览'), findsOneWidget);
    expect(state.previewCalls, 0);
  });

  testWidgets('图片过期或记录被删除时不再读取本地文件', (tester) async {
    final state = PreviewState('', status: ClipStatus.CLIP_STATUS_EXPIRED);
    addTearDown(state.dispose);
    await openPreviewDialog(tester, state);
    expect(find.text('图片已过期，无法预览'), findsOneWidget);
    state.debugEvent(Event(clipRemoved: 'image'));
    await tester.pumpAndSettle();
    expect(find.text('这条图片记录已被删除'), findsOneWidget);
    expect(state.previewCalls, 0);
  });

  testWidgets('读取接口失败可重试，预览期间记录过期立即隐藏图片', (tester) async {
    final state = PreviewState(
      File('test/fixtures/image-preview.png').absolute.path,
    )..failPreview = true;
    addTearDown(state.dispose);
    await openPreviewDialog(tester, state);
    await tester.pumpAndSettle();
    expect(find.text('图片已不在本机，可能已被清理'), findsOneWidget);
    state.failPreview = false;
    await tester.tap(find.text('重试'));
    await tester.pump();
    await decodedImage(tester);
    state.setStatus(ClipStatus.CLIP_STATUS_EXPIRED);
    await tester.pumpAndSettle();
    expect(find.text('图片已过期，无法预览'), findsOneWidget);
    expect(find.byKey(const ValueKey('image-preview-content')), findsNothing);
    expect(state.clipboardCalls, 0);
  });

  for (final corrupt in [false, true]) {
    testWidgets('文件${corrupt ? "损坏" : "被清理"}时显示提示', (tester) async {
      final dir = Directory.systemTemp.createTempSync('pasteferry-preview-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/invalid.png');
      if (corrupt) file.writeAsStringSync('not an image');
      final state = PreviewState(file.path);
      addTearDown(state.dispose);
      await openPreviewDialog(tester, state);
      for (
        var i = 0;
        i < 60 && find.text('无法读取图片，文件可能已被清理或损坏').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      expect(find.text('无法读取图片，文件可能已被清理或损坏'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('窄窗口点任意记录（图片或文件）都打开统一查看弹窗，悬停显示放入剪贴板', (tester) async {
    tester.view.physicalSize = const Size(760, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final state = PreviewState(
      File('test/fixtures/image-preview.png').absolute.path,
      records: [
        ClipRecord(
          id: 'image',
          kind: ClipKind.CLIP_KIND_IMAGE,
          status: ClipStatus.CLIP_STATUS_READY,
          originDeviceName: '测试电脑',
          imageCount: 1,
        ),
        ClipRecord(
          id: 'notes',
          kind: ClipKind.CLIP_KIND_FILE,
          status: ClipStatus.CLIP_STATUS_READY,
          originDeviceName: '另一台',
          items: [ClipItem(name: 'notes.txt')],
        ),
      ],
    );
    addTearDown(state.dispose);
    await tester.pumpWidget(PasteFerryApp(state: state));
    await tester.pump();

    expect(find.text('放入剪贴板').hitTestable(), findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.textContaining('来自 测试电脑')));
    await tester.pump();
    expect(find.text('放入剪贴板').hitTestable(), findsOneWidget);

    await tester.tap(find.text('notes.txt'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(RecordViewerDialog), findsOneWidget);
    await tester.tap(find.byTooltip('关闭预览'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('来自 测试电脑'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(RecordViewerDialog), findsOneWidget);
  });
}
