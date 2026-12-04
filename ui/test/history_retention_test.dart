import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pasteferry_ui/app_state.dart';
import 'package:pasteferry_ui/gen/pasteferry/v1/daemon.pb.dart';
import 'package:pasteferry_ui/main.dart';
import 'package:pasteferry_ui/widgets/common.dart';

class _RetentionState extends AppState {
  _RetentionState() {
    debugSeed(
      status: Status(),
      config: Config(
        language: 'en',
        keepHistoryForever: false,
        historyTtlSeconds: Int64(7 * 86400),
        cacheTtlSeconds: Int64(86400),
      ),
      self: Device(id: 'self'),
      records: [
        ClipRecord(
          id: 'note',
          kind: ClipKind.CLIP_KIND_TEXT,
          textPreview: 'Note',
        ),
      ],
    );
  }

  Completer<void>? pendingSave;

  @override
  Future<void> updateConfig(Config next) async {
    await pendingSave?.future;
    debugSeed(status: status!, config: next, self: self!, records: records);
  }
}

void main() {
  testWidgets('desktop retention keeps durations and reflects a saved switch', (
    tester,
  ) async {
    final state = _RetentionState();
    await tester.pumpWidget(PasteFerryApp(state: state));
    expect(find.text('1 item, kept for 7 days'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    final storage = find.text('Storage');
    await tester.ensureVisible(storage);
    await tester.tap(storage);
    await tester.pumpAndSettle();

    final toggle = find.byType(SmallSwitch);
    final durations = find.byType(PopupMenuButton<int>);
    expect(tester.widget<SmallSwitch>(toggle).value, isFalse);
    expect(durations, findsNWidgets(2));
    state.pendingSave = Completer<void>();
    await tester.tap(toggle);
    await tester.pump();
    expect(state.config!.keepHistoryForever, isFalse);
    expect(tester.widget<SmallSwitch>(toggle).onChanged, isNull);
    expect(
      tester.widgetList<PopupMenuButton<int>>(durations),
      everyElement(
        isA<PopupMenuButton<int>>().having(
          (w) => w.enabled,
          'enabled',
          isFalse,
        ),
      ),
    );

    state.pendingSave!.completeError(StateError('save failed'));
    await tester.pumpAndSettle();
    expect(state.config!.keepHistoryForever, isFalse);
    expect(tester.widget<SmallSwitch>(toggle).onChanged, isNotNull);
    expect(find.textContaining('save failed'), findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();

    expect(find.textContaining('save failed'), findsNothing);

    state.pendingSave = null;
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(state.config!.keepHistoryForever, isTrue);
    expect(durations, findsNothing);
    expect(
      find.text('Expired history and cached files are deleted automatically.'),
      findsNothing,
    );

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('1 item, kept for 7 days'), findsNothing);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(storage);
    await tester.tap(storage);
    await tester.pumpAndSettle();
    expect(tester.widget<SmallSwitch>(toggle).value, isTrue);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(state.config!.keepHistoryForever, isFalse);
    expect(state.config!.historyTtlSeconds.toInt(), 7 * 86400);
    expect(state.config!.cacheTtlSeconds.toInt(), 86400);
    expect(durations, findsNWidgets(2));
  });
}
