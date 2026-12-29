import 'dart:io';

import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/saintle/saintle_controller.dart';
import 'package:catholic_prayer/saintle/saintle_entries.dart';
import 'package:catholic_prayer/saintle/saintle_game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final SaintleController c = SaintleController.instance;
  late SaintleDaily daily;
  late DateTime now;

  setUp(() {
    daily = SaintleDaily.decode(
      File('assets/data/saintle.json').readAsStringSync(),
    );
    now = DateTime.utc(2027, 1, 2, 12);
    AppStorage.setStrQuiet(SaintleController.storageKey, null);
    c.debugSet(daily);
    c.debugNow = () => now;
    UiCopy.debugSystemCode = 'en';
  });

  tearDown(() {
    c.debugSet(null);
    c.debugNow = null;
    c.onFinished = null;
    UiCopy.debugSystemCode = null;
    AppStorage.setStrQuiet(SaintleController.storageKey, null);
  });

  testWidgets('Today opens the puzzle and a searched saint can win', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: <Widget>[SaintleEntry(), SaintleEntry.today()],
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('today-saintle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('saintle-clue-century')), findsOneWidget);
    expect(find.byKey(const Key('saintle-clue-region')), findsNothing);
    await tester.tap(find.byKey(const Key('saintle-next')));
    await tester.pump();
    expect(find.byKey(const Key('saintle-clue-region')), findsOneWidget);

    final SaintleSaint answer = daily.saintFor(now);
    await tester.tap(find.byKey(const Key('saintle-choose')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('saintle-search')),
      answer.name,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('saintle-option-${answer.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saintle-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('saintle-result')), findsOneWidget);
    expect(c.game!.score, 500);
    expect(c.streak.current(now), 1);

    now = DateTime.utc(2027, 1, 3, 0, 1);
    c.refresh();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saintle-result')), findsNothing);
    expect(find.byKey(const Key('saintle-clue-century')), findsOneWidget);
    expect(find.byKey(const Key('saintle-clue-region')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
