import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);

  test('a new install has no intentions; samples are screenshot-only', () {
    expect(AppStorage.loadIntentions(), isEmpty);
    expect(ScreenshotHook.enabled, isFalse);
  });

  testWidgets('the intentions box opens the intentions list in Saved', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('today-intentions')), findsOneWidget);
    expect(find.byKey(const Key('today-intentions-count')), findsNothing);
    SavedScreen.segmentRequest.value = null;
    await tester.tap(find.byKey(const Key('today-intentions-open')));
    await tester.pumpAndSettle();
    expect(MainShell.tabRequest.value, isNull); // consumed by the shell
    expect(find.byType(SavedScreen), findsOneWidget);
  });
}
