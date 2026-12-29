import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/saved_prayers_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';

void setup170() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;
  setUpAll(() {
    library = BookCorpus.parse(
      File('assets/data/book_prayers.json').readAsStringSync(),
    );
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    AppStorage.debugClearMemory();
    Entitlement.instance.debugReset();
    Entitlement.instance.debugSet(complete: true);
    UiCopy.debugSystemCode = 'en';
    PrayerRepository.install(library);
    PrayerL10n.install(
      File('assets/data/prayers_l10n.json').readAsStringSync(),
    );
  });
  tearDown(() {
    AppStorage.onWrite = null;
    Entitlement.instance.debugReset();
    UiCopy.debugSystemCode = null;
    PrayerRepository.resetInstalled();
  });
}

Prayer book170(String id) =>
    PrayerRepository.allPrayers.firstWhere((Prayer p) => p.bookId == id);

Future<void> show170(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double scale = 1,
  SavedPrayersController? saved,
  IntentionsController? intentions,
  bool settle = true,
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final SavedPrayersController s = saved ?? SavedPrayersController();
  final IntentionsController i = intentions ?? IntentionsController();
  await tester.pumpWidget(
    SavedPrayersScope(
      controller: s,
      child: IntentionsScope(
        controller: i,
        child: MaterialApp(
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: Center(
                child: TextButton(
                  key: const Key('test-open'),
                  onPressed: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute<void>(builder: (_) => child)),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('test-open')));
  await settle170(tester, settle);
}

Future<void> settle170(WidgetTester tester, [bool settle = true]) async {
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> tap170(
  WidgetTester tester,
  String key, {
  bool settle = true,
}) async {
  final Finder f = find.byKey(Key(key));
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f);
  await settle170(tester, settle);
  await tester.tap(f);
  await settle170(tester, settle);
}
