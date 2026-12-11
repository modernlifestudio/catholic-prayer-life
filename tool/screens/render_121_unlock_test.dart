// ignore_for_file: invalid_use_of_visible_for_testing_member
// Local render of the 1.2.1 unlock screens (locked prayer page, the unlock
// sheet opened from it, Settings with "Sync with iCloud") at the 6.9-inch
// size, en and es. Not part of the app or the test suite.
// Run: flutter test tool/screens/render_121_unlock_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';

const String out = '/workspace/prayer-life-1.2.1-screens';

Future<void> font(String fam, List<String> files) async {
  final FontLoader l = FontLoader(fam);
  for (final String f in files) {
    l.addFont(Future<ByteData>.value(ByteData.view(File(f).readAsBytesSync().buffer)));
  }
  await l.load();
}

Future<void> shot(WidgetTester t, String name) async {
  await t.runAsync(() async {
    final RenderRepaintBoundary b = t.renderObject(find.byKey(const Key('rb')));
    final ui.Image img = await b.toImage(pixelRatio: 3);
    final ByteData? d = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$out/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
  });
}

void size(WidgetTester t) {
  t.view.physicalSize = const Size(1320, 2868);
  t.view.devicePixelRatio = 3;
  t.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
  t.view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
}

void main() {
  late Need healing;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.setOnboardSeen();
    await font('EBGaramond', <String>['assets/fonts/EBGaramond-Variable.ttf']);
    await font('Roboto', <String>[
      '/usr/share/fonts/truetype/sand-box/google/Inter/Inter-VariableFont_opsz,wght.ttf',
    ]);
    await font('MaterialIcons', <String>[
      '/home/box/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    final List<Section> lib = BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync());
    PrayerRepository.install(lib);
    PrayerL10n.install(File('assets/data/prayers_l10n.json').readAsStringSync());
    ContentL10n.install(File('assets/data/content_l10n.json').readAsStringSync());
    healing = lib.firstWhere((Section s) => s.name == 'HEALING PRAYERS').needs.first;
  });

  for (final String lang in <String>['en', 'es']) {
    testWidgets('locked page and unlock sheet ($lang)', (WidgetTester t) async {
      size(t);
      AppStorage.setUiLanguage(lang);
      UiCopy.debugSystemCode = lang;
      Entitlement.instance.debugReset();
      Entitlement.instance.debugSet(complete: false, price: '£4.99');
      await t.pumpWidget(RepaintBoundary(
        key: const Key('rb'),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: PrayerDetailScreen(need: healing, initialIndex: 1),
        ),
      ));
      await t.pumpAndSettle();
      await shot(t, 'lock-screen-$lang');
      await t.tap(find.byKey(const Key('locked-unlock')));
      await t.pumpAndSettle();
      await shot(t, 'paywall-from-lock-$lang');
    });

    testWidgets('settings with iCloud switch ($lang)', (WidgetTester t) async {
      size(t);
      AppStorage.setUiLanguage(lang);
      UiCopy.debugSystemCode = lang;
      Entitlement.instance.debugSet(complete: false, price: '£4.99');
      await t.pumpWidget(const RepaintBoundary(
        key: Key('rb'),
        child: MaterialApp(debugShowCheckedModeBanner: false, home: SettingsScreen()),
      ));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.byKey(const Key('icloud-row')), 300,
          scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      await shot(t, 'settings-icloud-$lang');
    });
  }
}
