import 'package:fixnum/fixnum.dart' show Int64;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pasteferry_ui/app_state.dart';
import 'package:pasteferry_ui/gen/pasteferry/v1/daemon.pb.dart';
import 'package:pasteferry_ui/main.dart';
import 'package:pasteferry_ui/mobile/mobile_app.dart';
import 'package:pasteferry_ui/mobile/record_detail_page.dart';
import 'package:pasteferry_ui/widgets/record_viewer/code_viewer.dart';
import 'package:pasteferry_ui/widgets/record_viewer/html_viewer.dart';
import 'package:pasteferry_ui/widgets/record_viewer/record_preview_pane.dart';
import 'package:pasteferry_ui/widgets/record_viewer/smart_text.dart';

class _PreviewTestState extends AppState {
  _PreviewTestState(List<ClipRecord> initial) {
    debugSeed(
      self: Device(id: 'self', name: 'Test Mac', platform: 'darwin'),
      status: Status(version: '2.15.0', deviceId: 'self', deviceName: 'Test Mac'),
      config: Config(deviceName: 'Test Mac', historyTtlSeconds: Int64(86400)),
      records: initial,
    );
  }

  final Map<String, ClipDetail> details = {};
  final Map<String, PreviewFileResponse> filePreviews = {};

  @override
  Future<ClipDetail> requestClipDetail(String clipId) async =>
      details[clipId] ?? ClipDetail(text: recordById(clipId)?.textPreview ?? '');

  @override
  Future<ClipDetail> requestClipDetailPage(
    String clipId, {
    int textOffset = 0,
    int textLimit = 65536,
    bool includeHtml = false,
  }) async => details[clipId] ?? ClipDetail(text: recordById(clipId)?.textPreview ?? '');

  @override
  Future<PreviewFileResponse> requestPreviewFile(PreviewFileRequest req) async =>
      filePreviews[req.relativePath] ?? PreviewFileResponse(name: req.relativePath);
}

