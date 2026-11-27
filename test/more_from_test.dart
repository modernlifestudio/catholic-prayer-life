import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/v12/strings.dart';

/// Settings › More from Modern Life (build 13 / 1.2.0).
void main() {
  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
  });

  setUp(() {
    AppStorage.debugClearMemory();
    AppStorage.setOnboardSeen();
    UiCopy.debugSystemCode = 'en';
    MoreFromModernLife.debugOpen = null;
  });

  tearDown(() {
    MoreFromModernLife.debugOpen = null;
    UiCopy.debugSystemCode = null;
    AppStorage.setUiLanguage(null);
  });

  Future<void> pumpSettings(
    WidgetTester tester, {
    Size size = const Size(375, 667),
    double scale = 1.0,
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      IntentionsScope(
        controller: IntentionsController(initial: <Intention>[]),
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(scale),
            ),
            child: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings-more-from-footer')),
      300,
    );
    await tester.pump();
  }

  test('URLs go to the studio site, not Amazon or an affiliate tag', () {
    expect(
      MoreFromModernLife.bookUri.toString(),
      'https://modernlife.studio/catholic-prayers-book/?from=prayerlife_app',
    );
    expect(
      MoreFromModernLife.studioUri.toString(),
      'https://modernlife.studio/?from=prayerlife_app',
    );
    expect(
      MoreFromModernLife.catholicFamilyUri.toString(),
      'https://apps.apple.com/app/id6827214727?pt=129238607&ct=prayerlife-more',
    );
    expect(MoreFromModernLife.showCatholicFamily, isFalse);
    for (final String url in <String>[
      MoreFromModernLife.bookUrl,
      MoreFromModernLife.studioUrl,
    ]) {
      expect(url.contains('amazon'), isFalse, reason: url);
      expect(url.contains('tag='), isFalse, reason: url);
      expect(url.contains('/go/amazon'), isFalse, reason: url);
      expect(url.contains('from=prayerlife_app'), isTrue, reason: url);
    }
  });

  test('all five locales have the More from Modern Life strings', () {
    const String bookTitle = 'Catholic Prayers: A Prayer for Every Need';
    const List<String> keys = <String>[
      'moreFromTitle',
      'bookLink',
      'bookLinkSub',
      'studioLink',
      'studioLinkSub',
      'familyLink',
      'familyLinkSub',
      'moreFromFooter',
    ];
    final Map<String, Set<String>> seen = <String, Set<String>>{
      for (final String k in keys) k: <String>{},
    };
    for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
      UiCopy.debugSystemCode = code;
      for (final String key in keys) {
        final String value = V12.t(key);
        expect(value, isNotEmpty, reason: '$code $key');
        expect(value, isNot(equals(key)), reason: '$code $key missing');
        expect(
          value.toLowerCase().contains('machine translat'),
          isFalse,
          reason: '$code $key',
        );
        seen[key]!.add(value);
      }
      expect(V12.t('bookLink'), bookTitle);
      expect(V12.t('studioLink'), 'Modern Life Studio');
      expect(V12.t('familyLink'), 'Catholic Family');
    }
    // Localised lines differ by language; names and the book title stay put.
    for (final String key in <String>[
      'moreFromTitle',
      'bookLinkSub',
      'studioLinkSub',
      'familyLinkSub',
      'moreFromFooter',
    ]) {
      expect(seen[key], hasLength(5), reason: key);
    }
    expect(seen['bookLink'], <String>{bookTitle});
  });

  testWidgets(
    'Settings shows the section at the bottom, without Catholic Family',
    (WidgetTester tester) async {
      await pumpSettings(tester);
      expect(find.text('More from Modern Life'), findsOneWidget);
      expect(find.byKey(const Key('settings-book-link')), findsOneWidget);
      expect(find.byKey(const Key('settings-studio-link')), findsOneWidget);
      expect(
        find.text('Catholic Prayers: A Prayer for Every Need'),
        findsOneWidget,
      );
      expect(find.text('The prayer book this app is built on'), findsOneWidget);
      expect(find.text('Modern Life Studio'), findsOneWidget);
      expect(find.text('Books, the app and printables'), findsOneWidget);
      expect(
        find.text('From Modern Life, the studio that makes this app.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('settings-family-link')), findsNothing);
      expect(find.text('Catholic Family'), findsNothing);
      expect(find.textContaining('Amazon'), findsNothing);
      expect(find.textContaining('Etsy'), findsNothing);
      // Still after the About group.
      final double contactY = tester.getBottomLeft(find.text('Contact')).dy;
      final double sectionY = tester
          .getTopLeft(find.text('More from Modern Life'))
          .dy;
      expect(sectionY, greaterThan(contactY));
    },
  );

  testWidgets(
    'Book and studio rows open the studio pages in the external browser',
    (WidgetTester tester) async {
      final List<Uri> opened = <Uri>[];
      MoreFromModernLife.debugOpen = (Uri uri) async {
        opened.add(uri);
        return true;
      };
      await pumpSettings(tester);
      await tester.tap(find.byKey(const Key('settings-book-link')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('settings-studio-link')));
      await tester.pump();
      expect(opened, <Uri>[
        MoreFromModernLife.bookUri,
        MoreFromModernLife.studioUri,
      ]);
    },
  );

  testWidgets(
    'Spanish Settings shows the translated section and no overflow at large text',
    (WidgetTester tester) async {
      AppStorage.setUiLanguage('es');
      UiCopy.debugSystemCode = 'es';
      final List<String> problems = <String>[];
      final void Function(FlutterErrorDetails)? old = FlutterError.onError;
      FlutterError.onError = (FlutterErrorDetails d) {
        problems.add(d.exceptionAsString().split('\n').first);
      };
      await pumpSettings(tester, size: const Size(375, 667), scale: 2.0);
      FlutterError.onError = old;
      expect(find.text('Más de Modern Life'), findsOneWidget);
      expect(
        find.text('Catholic Prayers: A Prayer for Every Need'),
        findsOneWidget,
      );
      expect(
        find.text('El libro de oraciones en que se basa la app'),
        findsOneWidget,
      );
      expect(
        find.text('De Modern Life, el estudio que hace esta app.'),
        findsOneWidget,
      );
      expect(find.text('Catholic Family'), findsNothing);
      expect(problems, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the section fits in every language at large text on a small screen',
    (WidgetTester tester) async {
      for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
        AppStorage.setUiLanguage(code);
        UiCopy.debugSystemCode = code;
        final List<String> problems = <String>[];
        final void Function(FlutterErrorDetails)? old = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails d) {
          problems.add('$code: ${d.exceptionAsString().split('\n').first}');
        };
        await pumpSettings(tester, size: const Size(375, 667), scale: 2.0);
        FlutterError.onError = old;
        expect(find.text(V12.t('moreFromTitle')), findsOneWidget, reason: code);
        expect(
          find.text(V12.t('moreFromFooter')),
          findsOneWidget,
          reason: code,
        );
        expect(find.byKey(const Key('settings-family-link')), findsNothing);
        expect(problems, isEmpty, reason: code);
        expect(tester.takeException(), isNull, reason: code);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );
}
