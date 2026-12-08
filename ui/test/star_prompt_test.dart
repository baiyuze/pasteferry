import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pasteferry_ui/app_state.dart';
import 'package:pasteferry_ui/gen/pasteferry/v1/daemon.pb.dart';
import 'package:flutter/material.dart';
import 'package:pasteferry_ui/main.dart';
import 'package:pasteferry_ui/mobile/mobile_app.dart';
import 'package:pasteferry_ui/star_prompt.dart';
import 'package:pasteferry_ui/widgets/star_dialog.dart';

void main() {
  var now = DateTime(2026, 11, 1, 9);
  DateTime clock() => now;

  setUp(() => now = DateTime(2026, 11, 1, 9));

  Future<StarPrompt> ready({int syncs = StarPrompt.minSyncs}) async {
    final p = StarPrompt.memory(now: clock);
    await p.load();
    for (var i = 0; i < syncs; i++) {
      p.recordSync();
    }
    return p;
  }

  group('什么时候出现', () {
    test('同步够了但不满 3 天不出现，满 3 天出现', () async {
      final p = await ready();
      expect(p.visible, isFalse);
      now = now.add(const Duration(days: 3));
      expect(p.visible, isTrue);
    });

    test('满 3 天但同步不到 20 条不出现', () async {
      final p = await ready(syncs: StarPrompt.minSyncs - 1);
      now = now.add(const Duration(days: 30));
      expect(p.visible, isFalse);
      p.recordSync();
      expect(p.visible, isTrue);
    });

    test('「以后再说」隔 7 天再出现一次，第二次就不再出现', () async {
      final p = await ready();
      now = now.add(const Duration(days: 3));
      p.later();
      expect(p.visible, isFalse);
      now = now.add(const Duration(days: 6));
      expect(p.visible, isFalse);
      now = now.add(const Duration(days: 1));
      expect(p.visible, isTrue);
      p.later();
      expect(p.done, isTrue);
      now = now.add(const Duration(days: 365));
      expect(p.visible, isFalse);
    });

    test('「去点 Star」与「×」之后不再出现', () async {
      for (final act in [(StarPrompt p) => p.starred(), (StarPrompt p) => p.dismiss()]) {
        final p = await ready();
        now = now.add(const Duration(days: 3));
        act(p);
        expect(p.visible, isFalse);
        expect(p.showSidebarHint, isFalse);
        now = now.add(const Duration(days: 365));
        expect(p.visible, isFalse);
        now = DateTime(2026, 11, 1, 9);
      }
    });

    test('后台历史记录数可以兜底补齐同步计数', () async {
      final p = StarPrompt.memory(now: clock);
      await p.load();
      now = now.add(const Duration(days: 3));
      expect(p.visible, isFalse);
      p.syncFromHistory(42);
      expect(p.syncs, 42);
      expect(p.visible, isTrue);
      // 不会把计数往下覆盖
      p.syncFromHistory(10);
      expect(p.syncs, 42);
    });
  });

  test('状态存在本地文件里，重开 App 还在', () async {
    final dir = await Directory.systemTemp.createTemp('star-prompt');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}/sub/star-prompt.json';

    final a = StarPrompt(path: path, now: clock);
    await a.load();
    for (var i = 0; i < StarPrompt.minSyncs; i++) {
      a.recordSync();
    }
    now = now.add(const Duration(days: 3));
    a.later();
    await a.flushed();

    final b = StarPrompt(path: path, now: clock);
    await b.load();
    expect(b.syncs, StarPrompt.minSyncs);
    expect(b.visible, isFalse);
    now = now.add(const Duration(days: 7));
    expect(b.visible, isTrue);

    // 另一进程点过 Star 写盘后，当前进程 reload 立刻同步隐藏
    a.starred();
    await a.flushed();
    await b.reload();
    expect(b.done, isTrue);
    expect(b.visible, isFalse);
    expect(b.showSidebarHint, isFalse);
  });

  group('同步计数', () {
    ClipRecord clip(String id, {bool outgoing = false, bool favorite = false}) => ClipRecord(
      id: id,
      kind: ClipKind.CLIP_KIND_TEXT,
      status: ClipStatus.CLIP_STATUS_READY,
      outgoing: outgoing,
      favorite: favorite,
      textPreview: id,
    );

    Future<AppState> seeded({bool peerOnline = true}) async {
      final s = AppState(starPrompt: StarPrompt.memory(now: clock));
      await s.starPrompt.load();
      s.debugSeed(
        status: Status(),
        config: Config(),
        self: Device(id: 'self'),
        peers: [Device(id: 'peer', name: 'Pixel', online: peerOnline)],
      );
      return s;
    }

    test('收到的记录算，同一条推送多次只算一次，收藏不算', () async {
      final s = await seeded();
      s.debugEvent(Event(clipAdded: clip('a')));
      s.debugEvent(Event(clipAdded: clip('a')));
      s.debugEvent(Event(clipAdded: clip('fav', favorite: true)));
      expect(s.starPrompt.syncs, 1);
    });

    test('本机复制的只在有设备在线时才算', () async {
      final offline = await seeded(peerOnline: false);
      offline.debugEvent(Event(clipAdded: clip('mine', outgoing: true)));
      expect(offline.starPrompt.syncs, 0);

      final online = await seeded();
      online.debugEvent(Event(clipAdded: clip('mine', outgoing: true)));
      expect(online.starPrompt.syncs, 1);
    });

    test('完成文件隔空传送也计入同步次数且按 id 去重', () async {
      final s = await seeded();
      s.debugEvent(Event(transferChanged: Transfer(id: 't1', status: 'running')));
      expect(s.starPrompt.syncs, 0);
      s.debugEvent(Event(transferChanged: Transfer(id: 't1', status: 'done')));
      s.debugEvent(Event(transferChanged: Transfer(id: 't1', status: 'done')));
      expect(s.starPrompt.syncs, 1);
    });
  });

  testWidgets('桌面端满门槛弹出里程碑弹窗，「以后再说」后关闭且保留侧边栏入口，「不再提示」后收起', (tester) async {
    final prompt = StarPrompt.memory(now: clock);
    await prompt.load();
    for (var i = 0; i < StarPrompt.minSyncs; i++) {
      prompt.recordSync();
    }
    now = now.add(const Duration(days: 3));
    final state = AppState(starPrompt: prompt)
      ..debugSeed(status: Status(), config: Config(), self: Device(id: 'self'));
    await tester.pumpWidget(PasteFerryApp(state: state));
    await tester.pumpAndSettle();

    expect(find.byType(StarDialog), findsOneWidget);
    expect(find.text('隔空贴已为你同步 20 次'), findsOneWidget);
    await tester.tap(find.text('以后再说'));
    await tester.pumpAndSettle();
    expect(find.byType(StarDialog), findsNothing);
    // 侧边栏左下角轻量常驻入口依然保留
    expect(find.text('GitHub 点 Star'), findsOneWidget);

    // 明确关闭后侧边栏入口一并隐藏
    prompt.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('GitHub 点 Star'), findsNothing);
  });

  testWidgets('没到门槛不弹出里程碑弹窗，但侧边栏显示轻量入口', (tester) async {
    final prompt = StarPrompt.memory(now: clock);
    await prompt.load();
    final state = AppState(starPrompt: prompt)
      ..debugSeed(status: Status(), config: Config(), self: Device(id: 'self'));
    await tester.pumpWidget(PasteFerryApp(state: state));
    await tester.pumpAndSettle();
    expect(find.byType(StarDialog), findsNothing);
    expect(find.text('GitHub 点 Star'), findsOneWidget);
  });

  // 英文、日文的文案比中文长：最小窗口与手机上弹窗都不能溢出
  for (final language in ['en', 'ja', 'zh-Hans', 'zh-Hant-TW', 'zh-Hant-HK']) {
    Future<AppState> visibleState() async {
      final prompt = StarPrompt.memory(now: clock);
      await prompt.load();
      for (var i = 0; i < StarPrompt.minSyncs; i++) {
        prompt.recordSync();
      }
      now = now.add(const Duration(days: 3));
      return AppState(starPrompt: prompt)..debugSeed(
        status: Status(version: '2.16.0'),
        config: Config(language: language),
        self: Device(id: 'self'),
        peers: [Device(id: 'peer', name: 'Pixel', online: true)],
      );
    }

    testWidgets('$language：最小窗口放得下里程碑弹窗', (tester) async {
      tester.view.physicalSize = const Size(760, 520);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(PasteFerryApp(state: await visibleState()));
      await tester.pumpAndSettle();
      expect(find.byType(StarDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$language：手机上放得下里程碑弹窗', (tester) async {
      tester.view.physicalSize = const Size(412 * 3, 915 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final errors = <String>[];
      final previous = FlutterError.onError;
      FlutterError.onError = (d) => errors.add(d.toString());
      addTearDown(() => FlutterError.onError = previous);
      await tester.pumpWidget(MobileApp(state: await visibleState()));
      await tester.pumpAndSettle();
      FlutterError.onError = previous;
      expect(find.byType(StarDialog), findsOneWidget);
      expect(errors.where((e) => e.contains('star_dialog.dart')), isEmpty);
    });
  }
}