void main() {
  test('smart_text parses color, json, url, and code locally', () {
    final c = ParsedColor.tryParse('#2563EB');
    expect(c, isNotNull);
    expect(c!.hex, '#2563EB');
    expect(c.rgb, 'rgb(37, 99, 235)');

    final formatted = tryFormatJson('{"a":1,"b":[2,3]}');
    expect(formatted, isNotNull);
    expect(formatted, contains('\n'));

    final u = ParsedUrl.tryParse('https://pasteferry.cc/download?os=win&arch=x64');
    expect(u, isNotNull);
    expect(u!.host, 'pasteferry.cc');
    expect(u.path, '/download');
    expect(u.params.length, 2);

    expect(looksLikeCode('docker compose up -d'), isTrue);
  });

  testWidgets('Desktop HistoryPage shows split preview pane on wide window and dialog on narrow window', (tester) async {
    final now = Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000);
    final rec = ClipRecord(
      id: 'txt-1',
      kind: ClipKind.CLIP_KIND_TEXT,
      status: ClipStatus.CLIP_STATUS_READY,
      outgoing: true,
      textPreview: '#2563EB',
      createdAtUnix: now,
    );
    final state = _PreviewTestState([rec])
      ..details['txt-1'] = ClipDetail(text: '#2563EB', textLength: 7, lineCount: 1);

    // 1. Wide window: Master-Detail split pane visible automatically
    tester.view.physicalSize = const Size(1200, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(PasteFerryApp(state: state));
    await tester.pumpAndSettle();

    expect(find.byType(RecordPreviewPane), findsOneWidget);
    expect(find.text('rgb(37, 99, 235)'), findsOneWidget);

    // 2. Narrow window: split pane collapses; tapping row opens RecordViewerDialog
    tester.view.physicalSize = const Size(760, 560);
    await tester.pumpAndSettle();
    expect(find.byType(RecordPreviewPane), findsNothing);

    await tester.tap(find.text('#2563EB').first);
    await tester.pumpAndSettle();
    expect(find.byType(RecordViewerDialog), findsOneWidget);
    expect(find.text('rgb(37, 99, 235)'), findsOneWidget);
  });

  testWidgets('Android RecordsTab opens RecordDetailPage with full text and actions', (tester) async {
    final now = Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000);
    final rec = ClipRecord(
      id: 'link-1',
      kind: ClipKind.CLIP_KIND_TEXT,
      status: ClipStatus.CLIP_STATUS_READY,
      isLink: true,
      originDeviceName: 'MacBook Pro',
      textPreview: 'https://github.com/baiyuze/pasteferry',
      createdAtUnix: now,
    );
    final state = _PreviewTestState([rec])
      ..details['link-1'] = ClipDetail(
        text: 'https://github.com/baiyuze/pasteferry?tab=readme',
        textLength: 48,
        lineCount: 1,
      );

    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MobileApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('https://github.com/baiyuze/pasteferry'));
    await tester.pumpAndSettle();

    expect(find.byType(RecordDetailPage), findsOneWidget);
    expect(find.text('github.com'), findsOneWidget);
  });

  test('HTML detection requires a .html or .htm filename', () {
    expect(isHtmlFileName('index.html'), isTrue);
    expect(isHtmlFileName('PAGE.HTM'), isTrue);
    expect(isHtmlFileName('pom.xml'), isFalse);
    expect(isHtmlFileName('notes.txt'), isFalse);
    expect(isHtmlFileName(null), isFalse);

    // Copied text without a .html/.htm filename is never labeled HTML.
    expect(
      detectCodeLanguage(content: '<?xml version="1.0"?><root><item>1</item></root>'),
      ('xml', 'XML'),
    );
    expect(
      detectCodeLanguage(content: '<!doctype html><html><body>hi</body></html>'),
      ('xml', 'XML'),
    );

    // Files ending with .html/.htm are labeled HTML; .xml files are labeled XML.
    expect(
      detectCodeLanguage(fileName: 'report.html', content: '<html></html>'),
      ('xml', 'HTML'),
    );
    expect(
      detectCodeLanguage(fileName: 'report.htm', content: '<html></html>'),
      ('xml', 'HTML'),
    );
    expect(
      detectCodeLanguage(fileName: 'config.xml', content: '<config/>'),
      ('xml', 'XML'),
    );
  });

  testWidgets('Copied CLIP_KIND_HTML formatted XML is not treated as HTML preview', (tester) async {
    final now = Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000);
    const xmlText = '<?xml version="1.0"?>\n<project>\n  <name>PasteFerry</name>\n</project>';
    final rec = ClipRecord(
      id: 'xml-1',
      kind: ClipKind.CLIP_KIND_HTML,
      status: ClipStatus.CLIP_STATUS_READY,
      outgoing: true,
      textPreview: xmlText,
      createdAtUnix: now,
    );
    final state = _PreviewTestState([rec])
      ..details['xml-1'] = ClipDetail(
        text: xmlText,
        html: '<style>pre{color:red}</style><pre>&lt;?xml version="1.0"?&gt;&lt;project/&gt;</pre>',
        textLength: xmlText.length,
        lineCount: 4,
      );

    tester.view.physicalSize = const Size(1200, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(PasteFerryApp(state: state));
    await tester.pumpAndSettle();

    expect(find.byType(RecordPreviewPane), findsOneWidget);
    expect(find.byType(HtmlDualPreview), findsNothing);
    expect(find.text('HTML'), findsNothing);
  });

  testWidgets('File preview uses HtmlDualPreview only for .html/.htm files and CodeEditorPreview for .xml files',
      (tester) async {
    final now = Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000);
    final xmlRec = ClipRecord(
      id: 'file-xml',
      kind: ClipKind.CLIP_KIND_FILE,
      status: ClipStatus.CLIP_STATUS_READY,
      outgoing: true,
      items: [ClipItem(name: 'pom.xml')],
      createdAtUnix: now,
    );
    final htmlRec = ClipRecord(
      id: 'file-html',
      kind: ClipKind.CLIP_KIND_FILE,
      status: ClipStatus.CLIP_STATUS_READY,
      outgoing: true,
      items: [ClipItem(name: 'index.htm')],
      createdAtUnix: now - 10,
    );
    final state = _PreviewTestState([xmlRec, htmlRec])
      ..details['file-xml'] = ClipDetail(
        files: [
          LocalFileEntry(
            name: 'pom.xml',
            relativePath: 'pom.xml',
            previewKind: FilePreviewKind.FILE_PREVIEW_KIND_TEXT,
          ),
        ],
      )
      ..details['file-html'] = ClipDetail(
        files: [
          LocalFileEntry(
            name: 'index.htm',
            relativePath: 'index.htm',
            previewKind: FilePreviewKind.FILE_PREVIEW_KIND_TEXT,
          ),
        ],
      )
      ..filePreviews['pom.xml'] = PreviewFileResponse(
        name: 'pom.xml',
        text: TextPreview(content: '<?xml version="1.0"?>\n<project/>'),
      )
      ..filePreviews['index.htm'] = PreviewFileResponse(
        name: 'index.htm',
        text: TextPreview(content: '<!doctype html><html><body>Hello</body></html>'),
      );

    tester.view.physicalSize = const Size(1200, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(PasteFerryApp(state: state));
    await tester.pumpAndSettle();

    // First record selected by default is pom.xml -> CodeEditorPreview, NOT HtmlDualPreview.
    expect(find.byType(CodeEditorPreview), findsOneWidget);
    expect(find.byType(HtmlDualPreview), findsNothing);
    expect(find.text('XML · 2'), findsOneWidget);

    // Selecting index.htm -> HtmlDualPreview.
    await tester.tap(find.text('index.htm').first);
    await tester.pumpAndSettle();

    expect(find.byType(HtmlDualPreview), findsOneWidget);
  });

  testWidgets('Desktop preview copy button shows desktop clipboard toast instead of mobile phone toast', (tester) async {
    final now = Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000);
    final rec = ClipRecord(
      id: 'txt-copy',
      kind: ClipKind.CLIP_KIND_TEXT,
      status: ClipStatus.CLIP_STATUS_READY,
      outgoing: true,
      textPreview: 'Hello desktop clipboard',
      createdAtUnix: now,
    );
    final state = _PreviewTestState([rec])
      ..details['txt-copy'] = ClipDetail(text: 'Hello desktop clipboard', textLength: 23, lineCount: 1);

    tester.view.physicalSize = const Size(1200, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(PasteFerryApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('复制').first);
    await tester.pump();

    expect(find.text('已放入剪贴板'), findsOneWidget);
    expect(find.text('已复制到手机剪贴板'), findsNothing);
    // Let the toast auto-dismiss timer settle cleanly.
    await tester.pump(const Duration(seconds: 4));
  });
}
