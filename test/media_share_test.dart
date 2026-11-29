import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';

import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/liturgical_calendar.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/prayer_share.dart';
import 'package:catholic_prayer/data/rights_flags.dart';
import 'package:catholic_prayer/models/need.dart';
import 'package:catholic_prayer/models/prayer.dart';
import 'package:catholic_prayer/models/section.dart';
import 'package:catholic_prayer/screens/prayer_detail_screen.dart';
import 'package:catholic_prayer/v12/strings.dart';
import 'package:catholic_prayer/widgets/share_card.dart';

/// 1.2.0 share cards (Tom, 29 Nov 2026): one Share flow sends a branded image
/// of the prayer plus the existing text with the App Store link.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<Section> library;
  late Map<String, Prayer> byId;
  final List<ShareParams> shared = <ShareParams>[];

  setUpAll(() async {
    // Measure with the real bundled face, not the test font.
    final FontLoader font = FontLoader('EBGaramond')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(File('assets/fonts/EBGaramond-Variable.ttf').readAsBytesSync())))
      ..addFont(Future<ByteData>.value(ByteData.sublistView(File('assets/fonts/EBGaramond-Italic-Variable.ttf').readAsBytesSync())));
    await font.load();
    library = BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync());
    PrayerRepository.install(library);
    PrayerL10n.install(File('assets/data/prayers_l10n.json').readAsStringSync());
    byId = <String, Prayer>{
      for (final Section s in library)
        for (final Need n in s.needs)
          for (final Prayer p in n.prayers) p.bookId!: p,
    };
  });
  tearDownAll(PrayerRepository.resetInstalled);

  setUp(() {
    shared.clear();
    PrayerShare.debugSink = (ShareParams p) async => shared.add(p);
    AppStorage.debugClearMemory();
    UiCopy.debugSystemCode = 'en';
  });
  tearDown(() {
    PrayerShare.debugSink = null;
    UiCopy.debugSystemCode = null;
  });

  (int, int) pngSize(Uint8List b) {
    expect(b.sublist(1, 4), 'PNG'.codeUnits);
    final ByteData d = ByteData.sublistView(b);
    return (d.getUint32(16), d.getUint32(20));
  }

  test('the card is a 1080 x 1350 PNG', () async {
    final Uint8List? png = await PrayerShare.cardPng(byId['cpl-0007']!, now: DateTime(2026, 12, 2));
    expect(png, isNotNull);
    expect(pngSize(png!), (1080, 1350));
  });

  test('short prayers fit whole; long ones shrink, then become an excerpt', () {
    final ShareCardFit ours = ShareCard.fit(byId['cpl-0007']!.spokenText);
    expect(ours.excerpt, isFalse);
    final ShareCardFit creed = ShareCard.fit(byId['cpl-0014']!.spokenText);
    expect(creed.excerpt, isFalse);
    expect(creed.fontSize, lessThanOrEqualTo(ours.fontSize));
    expect(creed.fontSize, greaterThanOrEqualTo(ShareCard.minFont));
    final Prayer longest = byId.values
        .where((Prayer p) => !isRightsFlagged(p.bookId))
        .reduce((Prayer a, Prayer b) => a.spokenText.length >= b.spokenText.length ? a : b);
    final ShareCardFit cut = ShareCard.fit(longest.spokenText);
    expect(cut.excerpt, isTrue);
    expect(cut.text, endsWith('…'));
    expect(cut.text.length, lessThan(longest.spokenText.length));
    expect(longest.spokenText.replaceAll(RegExp(r'\s+'), ' '),
        startsWith(cut.text.substring(0, 40).replaceAll(RegExp(r'\s+'), ' ')));
  });

  test('Share sends the image and the text with the App Store link', () async {
    await PrayerShare.share(byId['cpl-0007']!, now: DateTime(2026, 12, 2));
    final ShareParams p = shared.single;
    expect(p.text, contains('Our Father'));
    expect(p.text, endsWith(AppStrings.shareFooter));
    expect(p.text, contains('https://apps.apple.com/app/id6820480958'));
    expect(p.files, hasLength(1));
    expect(p.files!.single.mimeType, 'image/png');
    expect(pngSize(await p.files!.single.readAsBytes()), (1080, 1350));
  });

  test('rights-flagged wording is shared as text only, as before', () async {
    expect(kRightsFlaggedPrayerIds, contains('cpl-0015'));
    final Prayer flagged = byId['cpl-0015']!;
    expect(PrayerShare.canDrawCard(flagged), isFalse);
    await PrayerShare.share(flagged);
    expect(shared.single.files, isNull);
    expect(shared.single.text, endsWith(AppStrings.shareFooter));
  });

  test('cards draw in all five languages with translated labels', () async {
    for (final String code in <String>['en', 'es', 'fr', 'pt', 'it']) {
      UiCopy.debugSystemCode = code;
      final Prayer shown = PrayerL10n.shown(byId['cpl-0007']!);
      if (code != 'en') expect(shown.contentLanguage, code);
      final ShareCard card = await PrayerShare.card(shown, now: DateTime(2026, 12, 2));
      expect(card.label, isNot('shareCardLabel'));
      expect(card.moreLine, isNot('shareCardMore'));
      expect(card.moreLine, contains('Catholic Prayer Life'));
      expect(card.label.toLowerCase(), isNot(contains('machine')));
      expect(pngSize((await card.toPng())!), (1080, 1350));
      final ShareCardFit fit = ShareCard.fit(PrayerL10n.shown(byId['cpl-0530']!).spokenText);
      expect(fit.fontSize, greaterThanOrEqualTo(ShareCard.minFont), reason: code);
    }
  });

  test('the background follows the season', () {
    expect(ShareCardStyle.forSeason(LiturgicalCalendar.seasonFor(DateTime(2026, 12, 2))), ShareCardStyle.advent);
    expect(ShareCardStyle.forSeason(LiturgicalCalendar.seasonFor(DateTime(2026, 12, 25))), ShareCardStyle.paper);
    expect(ShareCardStyle.forSeason(LiturgicalCalendar.seasonFor(DateTime(2027, 7, 10))), ShareCardStyle.ordinary);
  });

  test('titles lose their book numbering on the card', () {
    expect(PrayerShare.cardTitle('1. The Apostles’ Creed'), 'The Apostles’ Creed');
    expect(PrayerShare.cardTitle('Our Father'), 'Our Father');
  });

  test('the footer mark and font are bundled and licensed', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- ${ShareCard.markAsset}'));
    expect(File(ShareCard.markAsset).existsSync(), isTrue);
    expect(File('assets/fonts/OFL.txt').readAsStringSync(), contains('SIL OPEN FONT LICENSE'));
  });

  testWidgets('the prayer screen Share button uses the card flow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final Need need = library.expand((Section s) => s.needs).firstWhere(
        (Need n) => n.prayers.any((Prayer p) => p.bookId == 'cpl-0007'));
    await tester.pumpWidget(MaterialApp(
      home: PrayerDetailScreen(
        need: need,
        initialIndex: need.prayers.indexWhere((Prayer p) => p.bookId == 'cpl-0007'),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.actShare).first);
    await tester.runAsync(() async {
      for (int i = 0; i < 50 && shared.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(shared, hasLength(1));
    expect(shared.single.files, hasLength(1));
    expect(shared.single.text, contains(AppStrings.appStoreLink));
    expect(V12.t('shareCardLabel'), 'A prayer for today');
  });
}
