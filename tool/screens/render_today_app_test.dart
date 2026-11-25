// Local render of the whole app (Today tab with the tab bar) per language,
// at the 6.9-inch store size, for the languages the cloud slideshow could
// not capture. Not part of the app or the test suite.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_refresh.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/learn_pages.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/screens/today_screen.dart';

Future<void> font(String fam, List<String> files) async {
  final FontLoader l = FontLoader(fam);
  for (final String f in files) {
    l.addFont(Future<ByteData>.value(ByteData.view(File(f).readAsBytesSync().buffer)));
  }
  await l.load();
}

void main() {
  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.setOnboardSeen();
    await font('EBGaramond', <String>['assets/fonts/EBGaramond-Variable.ttf']);
    await font('Roboto', <String>['/usr/share/fonts/truetype/sand-box/google/Inter/Inter-VariableFont_opsz,wght.ttf']);
    await font('MaterialIcons', <String>['/home/box/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    PrayerRepository.install(
        BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()));
    PrayerL10n.install(File('assets/data/prayers_l10n.json').readAsStringSync());
    ChurchCalendar.install(File('assets/data/liturgical_calendar.json').readAsStringSync());
    ChurchCalendar.setRegion('general');
    Scripture.install(File('assets/data/scripture.json').readAsStringSync());
    LearnPages.install(File('assets/data/learn_pages.json').readAsStringSync());
  });

  testWidgets('today in every language', (WidgetTester t) async {
    t.view.physicalSize = const Size(1320, 2868);
    t.view.devicePixelRatio = 3;
    t.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    t.view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    AppStorage.setUiLanguage('en');
    await t.pumpWidget(const RepaintBoundary(key: Key('rb'), child: CatholicPrayerApp()));
    await t.pump(const Duration(seconds: 2));
    // ignore: invalid_use_of_visible_for_testing_member
    Entitlement.instance.debugSet(complete: true);
    final IntentionsController store =
        IntentionsScope.of(t.element(find.byType(TodayScreen)));
    for (final String n in <String>['Mum', 'Peace in the world', 'James, recovering']) {
      store.add(n);
    }
    for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
      AppStorage.setUiLanguage(lang);
      AppRefresh.bump();
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      await t.runAsync(() async {
        final RenderRepaintBoundary b = t.renderObject(find.byKey(const Key('rb')));
        final ui.Image img = await b.toImage(pixelRatio: 3);
        final ByteData? d = await img.toByteData(format: ui.ImageByteFormat.png);
        File('/workspace/aso/1.2.0-screens/local-render/app-today-$lang.png')
            .writeAsBytesSync(d!.buffer.asUint8List());
      });
    }
  });
}
