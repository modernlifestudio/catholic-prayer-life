import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/widgets/app_tab_bar.dart';
import 'package:catholic_prayer/widgets/app_segmented_control.dart';
import 'package:catholic_prayer/widgets/journal_panel.dart';
import 'package:catholic_prayer/screens/candles_tab_screen.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/screens/main_shell.dart';
import 'package:catholic_prayer/screens/saved_screen.dart';
import 'package:catholic_prayer/v12/screenshot_hook.dart';

void main() {
  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);

  test('a new install has no intentions; samples are screenshot-only', () {
    expect(AppStorage.loadIntentions(), isEmpty);
    expect(ScreenshotHook.enabled, isFalse);
  });

  testWidgets('the intentions box opens the intentions list in Candles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('today-intentions')), findsNothing);
    await tester.tap(find.byKey(const Key('tab-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('today-intentions')), findsOneWidget);
    expect(find.byKey(const Key('today-intentions-count')), findsNothing);
    SavedScreen.segmentRequest.value = 2;
    await tester.pumpAndSettle();
    expect(find.byType(JournalPanel), findsOneWidget);
    SavedScreen.segmentRequest.value = null;
    await tester.tap(find.byKey(const Key('today-intentions-open')));
    await tester.pumpAndSettle();
    expect(MainShell.tabRequest.value, isNull); // consumed by the shell
    expect(
      tester.widget<AppTabBar>(find.byType(AppTabBar)).currentIndex,
      MainShell.candlesTab,
    );
    final Finder candles = find.byType(CandlesScreen);
    expect(candles, findsOneWidget);
    expect(
      find.descendant(of: candles, matching: find.byType(SavedScreen)),
      findsOneWidget,
    );
    expect(find.byType(JournalPanel), findsNothing);
    expect(
      tester
          .widget<AppSegmentedControl>(
            find.descendant(
              of: candles,
              matching: find.byType(AppSegmentedControl),
            ),
          )
          .selectedIndex,
      1,
    );
  });
}
