import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pasteferry_ui/gen/pasteferry/v1/daemon.pb.dart';
import 'package:pasteferry_ui/i18n.dart' show ltr;
import 'package:pasteferry_ui/picker/picker_host.dart';
import 'package:pasteferry_ui/picker/picker_state.dart';
import 'package:pasteferry_ui/picker/picker_view.dart';
import 'package:pasteferry_ui/platform.dart' as platform;
import 'package:pasteferry_ui/star_prompt.dart';
import 'package:pasteferry_ui/widgets/record_viewer/html_viewer.dart';

const _channel = MethodChannel('pasteferry/picker');

// 快捷窗口的按键跟着平台走：Mac 上是 ⌘，Windows 与 Linux 上是 Ctrl（序号默认是 ⌥ / Alt 加数字）
final _mac = Platform.isMacOS;
final _cmdKey = _mac ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;
final _n1 = ltr(_mac ? '⌥1' : 'Alt+1');

/// 按住 [modifier]（默认 ⌥ / Alt）再按数字：选那一行
Future<void> _pressIndex(WidgetTester tester, LogicalKeyboardKey digit,
    {PhysicalKeyboardKey? physicalKey, LogicalKeyboardKey modifier = LogicalKeyboardKey.altLeft}) async {
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyDownEvent(digit, physicalKey: physicalKey);
  await tester.sendKeyUpEvent(digit, physicalKey: physicalKey);
  await tester.sendKeyUpEvent(modifier);
}

/// 不连后台服务：放进剪贴板、下载、收藏都记下来。
class _TestPicker extends PickerState {
  _TestPicker({super.starPrompt, super.openUrl}) : super(host: PickerHost(_channel));

  final applied = <(String, bool)>[];
  final fetched = <String>[];
  final favorited = <(String, bool)>[];
  final searches = <(String, PickerTab)>[];
  final detailsById = <String, ClipDetail>{};
  final filePreviewsByPath = <String, PreviewFileResponse>{};

  /// 后台服务对这些搜索词给出的结果（比如按拼音找到的）；不在这里的当作不支持搜索的旧版后台服务
  final answers = <String, List<ClipRecord>>{};

  @override
  Future<void> requestApply(String id, bool plain) async => applied.add((id, plain));

  @override
  Future<void> requestFetch(String id) async => fetched.add(id);

  @override
  Future<void> requestFavorite(String id, bool favorite) async => favorited.add((id, favorite));

  @override
  Future<ListHistoryResponse> requestSearch(String query, PickerTab tab) async {
    searches.add((query, tab));
    final found = answers[query];
    return found == null ? ListHistoryResponse(searched: false) : ListHistoryResponse(records: found, searched: true);
  }

  @override
  Future<ClipDetail> clipDetail(String clipId) async =>
      detailsById[clipId] ?? ClipDetail(text: 'detail', textLength: 6);

  @override
  Future<ClipDetail> clipDetailPage(
    String clipId, {
    int textOffset = 0,
    int textLimit = 65536,
    bool includeHtml = false,
  }) async => detailsById[clipId] ?? ClipDetail(text: 'detail', textLength: 6);

  @override
  Future<PreviewFileResponse> previewClipFile(
    String clipId, {
    String relativePath = '',
    int offset = 0,
    int limit = 65536,
  }) async => filePreviewsByPath[relativePath] ?? PreviewFileResponse(name: relativePath);

  @override
  Future<GetImagePreviewResponse> imagePreview(String clipId, {int index = 0}) async => GetImagePreviewResponse();
}

final _now = Int64(DateTime.now().millisecondsSinceEpoch ~/ 1000);

ClipRecord _text(String id, String text, {int ago = 0, bool link = false}) => ClipRecord(
      id: id,
      kind: ClipKind.CLIP_KIND_TEXT,
      status: ClipStatus.CLIP_STATUS_READY,
      textPreview: text,
      isLink: link,
      outgoing: true,
      createdAtUnix: _now - ago,
    );

final _records = [
  _text('a', '会议改到周四下午 3 点', ago: 1),
  _text('b', 'https://github.com/baiyuze/pasteferry', ago: 60, link: true),
  _text('c', 'docker compose up -d --build', ago: 3600),
  ClipRecord(
    id: 'big',
    kind: ClipKind.CLIP_KIND_FILE,
    status: ClipStatus.CLIP_STATUS_REMOTE_ONLY,
    originDeviceName: 'MacBook Air',
    items: [ClipItem(name: 'PasteFerry.dmg', size: Int64(812 << 20))],
    totalSize: Int64(812 << 20),
    createdAtUnix: _now - 7200,
  ),
];

