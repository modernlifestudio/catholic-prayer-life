import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/advent_christmas.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/church_calendar.dart';
import 'package:catholic_prayer/data/content_l10n.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/data/learn_pages.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/screens/advent_christmas_screen.dart';
import 'package:catholic_prayer/screens/candle_screen.dart';
import 'package:catholic_prayer/screens/church_calendar_screen.dart';
import 'package:catholic_prayer/screens/contact_screen.dart';
import 'package:catholic_prayer/screens/devotions_screen.dart';
import 'package:catholic_prayer/screens/plans_screen.dart';
import 'package:catholic_prayer/screens/pray_mode_screen.dart';
import 'package:catholic_prayer/screens/privacy_screen.dart';
import 'package:catholic_prayer/screens/rosary_screen.dart';
import 'package:catholic_prayer/screens/routine_screen.dart';
import 'package:catholic_prayer/screens/search_screen.dart';
import 'package:catholic_prayer/screens/section_detail_screen.dart';
import 'package:catholic_prayer/screens/find_screen.dart';
import 'package:catholic_prayer/screens/learn_screen.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/screens/saved_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:catholic_prayer/screens/today_screen.dart';
import 'package:catholic_prayer/v12/church_today_screen.dart';
import 'package:catholic_prayer/v12/extras.dart';
import 'package:catholic_prayer/v12/hubs.dart';

import 'entitlement_test.dart' show FakeStore, channel;

/// 1.2.0 UX audit: every main screen, in all five languages, on the smallest
/// supported iPhone width at a large accessibility text size, renders with
/// no overflow or layout error.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    PrayerRepository.install(BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()));
    PrayerL10n.install(File('assets/data/prayers_l10n.json').readAsStringSync());
    ChurchCalendar.install(File('assets/data/liturgical_calendar.json').readAsStringSync());
    Scripture.install(File('assets/data/scripture.json').readAsStringSync());
    LearnPages.install(File('assets/data/learn_pages.json').readAsStringSync());
    Devotions.install(File('assets/data/devotions.json').readAsStringSync());
    ContentL10n.install(File('assets/data/content_l10n.json').readAsStringSync());
  });
  tearDownAll(PrayerRepository.resetInstalled);

  final Map<String, Widget Function()> screens = <String, Widget Function()>{
    'today': () => TodayScreen(now: DateTime(2026, 11, 25, 9)),
    'today-advent': () => TodayScreen(now: DateTime(2026, 12, 8, 9)),
    'church': () => ChurchTodayScreen(now: DateTime(2026, 11, 25, 9)),
    'pray': () => const HubScreen(hub: Hub.pray),
    'prepare': () => const HubScreen(hub: Hub.prepare),
    'family': () => const HubScreen(hub: Hub.family),
    'remember': () => const HubScreen(hub: Hub.remember),
    'moment': () => const MomentScreen(),
    'breath': () => const BreathScreen(),
    'wheel': () => const FamilyWheelScreen(),
    'novena': () => DevotionDetailScreen(devotion: Devotions.all.firstWhere((Devotion d) => d.kind == DevotionKind.novena)),
    'learn': () => LearnPageScreen(page: LearnPages.byId('examination')!),
    'learn-confession': () => LearnPageScreen(page: LearnPages.byId('prepare-confession')!),
    'stations': () => DevotionDetailScreen(devotion: Devotions.byId('pd-stations')!),
    'litany-saints': () => DevotionDetailScreen(devotion: Devotions.byId('pd-litany-saints')!),
    'novena-xavier': () => DevotionDetailScreen(devotion: Devotions.byId('pd-novena-francis-xavier')!),
    'privacy': () => const PrivacyScreen(),
    'contact': () => const ContactScreen(),
    'saved': () => const SavedScreen(),
    'find': () => const FindScreen(),
    'settings': () => const SettingsScreen(),
    'rosary': () => RosaryScreen(now: DateTime(2026, 11, 25, 9)),
    'routine': () => RoutineScreen(now: DateTime(2026, 11, 25, 9)),
    'church-calendar': () => ChurchCalendarScreen(now: DateTime(2026, 12, 6, 9)),
    'advent-screen': () => AdventChristmasScreen(section: AdventChristmas.section()!),
    'candle': () => const CandleScreen(name: 'Grandmother Elizabeth'),
    'devotions': () => const DevotionsScreen(),
    'learn-list': () => LearnScreen(pages: LearnPages.all),
    'section': () => SectionDetailScreen(section: PrayerRepository.activeSections[2]),
    'search': () => const SearchScreen(initialQuery: 'anxiety'),
    'news': () => const NewsScreen(),
    'suggest': () => const SuggestionScreen(),
    'pray-mode': () => PrayModeScreen(prayer: bookPrayers(<String>['cpl-0005']).first),
    'prayer': () {
      final prayers = bookPrayers(<String>['cpl-0005', 'cpl-0727']);
      return PrayerDetailScreen(need: Need(name: 'Those who have died', description: '', prayers: prayers));
    },
  };

  for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
    for (final ({Size size, double scale}) v in <({Size size, double scale})>[
      (size: const Size(375, 667), scale: 1.0),
      (size: const Size(375, 667), scale: 1.35),
      (size: const Size(375, 667), scale: 2.0),
      (size: const Size(440, 956), scale: 3.0),
    ]) {
      testWidgets('$code at ${v.scale}x on ${v.size.width.toInt()}pt: no overflow', (WidgetTester tester) async {
        final FakeStore store = FakeStore();
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (MethodCall call) => store.handle(call));
        Entitlement.instance.debugReset();
        Entitlement.instance.debugSet(complete: true);
        AppStorage.debugClearMemory();
        AppStorage.setOnboardSeen();
        AppStorage.setStr(FamilyWheelScreen.namesKey, 'Margaret\nBartholomew\nChristopher');
        NotificationService.instance.debugReset();
        UiCopy.debugSystemCode = code;
        ChurchCalendar.setRegion('general');
        tester.view.physicalSize = v.size * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final IntentionsController c = IntentionsController(initial: <Intention>[
          Intention(name: 'Grandmother Elizabeth', addedAt: DateTime(2026, 11, 1)),
          Intention(name: 'Our parish', addedAt: DateTime(2026, 11, 2)),
        ]);
        final List<String> problems = <String>[];
        final void Function(FlutterErrorDetails)? old = FlutterError.onError;
        FlutterError.onError = (FlutterErrorDetails d) {
          final String where = RegExp(r'lib/[a-z0-9_/]+\.dart:\d+').firstMatch(d.toString())?.group(0) ?? '';
          problems.add('${d.exceptionAsString().split('\n').first} $where');
        };
        for (final MapEntry<String, Widget Function()> e in screens.entries) {
          final int before = problems.length;
          await tester.pumpWidget(IntentionsScope(
            controller: c,
            child: MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(size: v.size, textScaler: TextScaler.linear(v.scale)),
                child: e.value(),
              ),
            ),
          ));
          await tester.pump(const Duration(milliseconds: 300));
          // Settings is long; scroll to the new More from Modern Life
          // footer so overflow at the bottom is also caught.
          if (e.key == 'settings') {
            await tester.scrollUntilVisible(
              find.byKey(const Key('settings-more-from-footer')),
              300,
            );
            await tester.pump();
          }
          for (int i = before; i < problems.length; i++) {
            problems[i] = '${e.key}: ${problems[i]}';
          }
          await tester.pumpWidget(const SizedBox());
        }
        FlutterError.onError = old;
        Entitlement.instance.debugReset();
        UiCopy.debugSystemCode = null;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
        expect(problems, isEmpty);
      });
    }
  }
}
