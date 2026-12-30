import 'dart:convert';
import 'dart:io';

import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/saints_catalog.dart';
import 'package:catholic_prayer/data/widget_sync.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/screens/saint_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pushLink(WidgetTester tester, String location) async {
  final ByteData message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', <String, Object?>{
      'location': location,
      'state': null,
    }),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });

  setUp(() async {
    AppStorage.debugClearMemory();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppStorage.init();
    UiCopy.debugSystemCode = 'en';
  });

  tearDown(() {
    UiCopy.debugSystemCode = null;
  });

  test('widget prayers carry their full text and exact prayer link', () {
    final Map<String, Object?> payload = WidgetSync.payload(
      complete: true,
      choiceKey: 'our-father',
      now: DateTime(2026, 12, 30, 9),
    );
    final Map<String, Object?> fixed =
        payload['fixed']! as Map<String, Object?>;
    final String text = PrayerL10n.shown(WidgetSync.prayer('cpl-0007')!)
        .paragraphs
        .map((String p) => p.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((String p) => p.isNotEmpty)
        .join('\n\n');
    expect(fixed['body'], text);
    expect(fixed['large'], text);
    expect(fixed['link'], 'catholicprayerlife://prayer/cpl-0007');
    expect((fixed['body']! as String).contains('…'), isFalse);

    final Map<String, Object?> morning =
        payload['morning']! as Map<String, Object?>;
    expect(morning['link'], 'catholicprayerlife://prayer/cpl-0077');
    expect(morning['body'], morning['large']);
  });

  test('a locked prayer still shows only its opening', () {
    for (final String key in WidgetSync.choices.keys) {
      final Map<String, Object?> fixed =
          WidgetSync.payload(
                complete: false,
                choiceKey: key,
                now: DateTime(2026, 12, 30),
              )['fixed']!
              as Map<String, Object?>;
      if (fixed['full'] != true) {
        expect(fixed['body'], fixed['opening'], reason: key);
      }
    }
  });

  test('configurable widgets receive daily prayers, saints and choices', () {
    final DateTime now = DateTime(2026, 12, 30, 9);
    final Map<String, Object?> payload = WidgetSync.payload(
      complete: true,
      now: now,
    );
    final List<Object?> daily = payload['daily']! as List<Object?>;
    final List<Object?> saints = payload['saints']! as List<Object?>;
    final List<Object?> prayers = payload['prayers']! as List<Object?>;
    expect(daily, hasLength(WidgetSync.daysAhead));
    expect(saints, hasLength(WidgetSync.daysAhead));
    expect(prayers, hasLength(WidgetSync.choices.length));

    final Map<String, Object?> first = daily.first! as Map<String, Object?>;
    expect(first['day'], '2026-12-30');
    expect(first['id'], PrayerRepository.prayerForDay(now)!.bookId);
    expect(first['link'], 'catholicprayerlife://prayer/${first['id']}');
    expect((first['body']! as String).isNotEmpty, isTrue);

    final Map<String, Object?> saint = saints.first! as Map<String, Object?>;
    final SaintEntry saintEntry = SaintsCatalog.forDay(now);
    expect(saint['id'], saintEntry.id);
    expect(saint['title'], saintEntry.name);
    expect(saint['link'], 'catholicprayerlife://saint/${saintEntry.id}');

    final Map<String, Object?> labels =
        payload['labels']! as Map<String, Object?>;
    expect(
      (labels['continue']! as Map<String, String>)['en'],
      'Continue in app',
    );
    expect(jsonEncode(payload).length, lessThan(120000));
  });

  test('Swift widget links to the shown prayer and fits overflowing text', () {
    final String swift = File(
      'ios/PrayerLifeWidget/PrayerLifeWidget.swift',
    ).readAsStringSync();
    expect(swift, contains('catholicprayerlife://prayer/'));
    expect(swift, contains('widgetURL(OfferingWidgetView.link(for: entry))'));
    expect(swift, contains('Continue in app'));
    expect(swift, contains('ViewThatFits'));
    expect(swift, contains('minimumScaleFactor'));
    expect(swift, contains('AppIntentConfiguration'));
    expect(swift, contains('systemMedium, .systemLarge'));
    expect(swift, contains('Prayer of the day'));
    expect(swift, contains('Saint of the day'));
    expect(swift, contains('WidgetSeasonPalette'));
    final Set<String> ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);')
        .allMatches(
          File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
        )
        .map((RegExpMatch m) => m.group(1)!)
        .toSet();
    expect(ids, contains('com.modernlife.catholicPrayer.widget'));
    expect(ids.length, 6);
  });

  test('existing prayer, saint and candle links still parse', () {
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://prayer/cpl-0007')),
      const DeepLink(LinkKind.prayer, 'cpl-0007'),
    );
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://saint/st-joseph')),
      const DeepLink(LinkKind.saint, 'st-joseph'),
    );
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://saint')),
      const DeepLink(LinkKind.page, 'saint'),
    );
    expect(
      DeepLinks.parseUri(
        Uri.parse('catholicprayerlife://candle/?c=ABCDEFGHJK.Tom'),
      )?.kind,
      LinkKind.receivedCandle,
    );
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://today')),
      const DeepLink(LinkKind.today),
    );
    final String landing = File('website/candle/index.html').readAsStringSync();
    expect(landing, contains('catholicprayerlife://candle/?c='));
  });

  testWidgets('a widget prayer link opens that prayer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    await pushLink(tester, 'catholicprayerlife://prayer/cpl-0007');
    expect(find.byType(PrayerDetailScreen), findsOneWidget);
    final PrayerDetailScreen screen = tester.widget<PrayerDetailScreen>(
      find.byType(PrayerDetailScreen),
    );
    expect(screen.need.prayers[screen.initialIndex].bookId, 'cpl-0007');
  });

  testWidgets('a saint widget link opens that saint', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    await pushLink(tester, 'catholicprayerlife://saint/st-joseph');
    expect(find.byType(SaintScreen), findsOneWidget);
    expect(
      tester.widget<SaintScreen>(find.byType(SaintScreen)).saintId,
      'st-joseph',
    );
  });
}
