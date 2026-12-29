// Local render of the 1.2.5 trial screens with the app's real fonts. Not part
// of the app or the test suite (run: flutter test tool/screens/render_trial_test.dart).
// Writes PNGs to /workspace/prayer-life-1.2.5-trial-screens/ and fails if the
// first screen needs scrolling at 390x844 or 375x667.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/trial.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/screens/trial_ended_screen.dart';
import 'package:catholic_prayer/screens/trial_welcome_screen.dart';

const String outDir = '/workspace/prayer-life-1.2.5-trial-screens';

Future<void> font(String fam, List<String> files) async {
  final FontLoader l = FontLoader(fam);
  for (final String f in files) {
    l.addFont(Future<ByteData>.value(ByteData.view(File(f).readAsBytesSync().buffer)));
  }
  await l.load();
}

const MethodChannel channel = MethodChannel('prayerlife/entitlement');

Future<Object?> store(MethodCall call) async {
  switch (call.method) {
    case 'product':
      return <String, Object?>{'displayPrice': '£4.99'};
    case 'trialProduct':
      return <String, Object?>{'displayPrice': 'Free'};
  }
  return null;
}

void main() {
  setUpAll(() async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.setUiLanguage('en');
    await font('EBGaramond', <String>['assets/fonts/EBGaramond-Variable.ttf']);
    await font('Roboto', <String>[
      '/usr/share/fonts/truetype/sand-box/google/Inter/Inter-VariableFont_opsz,wght.ttf',
    ]);
    await font('MaterialIcons', <String>[
      '/home/box/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    PrayerRepository.install(
      BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()),
    );
    Devotions.install(File('assets/data/devotions.json').readAsStringSync());
    Directory(outDir).createSync(recursive: true);
  });

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, store);
    // Local rendering test.
    // ignore: invalid_use_of_visible_for_testing_member
    UiCopy.debugSystemCode = null;
  });

  Future<void> shoot(WidgetTester t, Size size, EdgeInsets safe, Widget screen, String name) async {
    t.view.physicalSize = size * 3;
    t.view.devicePixelRatio = 3;
    t.view.padding = FakeViewPadding(top: safe.top * 3, bottom: safe.bottom * 3);
    t.view.viewPadding = FakeViewPadding(top: safe.top * 3, bottom: safe.bottom * 3);
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await Entitlement.instance.loadProduct();
    });
    await t.pumpWidget(
      RepaintBoundary(key: const Key('rb'), child: MaterialApp(debugShowCheckedModeBanner: false, home: screen)),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    // Everything on the first view, no scrolling: the scroll extent is zero
    // and the lowest control ends inside the safe area.
    final ScrollableState s = t.state(find.byType(Scrollable).first);
    expect(s.position.maxScrollExtent, 0, reason: '$name needs scrolling');
    await t.runAsync(() async {
      final RenderRepaintBoundary b = t.renderObject(find.byKey(const Key('rb')));
      final ui.Image img = await b.toImage(pixelRatio: 3);
      final ByteData? d = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$outDir/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
    });
  }

  const Size big = Size(390, 844);
  const Size small = Size(375, 667);
  const EdgeInsets bigSafe = EdgeInsets.only(top: 47, bottom: 34);
  const EdgeInsets smallSafe = EdgeInsets.only(top: 20);

  testWidgets('first-open trial screen 390x844', (WidgetTester t) async {
    await shoot(t, big, bigSafe, const TrialWelcomeScreen(), 'trial-first-open-390x844');
    final Rect free = t.getRect(find.byKey(const Key('trial-free')));
    final Rect start = t.getRect(find.byKey(const Key('trial-start')));
    final Rect links = t.getRect(find.byKey(const Key('trial-privacy')));
    expect(start.bottom, lessThan(844 - 34));
    expect(free.bottom, lessThan(844 - 34));
    expect(links.bottom, lessThan(844 - 34));
  });

  testWidgets('first-open trial screen 375x667', (WidgetTester t) async {
    await shoot(t, small, smallSafe, const TrialWelcomeScreen(), 'trial-first-open-375x667');
    final Rect links = t.getRect(find.byKey(const Key('trial-privacy')));
    final Rect start = t.getRect(find.byKey(const Key('trial-start')));
    final Rect plan = t.getRect(find.byKey(const Key('trial-plan')));
    expect(plan.bottom, lessThan(start.top));
    expect(links.bottom, lessThanOrEqualTo(667));
  });

  testWidgets('day-8 unlock screen 390x844', (WidgetTester t) async {
    // Local rendering test.
    // ignore: invalid_use_of_visible_for_testing_member
    Trial.instance.debugReset();
    final DateTime start = DateTime.utc(2026, 12, 14, 10, 30);
    Trial.instance.clock = () => start.add(const Duration(days: 8));
    await t.runAsync(() async {
      await Entitlement.instance.init();
    });
    await shoot(t, big, bigSafe, const TrialEndedScreen(), 'trial-day8-unlock-390x844');
  });

  testWidgets('day-8 unlock screen 375x667', (WidgetTester t) async {
    await shoot(t, small, smallSafe, const TrialEndedScreen(), 'trial-day8-unlock-375x667');
  });
}
