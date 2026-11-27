import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/screens/plans_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/widgets/paywall_sheet.dart';

/// 1.2.0 menu and feature audit (27 Nov): regressions for what it fixed.
void main() {
  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    PrayerRepository.install(
      BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()),
    );
  });
  tearDownAll(() {
    PrayerRepository.resetInstalled();
    UiCopy.debugSystemCode = null;
  });

  Future<void> pumpSettings(WidgetTester tester) async {
    await tester.pumpWidget(IntentionsScope(
      controller: IntentionsController(initial: <Intention>[]),
      child: const MaterialApp(home: SettingsScreen()),
    ));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('Settings shows the chosen language by name, and no community placeholder', (
    WidgetTester tester,
  ) async {
    AppStorage.setUiLanguage('es');
    UiCopy.debugSystemCode = 'es';
    await pumpSettings(tester);
    expect(find.text('Español'), findsOneWidget);
    expect(find.text('es'), findsNothing);
    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(find.text(UiCopy.t('community')), findsNothing);
    AppStorage.setUiLanguage(null);
    UiCopy.debugSystemCode = null;
  });

  testWidgets('News lists plans without buttons that lead nowhere', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NewsScreen()));
    await tester.tap(find.text(UiCopy.t('newsChapel')));
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
  });

  test('Contact names no apps that do not exist', () {
    for (final String fake in <String>['Ave', 'Liturgia', 'Still']) {
      expect(AppStrings.catholicAppText.contains(fake), isFalse, reason: fake);
    }
  });

  test('Section and need lines follow the app language', () {
    final Need need = PrayerRepository.activeSections[1].needs.firstWhere(
      (Need n) => n.prayers.length > 1,
    );
    UiCopy.debugSystemCode = 'fr';
    expect(AppStrings.sectionEyebrowFor('2'), 'Chapitre 2');
    expect(PrayerL10n.needDescription(need), '${need.prayers.length} prières du livre');
    UiCopy.debugSystemCode = 'en';
    expect(AppStrings.sectionEyebrowFor('2'), 'Section 2');
    expect(PrayerL10n.needDescription(need), need.description);
    UiCopy.debugSystemCode = null;
  });

  testWidgets('Paywall buttons fit a 320pt screen in every language', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
      AppStorage.setUiLanguage(lang);
      UiCopy.debugSystemCode = lang;
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: PaywallSheet())),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: lang);
      expect(find.byKey(const Key('paywall-restore')), findsOneWidget);
    }
    AppStorage.setUiLanguage(null);
    UiCopy.debugSystemCode = null;
  });
}
