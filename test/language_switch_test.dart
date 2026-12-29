import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_refresh.dart';
import 'package:catholic_prayer/v12/strings.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/main.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);

  testWidgets('changing the app language updates Pray without a restart', (
    WidgetTester tester,
  ) async {
    AppStorage.setUiLanguage('en');
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-1')));
    await tester.pumpAndSettle();
    final String en = V12.t('hub_family');
    expect(find.text(en), findsWidgets);

    AppStorage.setUiLanguage('es');
    AppRefresh.bump();
    await tester.pumpAndSettle();
    final String es = V12.t('hub_family');
    expect(es, isNot(en));
    expect(find.text(es), findsWidgets);
    expect(find.text(en), findsNothing);
    AppStorage.setUiLanguage('en');
  });
}
