import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/app_update.dart';
import 'package:catholic_prayer/widgets/update_available_dialog.dart';

void main() {
  setUp(() {
    AppStorage.debugClearMemory();
    AppUpdate.debugReset();
    UiCopy.debugSystemCode = 'en';
  });

  tearDown(() {
    AppUpdate.debugReset();
    UiCopy.debugSystemCode = null;
  });

  group('version compare', () {
    test('a later patch, minor or major is newer', () {
      expect(AppUpdate.compareVersions('1.2.1', '1.2.0'), greaterThan(0));
      expect(AppUpdate.compareVersions('1.3.0', '1.2.9'), greaterThan(0));
      expect(AppUpdate.compareVersions('2.0.0', '1.9.9'), greaterThan(0));
      expect(AppUpdate.isStoreNewer('1.2.1', '1.2.0'), isTrue);
      expect(AppUpdate.isStoreNewer('1.3.0', '1.2.0'), isTrue);
    });

    test('numeric compare, not lexicographic', () {
      expect(AppUpdate.isStoreNewer('1.10.0', '1.9.9'), isTrue);
      expect(AppUpdate.compareVersions('1.10.0', '1.9.0'), greaterThan(0));
    });

    test('equal versions, including missing trailing zeros and build metadata', () {
      expect(AppUpdate.compareVersions('1.2.0', '1.2.0'), 0);
      expect(AppUpdate.compareVersions('1.2', '1.2.0'), 0);
      expect(AppUpdate.compareVersions('1.2.0+13', '1.2.0'), 0);
      expect(AppUpdate.compareVersions('v1.2.0', '1.2.0'), 0);
      expect(AppUpdate.isStoreNewer('1.2.0', '1.2.0'), isFalse);
      expect(AppUpdate.isStoreNewer('1.2.0+14', '1.2.0+13'), isFalse);
    });

    test('an older store version is not newer', () {
      expect(AppUpdate.isStoreNewer('1.1.1', '1.2.0'), isFalse);
      expect(AppUpdate.compareVersions('1.1.1', '1.2.0'), lessThan(0));
    });

    test('unparseable values are not treated as a newer store version', () {
      expect(AppUpdate.tryParse(''), isNull);
      expect(AppUpdate.tryParse('not-a-version'), isNull);
      expect(AppUpdate.isStoreNewer('', '1.2.0'), isFalse);
      expect(AppUpdate.isStoreNewer('1.2.1', ''), isFalse);
      expect(AppUpdate.isStoreNewer('latest', '1.2.0'), isFalse);
    });
  });

  group('snooze and daily check', () {
    final DateTime morning = DateTime(2026, 12, 2, 9);

    test('shouldCheck is at most once on the same civil day', () {
      expect(
        AppUpdate.shouldCheck(
          now: morning,
          lastChecked: null,
          onboardFinished: true,
          screenshotPath: false,
          underTest: false,
        ),
        isTrue,
      );
      expect(
        AppUpdate.shouldCheck(
          now: DateTime(2026, 12, 2, 22),
          lastChecked: morning,
          onboardFinished: true,
          screenshotPath: false,
          underTest: false,
        ),
        isFalse,
      );
      expect(
        AppUpdate.shouldCheck(
          now: DateTime(2026, 12, 3, 0, 5),
          lastChecked: morning,
          onboardFinished: true,
          screenshotPath: false,
          underTest: false,
        ),
        isTrue,
      );
    });

    test('never checks on the screenshot path, in tests, or before onboarding', () {
      expect(
        AppUpdate.shouldCheck(
          now: morning,
          lastChecked: null,
          onboardFinished: true,
          screenshotPath: true,
          underTest: false,
        ),
        isFalse,
      );
      expect(
        AppUpdate.shouldCheck(
          now: morning,
          lastChecked: null,
          onboardFinished: true,
          screenshotPath: false,
          underTest: true,
        ),
        isFalse,
      );
      expect(
        AppUpdate.shouldCheck(
          now: morning,
          lastChecked: null,
          onboardFinished: false,
          screenshotPath: false,
          underTest: false,
        ),
        isFalse,
      );
    });

    test('Not now hides that store version for three days, not a later one', () {
      AppUpdate.snooze('1.3.0', morning);
      expect(AppUpdate.snoozedVersion, '1.3.0');
      expect(AppUpdate.snoozedUntil, morning.add(AppUpdate.snoozeFor));
      expect(AppUpdate.snoozeFor, const Duration(days: 3));

      expect(
        AppUpdate.shouldPrompt(
          storeVersion: '1.3.0',
          installedVersion: '1.2.0',
          snoozedVersion: AppUpdate.snoozedVersion,
          snoozedUntil: AppUpdate.snoozedUntil,
          now: morning.add(const Duration(days: 2, hours: 23)),
        ),
        isFalse,
      );
      expect(
        AppUpdate.shouldPrompt(
          storeVersion: '1.3.0',
          installedVersion: '1.2.0',
          snoozedVersion: AppUpdate.snoozedVersion,
          snoozedUntil: AppUpdate.snoozedUntil,
          now: morning.add(const Duration(days: 3)),
        ),
        isTrue,
      );
      expect(
        AppUpdate.shouldPrompt(
          storeVersion: '1.4.0',
          installedVersion: '1.2.0',
          snoozedVersion: AppUpdate.snoozedVersion,
          snoozedUntil: AppUpdate.snoozedUntil,
          now: morning.add(const Duration(hours: 1)),
        ),
        isTrue,
      );
    });

    test('no prompt when versions are equal, older, or missing', () {
      expect(
        AppUpdate.shouldPrompt(
          storeVersion: '1.2.0',
          installedVersion: '1.2.0',
          snoozedVersion: null,
          snoozedUntil: null,
          now: morning,
        ),
        isFalse,
      );
      expect(
        AppUpdate.shouldPrompt(
          storeVersion: null,
          installedVersion: '1.2.0',
          snoozedVersion: null,
          snoozedUntil: null,
          now: morning,
        ),
        isFalse,
      );
      expect(
        AppUpdate.shouldPrompt(
          storeVersion: '1.3.0',
          installedVersion: '1.2.0',
          snoozedVersion: null,
          snoozedUntil: null,
          now: morning,
        ),
        isTrue,
      );
    });
  });

  group('prompt wiring', () {
    Future<void> readyStore({bool onboarded = true}) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await AppStorage.init();
      if (onboarded) AppStorage.setOnboardSeen();
    }

    testWidgets('maybePrompt does not look up the store under the test binding',
        (WidgetTester tester) async {
      await readyStore();
      var lookedUp = false;
      AppUpdate.debugLookup = () async {
        lookedUp = true;
        return '9.9.9';
      };
      AppUpdate.debugInstalled = () async => '1.2.0';
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await AppUpdate.maybePrompt(
        tester.element(find.byType(SizedBox)),
        now: DateTime(2026, 12, 2, 9),
      );
      await tester.pump();
      expect(lookedUp, isFalse);
      expect(find.byKey(const Key('update-available')), findsNothing);
    });

    testWidgets('maybePrompt does not run before onboarding, even when forced',
        (WidgetTester tester) async {
      await readyStore(onboarded: false);
      AppUpdate.debugForcePrompt = true;
      var lookedUp = false;
      AppUpdate.debugLookup = () async {
        lookedUp = true;
        return '9.9.9';
      };
      AppUpdate.debugInstalled = () async => '1.2.0';
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await AppUpdate.maybePrompt(
        tester.element(find.byType(SizedBox)),
        now: DateTime(2026, 12, 2, 9),
      );
      await tester.pump();
      expect(lookedUp, isFalse);
      expect(find.byKey(const Key('update-available')), findsNothing);
    });

    testWidgets('when forced, a newer store version shows the prompt',
        (WidgetTester tester) async {
      await readyStore();
      AppUpdate.debugForcePrompt = true;
      AppUpdate.debugLookup = () async => '1.3.0';
      AppUpdate.debugInstalled = () async => '1.2.0';
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final Future<void> pending = AppUpdate.maybePrompt(
        tester.element(find.byType(SizedBox)),
        now: DateTime(2026, 12, 2, 9),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('update-available')), findsOneWidget);
      expect(find.text('A new version is available'), findsOneWidget);
      expect(find.text('A newer version is ready on the App Store.'), findsOneWidget);
      expect(find.text('Update'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
      await tester.tap(find.byKey(const Key('update-available-later')));
      await tester.pumpAndSettle();
      await pending;
      expect(AppUpdate.snoozedVersion, '1.3.0');
      expect(AppUpdate.lastChecked, DateTime(2026, 12, 2, 9));
    });

    testWidgets('Update opens the store listing and does not snooze',
        (WidgetTester tester) async {
      await readyStore();
      AppUpdate.debugForcePrompt = true;
      AppUpdate.debugLookup = () async => '1.3.0';
      AppUpdate.debugInstalled = () async => '1.2.0';
      Uri? opened;
      AppUpdate.debugLaunch = (Uri uri) async {
        opened = uri;
        return true;
      };
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final Future<void> pending = AppUpdate.maybePrompt(
        tester.element(find.byType(SizedBox)),
        now: DateTime(2026, 12, 2, 9),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('update-available-action')));
      await tester.pumpAndSettle();
      await pending;
      expect(opened, Uri.parse(AppUpdate.storeUrl));
      expect(AppUpdate.snoozedVersion, isNull);
    });

    testWidgets('a failed lookup is silent and does not count as today\'s check',
        (WidgetTester tester) async {
      await readyStore();
      AppUpdate.debugForcePrompt = true;
      AppUpdate.debugLookup = () async => null;
      AppUpdate.debugInstalled = () async => '1.2.0';
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await AppUpdate.maybePrompt(
        tester.element(find.byType(SizedBox)),
        now: DateTime(2026, 12, 2, 9),
      );
      await tester.pump();
      expect(find.byKey(const Key('update-available')), findsNothing);
      expect(AppUpdate.lastChecked, isNull);
    });

    testWidgets('the dialog itself uses the app\'s existing style strings',
        (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return TextButton(
              onPressed: () => UpdateAvailableDialog.show(context),
              child: const Text('open'),
            );
          },
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('A new version is available'), findsOneWidget);
    });
  });

  group('localised strings', () {
    test('every interface language has a non-empty translation', () {
      const List<String> langs = <String>['en', 'es', 'fr', 'pt', 'it'];
      final Map<String, String> titles = <String, String>{};
      for (final String code in langs) {
        UiCopy.debugSystemCode = code;
        final String title = AppStrings.updateAvailableTitle;
        final String body = AppStrings.updateAvailableBody;
        final String action = AppStrings.updateAvailableAction;
        final String later = AppStrings.updateAvailableLater;
        expect(title.trim(), isNotEmpty, reason: code);
        expect(body.trim(), isNotEmpty, reason: code);
        expect(action.trim(), isNotEmpty, reason: code);
        expect(later.trim(), isNotEmpty, reason: code);
        titles[code] = title;
      }
      expect(titles['en'], 'A new version is available');
      expect(titles['es'], isNot(titles['en']));
      expect(titles['fr'], isNot(titles['en']));
      expect(titles['pt'], isNot(titles['en']));
      expect(titles['it'], isNot(titles['en']));
    });
  });
}
