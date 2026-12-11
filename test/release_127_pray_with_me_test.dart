import 'dart:io';

import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_127.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/cloud_sync.dart';
import 'package:catholic_prayer/data/pray_with_me.dart';
import 'package:catholic_prayer/data/pray_with_me_text.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/referral.dart';
import 'package:catholic_prayer/data/spiritual_days.dart';
import 'package:catholic_prayer/screens/invite_screen.dart';
import 'package:catholic_prayer/screens/pray_with_me_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _langs = <String>['en', 'es', 'fr', 'pt', 'it'];
final RegExp _aiWords = RegExp(r'\b(AI|A\.I\.|IA|artificial intelligence|intelligence artificielle|inteligencia artificial|intelligenza artificiale|inteligência artificial|chatbot|GPT)\b');
final RegExp _guiltWords = RegExp(r'streak|missed|don.t forget|hurry|last chance|in a row|racha|série|sequência', caseSensitive: false);

Future<void> _tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 30000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Iterable<String> _allText() sync* {
  for (final String l in _langs) {
    for (final List<String> d in pwmText[l]!) {
      yield* d;
    }
    yield* pwmPractice[l]!.values;
    yield* strings127[l]!.values;
  }
}

void main() {
  setUpAll(() {
    PrayerRepository.install(BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()));
    PrayerL10n.install(File('assets/data/prayers_l10n.json').readAsStringSync());
  });
  tearDownAll(PrayerRepository.resetInstalled);
  setUp(() {
    AppStorage.debugClearMemory();
    Entitlement.instance.debugSet(complete: false);
  });
  tearDown(() {
    UiCopy.debugSystemCode = null;
    Entitlement.instance.debugSet();
  });

  group('Pray with Me content', () {
    test('30 days, days 1 to 30 in order, 5 stages of 6 days', () {
      expect(PrayWithMe.days.length, 30);
      for (int i = 0; i < 30; i++) {
        expect(PrayWithMe.days[i].day, i + 1);
      }
      for (int s = 1; s <= 5; s++) {
        expect(PrayWithMe.inStage(s).length, 6, reason: 'stage $s');
      }
      expect(PrayWithMe.days.map((PwmDay d) => d.id).toSet().length, 30);
    });

    test('every day has a valid source record', () {
      final RegExp cccRef = RegExp(r'^\d{3,4}(–\d{3,4})?$');
      for (final PwmDay d in PrayWithMe.days) {
        final PwmSource s = d.source;
        expect(s.ccc, isNotEmpty, reason: d.id);
        for (final String c in s.ccc) {
          expect(cccRef.hasMatch(c), isTrue, reason: '${d.id} $c');
          final List<int> n = c.split('–').map(int.parse).toList();
          for (final int x in n) {
            expect(x, inInclusiveRange(1, 2865), reason: d.id);
          }
          if (n.length == 2) expect(n[1], greaterThan(n[0]), reason: d.id);
        }
        expect(s.scripture, isNotEmpty, reason: d.id);
        expect(s.cccUrl, startsWith('https://www.vatican.va/'));
        expect(s.scriptureUrl, startsWith('https://'));
        if (s.document != null) expect(s.documentUrl, startsWith('https://'), reason: d.id);
        expect(s.copyright, contains('public domain'));
        expect(s.review, isNot(contains(PwmReview.approved)));
        expect(s.review, contains(PwmReview.sourceVerified));
      }
    });

    test('teaching follows CCC 2558–2865 or cited catechesis', () {
      final Set<String> allowedOutside = <String>{'2157', '2166', '971', '1454', '1174–1178', '2096–2097'};
      for (final PwmDay d in PrayWithMe.days) {
        final bool any = d.source.ccc.any((String c) {
          final int first = int.parse(c.split('–').first);
          return first >= 2558 && first <= 2865;
        });
        expect(any || d.source.ccc.every(allowedOutside.contains), isTrue, reason: d.id);
      }
    });

    test('every day prayer exists and every text resolves in all 5 languages', () {
      for (final String l in _langs) {
        UiCopy.debugSystemCode = l;
        for (final PwmDay d in PrayWithMe.days) {
          expect(d.prayer, isNotNull, reason: '${d.id} ${d.prayerId}');
          expect(d.title.trim(), isNotEmpty);
          expect(d.teaching.trim(), isNotEmpty);
          expect(d.reflection.trim(), isNotEmpty);
          expect(d.practice.trim(), isNotEmpty);
        }
      }
    });

    test('all 5 languages have every day and every string, translated', () {
      for (final String l in _langs) {
        expect(pwmText[l]!.length, 30, reason: l);
        for (final List<String> d in pwmText[l]!) {
          expect(d.length, 3, reason: l);
          for (final String x in d) {
            expect(x.trim(), isNotEmpty, reason: l);
          }
        }
        expect(pwmPractice[l]!.keys.toSet(), <String>{'1', '2', '3', '4', '5'});
        expect(strings127[l]!.keys.toSet(), strings127['en']!.keys.toSet(), reason: l);
      }
      for (final String l in _langs.skip(1)) {
        for (int i = 0; i < 30; i++) {
          expect(pwmText[l]![i][1], isNot(pwmText['en']![i][1]), reason: '$l day ${i + 1}');
        }
        expect(strings127[l]!['pwmTagline'], isNot(strings127['en']!['pwmTagline']));
      }
    });

    test('zero AI mentions and zero streak or guilt wording', () {
      for (final String s in _allText()) {
        expect(_aiWords.hasMatch(s), isFalse, reason: s);
        expect(_guiltWords.hasMatch(s), isFalse, reason: s);
      }
    });

    test('suggested practices are labelled', () {
      for (final int day in <int>[16, 17, 24, 30]) {
        expect(PrayWithMe.days[day - 1].source.suggestedPractice, isTrue, reason: 'day $day');
      }
    });
  });

  group('Pray with Me progress', () {
    test('days 1 to 3 are free, 4 to 30 need Complete', () {
      for (final PwmDay d in PrayWithMe.days) {
        expect(PrayWithMe.isOpen(d.day), d.day <= 3, reason: d.id);
      }
      Entitlement.instance.debugSet(complete: true);
      for (final PwmDay d in PrayWithMe.days) {
        expect(PrayWithMe.isOpen(d.day), isTrue);
      }
    });

    test('completing a day persists, lights a candle, and is idempotent', () {
      final DateTime now = DateTime(2026, 12, 12, 8);
      expect(PrayWithMe.completed(), isEmpty);
      expect(SpiritualDays.prayedOn(now), isFalse);
      PrayWithMe.complete(2, now);
      PrayWithMe.complete(2, now);
      PrayWithMe.complete(1, now);
      expect(PrayWithMe.completed(), <int>{1, 2});
      expect(SpiritualDays.prayedOn(now), isTrue);
      expect(AppStorage.getStr(PrayWithMe.key), '[{"id":"pwm-01"},{"id":"pwm-02"}]');
      expect(PrayWithMe.nextDay(), 3);
    });

    test('any day can be revisited in any order (no streak logic)', () {
      final DateTime now = DateTime(2026, 12, 12);
      PrayWithMe.complete(10, now);
      PrayWithMe.complete(3, now.add(const Duration(days: 9)));
      expect(PrayWithMe.completed(), <int>{3, 10});
      expect(PrayWithMe.nextDay(), 1);
    });

    test('progress and invite codes are in the iCloud payload', () {
      expect(CloudSync.collections.map((SyncCollection c) => c.name), contains('praywithme'));
    });
  });

  group('Pray with Me screens', () {
    testWidgets('list shows 30 days and the footer', (WidgetTester tester) async {
      await _tall(tester);
      await tester.pumpWidget(const MaterialApp(home: PrayWithMeScreen()));
      expect(find.text(S127.t('pwmTagline')), findsOneWidget);
      for (int i = 1; i <= 30; i++) {
        expect(find.byKey(Key('pwm-day-$i')), findsOneWidget);
      }
      expect(find.byKey(const Key('pwm-footer')), findsOneWidget);
    });

    testWidgets('day 1 shows prayer, sources and marks prayed', (WidgetTester tester) async {
      await _tall(tester);
      await tester.pumpWidget(MaterialApp(home: PrayWithMeDayScreen(day: PrayWithMe.days.first, now: DateTime(2026, 12, 12))));
      expect(find.byKey(const Key('pwm-prayer')), findsOneWidget);
      expect(find.byKey(const Key('pwm-reflection')), findsOneWidget);
      await tester.tap(find.byKey(const Key('pwm-sources')));
      await tester.pumpAndSettle();
      expect(find.textContaining('CCC 2558–2565'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pwm-mark-prayed')));
      await tester.pump();
      expect(find.byKey(const Key('pwm-done')), findsOneWidget);
      expect(PrayWithMe.isDone(1), isTrue);
      expect(SpiritualDays.prayedOn(DateTime(2026, 12, 12)), isTrue);
    });

    testWidgets('silence timer starts, counts down and can be stopped', (WidgetTester tester) async {
      await _tall(tester);
      await tester.pumpWidget(MaterialApp(home: PrayWithMeDayScreen(day: PrayWithMe.days[2])));
      await tester.tap(find.byKey(const Key('pwm-silence-start')));
      await tester.pump();
      expect(find.byKey(const Key('pwm-silence-view')), findsOneWidget);
      expect(find.text('1:00'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('0:59'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pwm-silence-stop')));
      await tester.pump();
      expect(find.byKey(const Key('pwm-silence-view')), findsNothing);
    });

    testWidgets('list renders in every language', (WidgetTester tester) async {
      await _tall(tester);
      for (final String l in _langs) {
        UiCopy.debugSystemCode = l;
        await tester.pumpWidget(MaterialApp(key: ValueKey<String>(l), home: const PrayWithMeScreen()));
        expect(find.text(strings127[l]!['pwmTagline']!), findsOneWidget, reason: l);
      }
    });
  });

  group('Invite a friend', () {
    test('own code is stable, 6 unambiguous characters', () {
      final String a = Referral.myCode();
      expect(a, matches(RegExp(r'^[A-HJKMNP-Z2-9]{6}$')));
      expect(Referral.myCode(), a);
    });

    test('link is an App Store campaign link', () {
      final Uri u = Uri.parse(Referral.link('ABC234'));
      expect(u.host, 'apps.apple.com');
      expect(u.queryParameters['pt'], '129238607');
      expect(u.queryParameters['ct'], 'ref-abc234');
    });

    test('incoming code: invalid, own, first wins, never unlocks', () {
      final DateTime now = DateTime(2026, 12, 12);
      final String mine = Referral.myCode();
      expect(Referral.recordInvite('x1', now), ReferralResult.invalid);
      expect(Referral.recordInvite(mine.toLowerCase(), now), ReferralResult.own);
      expect(Referral.invitedBy(), isNull);
      final String other = mine == 'ABC234' ? 'XYZ789' : 'ABC234';
      expect(Referral.recordInvite(' ${other.substring(0, 3)}-${other.substring(3)} ', now), ReferralResult.saved);
      expect(Referral.invitedBy(), other);
      expect(Referral.recordInvite('XYZ788', now), ReferralResult.alreadySet);
      expect(Referral.invitedBy(), other);
      expect(Entitlement.instance.isComplete, isFalse);
    });

    testWidgets('invite screen shows code and accepts a code', (WidgetTester tester) async {
      await _tall(tester);
      await tester.pumpWidget(const MaterialApp(home: InviteScreen()));
      expect(find.byKey(const Key('invite-code')), findsOneWidget);
      expect(find.byKey(const Key('invite-share')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('invite-field')), 'zz');
      await tester.tap(find.byKey(const Key('invite-save')));
      await tester.pump();
      expect(find.byKey(const Key('invite-message')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('invite-field')), Referral.myCode() == 'HJK234' ? 'HJK235' : 'HJK234');
      await tester.tap(find.byKey(const Key('invite-save')));
      await tester.pump();
      expect(find.byKey(const Key('invite-saved')), findsOneWidget);
    });
  });
}
