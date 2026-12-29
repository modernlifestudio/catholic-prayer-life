import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_refresh.dart';
import 'package:catholic_prayer/core/strings_123.dart';
import 'package:catholic_prayer/core/strings_128.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/screens/onboarding_screen.dart';
import 'package:catholic_prayer/core/strings_130.dart';
import 'helpers/onboarding_130.dart';

const Map<String, String> _names = <String, String>{
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
  'pt': 'Português',
  'it': 'Italiano',
};

/// Rebuilds like the real app does when the language changes.
Widget _app() => ValueListenableBuilder<int>(
  valueListenable: AppRefresh.tick,
  builder: (BuildContext context, int _, Widget? _) => MaterialApp(
    home: OnboardingFlow(count: PrayerRepository.uniquePrayerCount),
  ),
);

Key _lang(String code) => Key('onboarding-lang-$code');

TextStyle? _style(WidgetTester tester, String code) => tester
    .widget<Text>(
      find.descendant(of: find.byKey(_lang(code)), matching: find.byType(Text)),
    )
    .style;

/// 1.2.4: the welcome screen asks for the app language.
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
  setUp(() => AppStorage.setUiLanguage(null));
  tearDown(() {
    UiCopy.debugSystemCode = null;
    AppStorage.setUiLanguage(null);
  });

  testWidgets('screen 1 shows all five languages in their own names', (
    WidgetTester tester,
  ) async {
    UiCopy.debugSystemCode = 'en';
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('onboarding-page-1')),
        matching: find.byKey(const Key('onboarding-language')),
      ),
      findsOneWidget,
    );
    _names.forEach((String code, String name) {
      expect(
        find.descendant(of: find.byKey(_lang(code)), matching: find.text(name)),
        findsOneWidget,
      );
    });
  });

  testWidgets('defaults to the device language when nothing is saved', (
    WidgetTester tester,
  ) async {
    UiCopy.debugSystemCode = 'fr';
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(_style(tester, 'fr')?.decoration, TextDecoration.underline);
    expect(_style(tester, 'en')?.decoration, TextDecoration.none);
    expect(find.text(S130.t('firstTitle')), findsOneWidget);
    expect(AppStorage.uiLanguage, isNull);
  });

  for (final String code in _names.keys) {
    testWidgets('[$code] tapping switches all 5 screens live and is saved', (
      WidgetTester tester,
    ) async {
      UiCopy.debugSystemCode = code == 'en' ? 'it' : 'en';
      await tester.pumpWidget(_app());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_lang(code)));
      await tester.pumpAndSettle();

      expect(AppStorage.uiLanguage, code);
      expect(UiCopy.code, code);
      expect(_style(tester, code)?.decoration, TextDecoration.underline);
      expect(find.text(strings130[code]!['firstTitle']!), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('onboarding-pray')),
          matching: find.text(strings130[code]!['prayWithMe']!),
        ),
        findsOneWidget,
      );
      expect(find.text(strings128[code]!['obPrayer']!), findsOneWidget);
      expect(find.text(strings123[code]!['obSkip']!), findsOneWidget);

      const Map<String, List<String>> expected = <String, List<String>>{
        'onboarding-page-1': <String>['firstTitle', 'firstBody'],
        'onboarding-heart': <String>['heartTitle', 'heart_peace'],
        'onboarding-time-of-day': <String>['timeTitle', 'time_morning'],
        'onboarding-prayer-type': <String>['typeTitle', 'type_short'],
        'onboarding-when': <String>[
          'whenTitle',
          'whenBody',
          'when_breakfast',
          'saveTime',
          'notNow',
        ],
      };
      final List<String> seen = <String>[];
      await goToOnboardingReminder(
        tester,
        onStep: (String step) {
          seen.add(step);
          for (final String key in expected[step]!) {
            expect(find.text(strings130[code]![key]!), findsOneWidget,
                reason: '$code $step $key');
          }
        },
      );
      expect(seen, expected.keys.toList());
      expect(AppStorage.uiLanguage, code);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the choice persists the same way as Settings > Language', (
    WidgetTester tester,
  ) async {
    UiCopy.debugSystemCode = 'en';
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(_lang('pt')));
    await tester.pumpAndSettle();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ui_language'), 'pt');
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(_style(tester, 'pt')?.decoration, TextDecoration.underline);
    expect(find.text(strings130['pt']!['firstTitle']!), findsOneWidget);
  });
}