final _favorite = _text('f1', '收货地址：上海市徐汇区', ago: 86400)
  ..favorite = true
  ..favoritedAtUnix = _now;

void main() {
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (c) async {
      calls.add(c);
      return switch (c.method) {
        'commit' => {'pasted': true, 'reason': ''},
        'pasteStatus' => {'available': true, 'reason': ''},
        _ => null,
      };
    });
  });

  Future<_TestPicker> open(WidgetTester tester, {Config? config, PasteStatus? paste, List<ClipRecord>? records}) async {
    final view = tester.view;
    view.physicalSize = const Size(560, 460);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
    final s = _TestPicker()
      ..debugSeed(
        config: config ?? Config(language: 'zh-Hans'),
        records: records ?? _records,
        favorites: [_favorite],
        paste: paste ?? const PasteStatus(available: true, reason: ''),
      );
    await tester.pumpWidget(PickerApp(state: s));
    await tester.pump();
    return s;
  }

  List<MethodCall> commits() => calls.where((c) => c.method == 'commit').toList();

  testWidgets('前 9 条标序号，按 ⌥ 或 Alt 加数字粘贴那一条', (tester) async {
    final s = await open(tester);
    expect(find.text(_n1), findsOneWidget);
    expect(find.text(ltr(_mac ? '⌥4' : 'Alt+4')), findsOneWidget);
    // 「收藏」既是页签，也是底栏 ⌘D 的说明
    for (final t in ['全部', '文本', '链接', '图片', '文件', '收藏']) {
      expect(find.text(t), findsWidgets, reason: t);
    }

    await _pressIndex(tester, LogicalKeyboardKey.digit2);
    await tester.pump();
    expect(s.applied, [('b', false)]);
    expect(commits().single.arguments, {'paste': true});
  });

  testWidgets('设置里换成别的修饰键：序号跟着变，原来的 ⌥ / Alt 不再选行', (tester) async {
    final m = _mac ? 'meta' : 'ctrl';
    final key = _mac ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;
    final s = await open(tester, config: Config(language: 'zh-Hans', quickPasteIndexModifier: m));
    expect(find.text(ltr(_mac ? '⌘1' : 'Ctrl+1')), findsOneWidget);
    await _pressIndex(tester, LogicalKeyboardKey.digit2);
    await tester.pump();
    expect(s.applied, isEmpty);
    await _pressIndex(tester, LogicalKeyboardKey.digit2, modifier: key);
    await tester.pump();
    expect(s.applied, [('b', false)]);
  });

  testWidgets('模拟输入没有扫描码、认不出物理按键时，按逻辑按键认数字', (tester) async {
    final s = await open(tester);
    await _pressIndex(tester, LogicalKeyboardKey.digit3, physicalKey: PhysicalKeyboardKey.keyQ);
    await tester.pump();
    expect(s.applied, [('c', false)]);
  });

  testWidgets('搜索框为空时直接按数字也是打字，拿去搜（不选那一行）', (tester) async {
    final s = await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.pump();
    expect(s.applied, isEmpty);
    // 中文输入法收下数字键、只交来文字（Windows）：同样当作搜索词
    final field = tester.widget<TextField>(find.byType(TextField));
    field.controller!.value = const TextEditingValue(text: '２', selection: TextSelection.collapsed(offset: 1));
    await tester.pump();
    expect(s.applied, isEmpty);
    expect(field.controller!.text, '２');
    expect(s.query, '２');
    await tester.pump(const Duration(milliseconds: 200)); // 等搜索的计时器走完
  });

  testWidgets('搜索时数字是打字，序号照样是 ⌥1……', (tester) async {
    final s = await open(tester);
    await tester.enterText(find.byType(TextField), 'docker 2');
    await tester.pump();
    expect(s.applied, isEmpty);
    await tester.enterText(find.byType(TextField), 'docker');
    await tester.pump();
    expect(find.text(_n1), findsOneWidget);
    expect(find.textContaining('docker compose'), findsOneWidget);
    expect(find.textContaining('会议'), findsNothing);
    // 停顿后在当前页签里搜全部历史
    await tester.pump(const Duration(milliseconds: 200));
    expect(s.searches.last, ('docker', PickerTab.all));
  });

  testWidgets('上下键移动选择，回车粘贴，⇧回车纯文本，⌘回车只复制', (tester) async {
    final s = await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(s.selected, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(s.applied.last, ('c', false));
    expect(commits().last.arguments, {'paste': true});

    // 选中后会回到第一条
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(s.applied.last, ('a', true));

    await tester.sendKeyDownEvent(_cmdKey);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(_cmdKey);
    await tester.pump();
    expect(commits().last.arguments, {'paste': false});
  });

  testWidgets('Tab 切换页签，「链接」只有网址，「收藏」里 ⌘D 是取消收藏', (tester) async {
    final s = await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(s.tab, PickerTab.link);
    expect(find.textContaining('github.com'), findsOneWidget);
    expect(find.textContaining('会议'), findsNothing);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(s.tab, PickerTab.favorites);
    expect(find.textContaining('收货地址'), findsOneWidget);
    expect(find.textContaining('取消收藏（放回复制记录）'), findsOneWidget);

    await tester.sendKeyDownEvent(_cmdKey);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.sendKeyUpEvent(_cmdKey);
    await tester.pump();
    expect(s.favorited, [('f1', false)]);
  });

  testWidgets('Esc 先清空搜索，再按一次收起窗口', (tester) async {
    final s = await open(tester);
    await tester.enterText(find.byType(TextField), 'docker');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(s.query, '');
    expect(calls.where((c) => c.method == 'hide'), isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(calls.where((c) => c.method == 'hide'), hasLength(1));
  });

  testWidgets('设置里选了只复制：选中后不模拟粘贴，底栏写明要按 ⌘V', (tester) async {
    final s = await open(tester, config: Config(language: 'zh-Hans', quickPasteCopyOnly: true));
    expect(find.text('选中后按 ${_mac ? '⌘V' : 'Ctrl+V'} 粘贴'), findsOneWidget);
    await _pressIndex(tester, LogicalKeyboardKey.digit1);
    await tester.pump();
    expect(s.applied.single.$1, 'a');
    expect(commits().single.arguments, {'paste': false});
  });

  testWidgets('目标窗口以管理员身份运行（Windows）：底栏先说明要自己按粘贴键，设置页照样报能粘贴', (tester) async {
    final s = await open(tester, paste: const PasteStatus(available: true, reason: '', targetElevated: true));
    expect(find.text('这个窗口以管理员身份运行，选中后按 ${_mac ? '⌘V' : 'Ctrl+V'} 粘贴'), findsOneWidget);
    expect(s.canPaste, isTrue);
    expect(s.pasteBlockedReason, '');
    await _pressIndex(tester, LogicalKeyboardKey.digit1);
    await tester.pump();
    expect(s.applied.single.$1, 'a');
  });

  testWidgets('没授予辅助功能：底栏提示并给出授权按钮', (tester) async {
    await open(tester, paste: const PasteStatus(available: false, reason: 'not_trusted'));
    expect(find.textContaining('授予「辅助功能」权限后可直接粘贴'), findsOneWidget);
    await tester.tap(find.text('去授权'));
    await tester.pump();
    expect(calls.map((c) => c.method), contains('requestPermission'));
  });

  testWidgets('按拼音搜：只有后台服务找得到，结果回来之前列表接着显示上一次的结果，不闪「没有找到」', (tester) async {
    final s = await open(tester);
    s.answers['huiyi'] = [_records[0]];
    s.answers['huiyix'] = [];
    await tester.enterText(find.byType(TextField), 'huiyi');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(s.visible.map((r) => r.id), ['a']);
    expect(find.textContaining('会议改到周四'), findsOneWidget);

    // 多打一个字母：本地找不到，后台服务还没回话，列表不变
    await tester.enterText(find.byType(TextField), 'huiyix');
    await tester.pump();
    expect(s.visible.map((r) => r.id), ['a']);
    expect(find.textContaining('没有找到'), findsNothing);

    // 后台服务说没有，这才显示「没有找到」
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(s.visible, isEmpty);
    expect(find.textContaining('没有找到'), findsOneWidget);
  });

  group('滚动', () {
    final many = [for (var i = 0; i < 40; i++) _text('m$i', '第 $i 条', ago: i * 60)];

    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable))).position;
    double offset(WidgetTester tester) => position(tester).pixels;

    testWidgets('用滚轮滚下去以后，缩略图、传输进度这类更新不会把列表拉回选中的那一行', (tester) async {
      final s = await open(tester, records: many);
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      // 鼠标停在列表上，选中的是鼠标下面那一行；滚轮往下滚时鼠标不动，选中的那一行滚出了视野
      await tester.sendEventToBinding(pointer.hover(tester.getCenter(find.byType(ListView))));
      await tester.pump();
      final selected = s.selected;
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 600)));
      await tester.pump();
      final scrolled = offset(tester);
      expect(scrolled, greaterThan(0));
      expect(s.selected, selected);

      // 后台服务发来的更新：传输进度、记录变化。滚动位置要留在原处
      s.debugEvent(Event(progress: TransferProgress(clipId: 'm30', transferred: Int64(1), total: Int64(2))));
      await tester.pump();
      s.debugEvent(Event(clipUpdated: many[25].deepCopy()..textPreview = '第 25 条（改过）'));
      await tester.pump();
      expect(offset(tester), scrolled);
    });

    testWidgets('用键盘上下移动时，选中的那一行仍然留在视野里', (tester) async {
      final s = await open(tester, records: many);
      for (var i = 0; i < 20; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      }
      await tester.pump();
      expect(s.selected, 20);
      final view = position(tester).viewportDimension;
      final top = 20 * PickerView.rowHeight;
      expect(offset(tester), lessThanOrEqualTo(top));
      expect(offset(tester) + view, greaterThanOrEqualTo(top + PickerView.rowHeight));

      // 换搜索词，列表回到最上面
      await tester.enterText(find.byType(TextField), '第');
      await tester.pump();
      expect(offset(tester), 0);
      await tester.pump(const Duration(milliseconds: 200)); // 等搜索的计时器走完
    });
  });

  testWidgets('没下载的大文件：先下载，下完放进剪贴板再粘贴', (tester) async {
    final s = await open(tester);
    await _pressIndex(tester, LogicalKeyboardKey.digit4);
    await tester.pump();
    expect(s.fetched, ['big']);
    expect(s.applied, isEmpty);
    expect(find.text('正在下载，下完自动粘贴'), findsOneWidget);

    s.debugEvent(Event(clipUpdated: _records[3].deepCopy()..status = ClipStatus.CLIP_STATUS_READY));
    await tester.pump();
    expect(s.applied, [('big', false)]);
    expect(commits().single.arguments, {'paste': true});
  });

  testWidgets('正在用输入法打字时，数字和回车交给输入法', (tester) async {
    final s = await open(tester);
    final field = tester.widget<TextField>(find.byType(TextField));
    field.controller!.value = const TextEditingValue(
      text: 'hui',
      selection: TextSelection.collapsed(offset: 3),
      composing: TextRange(start: 0, end: 3),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(s.applied, isEmpty);
    // 拼音不拿去搜，列表不变；选字上屏后才搜
    expect(s.query, '');
    expect(find.textContaining('docker compose'), findsOneWidget);
    field.controller!.value = const TextEditingValue(text: '会', selection: TextSelection.collapsed(offset: 1));
    await tester.pump();
    expect(s.query, '会');
    expect(find.textContaining('会议'), findsOneWidget);
    expect(find.textContaining('docker compose'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
  });

  testWidgets('每次呼出都从「全部」、第一条、空搜索开始', (tester) async {
    final s = await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    s.debugShow();
    await tester.pump();
    expect(s.tab, PickerTab.all);
    expect(s.query, '');
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
  });

  testWidgets('界面缩放：告诉原生外壳放大窗口，里面按 560×460 排版、整体放大', (tester) async {
    final s = await open(tester);
    s.debugEvent(Event(configChanged: Config(language: 'zh-Hans', uiScalePercent: 125)));
    await tester.pump();
    final set = calls.where((c) => c.method == 'setScale').toList();
    expect(set.single.arguments, {'scale': 1.25});
    // 原生外壳把窗口放大到 700×575
    tester.view.physicalSize = const Size(700, 575);
    await tester.pump();
    final field = find.byType(TextField);
    expect(MediaQuery.sizeOf(tester.element(field)), PickerView.windowSize);
    expect(tester.getRect(field).height, closeTo(tester.getSize(field).height * 1.25, 0.01));
    expect(find.textContaining('docker compose'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // 倍数没变不再通知
    s.debugEvent(Event(configChanged: Config(language: 'zh-Hans', uiScalePercent: 125)));
    await tester.pump();
    expect(calls.where((c) => c.method == 'setScale'), hasLength(1));
  });

  testWidgets('快捷窗口预览在 isPickerProcess=true 时不拉起未注册 AppKitView，HTML 文件与富文本均正常渲染不白屏', (tester) async {
    final prevPicker = platform.isPickerProcess;
    platform.isPickerProcess = true;
    addTearDown(() => platform.isPickerProcess = prevPicker);

    tester.view.physicalSize = const Size(920, 460);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final rich = ClipRecord(
      id: 'rich-1',
      kind: ClipKind.CLIP_KIND_HTML,
      status: ClipStatus.CLIP_STATUS_READY,
      outgoing: true,
      textPreview: 'Bug #3: 退轨未放砖',
      createdAtUnix: _now,
    );
    final htmlFile = ClipRecord(
      id: 'html-file',
      kind: ClipKind.CLIP_KIND_FILE,
      status: ClipStatus.CLIP_STATUS_READY,
      outgoing: true,
      items: [ClipItem(name: 'report.html')],
      createdAtUnix: _now - 10,
    );
    final s = _TestPicker()
      ..detailsById['rich-1'] = ClipDetail(
        text: 'Bug #3: 退轨未放砖（完整正文）',
        html: '<style>b{color:red}</style><h1>Bug #3</h1>',
        textLength: 18,
        lineCount: 1,
      )
      ..detailsById['html-file'] = ClipDetail(
        files: [
          LocalFileEntry(
            name: 'report.html',
            relativePath: 'report.html',
            previewKind: FilePreviewKind.FILE_PREVIEW_KIND_TEXT,
          ),
        ],
      )
      ..filePreviewsByPath['report.html'] = PreviewFileResponse(
        name: 'report.html',
        text: TextPreview(content: '<h1>Quarterly Report</h1><p>All green</p>'),
      );
    s.debugSeed(records: [rich, htmlFile], config: Config(language: 'zh-Hans'));
    await s.setPreviewExpanded(true);

    await tester.pumpWidget(PickerApp(state: s));
    await tester.pumpAndSettle();

    // 富文本剪贴板按普通正文渲染，不出现 HTML 标签与 AppKitView
    expect(find.text('Bug #3: 退轨未放砖（完整正文）'), findsOneWidget);
    expect(find.byType(HtmlDualPreview), findsNothing);
    expect(find.byType(AppKitView), findsNothing);

    // 切换到真正的 .html 文件：走纯 Dart 降级渲染，不创建 AppKitView，内容可见不白屏
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.byType(HtmlDualPreview), findsOneWidget);
    expect(find.byType(AppKitView), findsNothing);
    expect(find.textContaining('Quarterly Report'), findsOneWidget);
  });

  testWidgets('快捷窗口满门槛显示底栏 Star 提示条，不抢键盘焦点，点去点 Star 收起并跳外链', (tester) async {
    var clockNow = DateTime(2026, 11, 1, 9);
    final prompt = StarPrompt.memory(now: () => clockNow);
    await prompt.load();
    for (var i = 0; i < StarPrompt.minSyncs; i++) {
      prompt.recordSync();
    }
    clockNow = clockNow.add(const Duration(days: 3));
    final opened = <String>[];

    tester.view.physicalSize = PickerView.windowSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final s = _TestPicker(starPrompt: prompt, openUrl: opened.add)
      ..debugSeed(records: _records, config: Config(language: 'zh-Hans'));

    await tester.pumpWidget(PickerApp(state: s));
    await tester.pumpAndSettle();

    expect(find.text('隔空贴已为你同步 20 次'), findsOneWidget);
    expect(find.text('去点 Star'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 键盘焦点仍在搜索框上，不影响回车直接粘贴
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(s.applied.single.$1, 'a');

    // 点击去点 Star：关闭提示、收起窗口、打开 GitHub
    await tester.tap(find.text('去点 Star'));
    await tester.pumpAndSettle();
    expect(prompt.done, isTrue);
    expect(opened, [StarPrompt.url]);
    expect(find.text('隔空贴已为你同步 20 次'), findsNothing);
  });
}
