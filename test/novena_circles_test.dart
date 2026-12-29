import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/core/circle_strings.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/novena_circles.dart';
import 'package:catholic_prayer/data/reminder_plan.dart';
import 'package:catholic_prayer/screens/novena_circles_screen.dart';
import 'package:catholic_prayer/screens/privacy_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A pretend circle server that behaves like backend/circle/api.php.
class FakeServer {
  final Map<String, Map<String, Object?>> circles = <String, Map<String, Object?>>{};
  final Map<String, List<Map<String, Object?>>> members = <String, List<Map<String, Object?>>>{};
  final List<Map<String, Object?>> requests = <Map<String, Object?>>[];
  bool offline = false;
  int next = 0;

  Map<String, Object?> state(String code) => <String, Object?>{
    'ok': true,
    'code': code,
    'novena': circles[code]!['novena'],
    'start': circles[code]!['start'],
    'members': <Object?>[
      for (final Map<String, Object?> m in members[code]!)
        <String, Object?>{
          'device': m['device'],
          'name': m['name'],
          'host': m['host'],
          'prayed': (m['prayed'] as Set<String>).toList(),
        },
    ],
  };

  Future<Map<String, Object?>> call(Map<String, Object?> body) async {
    requests.add(body);
    if (offline) throw Exception('offline');
    final String action = body['action'] as String;
    if (action == 'create') {
      final String code = 'MNPQRSTUV${'WXYZKLMNP'[next++]}';
      circles[code] = <String, Object?>{'novena': body['novena'], 'start': body['start']};
      members[code] = <Map<String, Object?>>[
        <String, Object?>{
          'device': body['device'],
          'secret': body['secret'],
          'name': (body['name'] as String),
          'host': true,
          'prayed': <String>{},
        },
      ];
      return state(code);
    }
    final String code = body['code'] as String;
    if (!circles.containsKey(code)) return <String, Object?>{'ok': false, 'error': 'not_found'};
    if (action == 'join') {
      members[code]!.add(<String, Object?>{
        'device': body['device'],
        'secret': body['secret'],
        'name': body['name'],
        'host': false,
        'prayed': <String>{},
      });
      return state(code);
    }
    final Map<String, Object?>? me = members[code]!
        .where((Map<String, Object?> m) => m['device'] == body['device'] && m['secret'] == body['secret'])
        .firstOrNull;
    if (me == null) return <String, Object?>{'ok': false, 'error': 'not_member'};
    switch (action) {
      case 'pray':
        final Set<String> p = me['prayed'] as Set<String>;
        if (body['on'] == false) {
          p.remove(body['day']);
        } else {
          p.add(body['day'] as String);
        }
        return state(code);
      case 'leave':
        if (me['host'] == true) {
          circles.remove(code);
          members.remove(code);
        } else {
          members[code]!.remove(me);
        }
        return <String, Object?>{'ok': true};
    }
    return state(code);
  }
}

void main() {
  late FakeServer server;

  setUp(() {
    AppStorage.debugClearMemory();
    Entitlement.instance.debugSet(complete: false);
    server = FakeServer();
    NovenaCircles.debugTransport = server.call;
  });
  tearDown(() {
    NovenaCircles.debugTransport = null;
    Entitlement.instance.debugSet();
    UiCopy.debugSystemCode = null;
  });

  group('codes and names', () {
    test('codes are normalised and checked', () {
      expect(NovenaCircles.codeFrom('abcdefghjk'), 'ABCDEFGHJK');
      expect(NovenaCircles.codeFrom('abcde-fghjk'), 'ABCDEFGHJK');
      expect(
        NovenaCircles.codeFrom('https://modernlife.studio/prayerlife/circle/?code=abcdefghjk'),
        'ABCDEFGHJK',
      );
      expect(NovenaCircles.codeFrom('ABC'), isNull);
      expect(NovenaCircles.codeFrom('ABCDEFGHJ0'), isNull); // 0 not in alphabet
    });

    test('only a first name or initial is kept', () {
      expect(NovenaCircles.normaliseName('  Tom Cox '), 'Tom');
      expect(NovenaCircles.normaliseName('S.'), 'S');
      expect(NovenaCircles.validName('Sophie'), isTrue);
      expect(NovenaCircles.validName('Émile'), isTrue);
      expect(NovenaCircles.validName(''), isFalse);
      expect(NovenaCircles.validName('<b>'), isFalse);
      expect(NovenaCircles.validName('A' * 21), isFalse);
    });

    test('device id is anonymous, random and stable', () {
      final String a = NovenaCircles.deviceId();
      expect(a, matches(RegExp(r'^[a-f0-9]{32}$')));
      expect(NovenaCircles.deviceId(), a);
    });
  });

  group('deep links', () {
    test('circle/join?code= opens the join screen with the code', () {
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://circle/join?code=abcdefghjk')),
        const DeepLink(LinkKind.novenaCircle, 'ABCDEFGHJK'),
      );
      expect(
        DeepLinks.parseRoute('/circle/join?code=ABCDEFGHJK'),
        const DeepLink(LinkKind.novenaCircle, 'ABCDEFGHJK'),
      );
      expect(
        DeepLinks.parseUri(Uri.parse('https://modernlife.studio/circle/join?code=ABCDEFGHJK')),
        const DeepLink(LinkKind.novenaCircle, 'ABCDEFGHJK'),
      );
    });

    test('circle opens the circles list', () {
      expect(
        DeepLinks.parseUri(Uri.parse('catholicprayerlife://circle')),
        const DeepLink(LinkKind.novenaCircle),
      );
      expect(
        DeepLinks.parseRoute('/open/circle'),
        const DeepLink(LinkKind.novenaCircle),
      );
    });

    test('existing links are unchanged', () {
      expect(DeepLinks.parseUri(Uri.parse('catholicprayerlife://today')), const DeepLink(LinkKind.today));
      expect(DeepLinks.parseUri(Uri.parse('catholicprayerlife://journeys/novena')), const DeepLink(LinkKind.prayerJourney, 'novena'));
      expect(DeepLinks.parseUri(Uri.parse('catholicprayerlife://novena/x')), const DeepLink(LinkKind.novena, 'x'));
      expect(DeepLinks.parseUri(Uri.parse('catholicprayerlife://circle/other')), isNull);
      expect(DeepLinks.parseUri(Uri.parse('https://example.com/circle/join?code=ABCDEFGHJK')), isNull);
    });
  });

  group('hosting and joining', () {
    test('hosting needs paid access; joining is free', () async {
      expect(NovenaCircles.canHost, isFalse);
      await expectLater(
        NovenaCircles.create(novenaId: 'novena', name: 'Tom'),
        throwsA(isA<CircleException>()),
      );
      expect(server.requests, isEmpty);

      // Someone else hosts; a free user can join.
      server.circles['ABCDEFGHJK'] = <String, Object?>{'novena': 'novena', 'start': '2026-12-29'};
      server.members['ABCDEFGHJK'] = <Map<String, Object?>>[];
      final CircleMembership m = await NovenaCircles.join(code: 'abcdefghjk', name: 'Ann Smith');
      expect(m.host, isFalse);
      expect(m.cached!.members.single.name, 'Ann');

      Entitlement.instance.debugSet(complete: true);
      expect(NovenaCircles.canHost, isTrue);
      final CircleMembership h = await NovenaCircles.create(
        novenaId: 'novena-jude',
        name: 'Tom',
        now: DateTime(2026, 12, 29),
      );
      expect(h.host, isTrue);
      expect(NovenaCircles.all().length, 2);
    });

    test('the circle day, who prayed today, and leaving', () async {
      Entitlement.instance.debugSet(complete: true);
      final CircleMembership h = await NovenaCircles.create(
        novenaId: 'novena',
        name: 'Tom',
        now: DateTime(2026, 12, 29),
      );
      CircleState s = h.cached!;
      expect(s.dayOn(DateTime(2026, 12, 29, 8)), 1);
      expect(s.dayOn(DateTime(2027, 1, 2)), 5);
      expect(s.dayOn(DateTime(2027, 1, 20)), 9);
      expect(s.finished(DateTime(2027, 1, 6)), isFalse);
      expect(s.finished(DateTime(2027, 1, 7)), isTrue);

      await NovenaCircles.markPrayed(h.code, DateTime(2026, 12, 30));
      s = NovenaCircles.membership(h.code)!.cached!;
      expect(s.prayedOn(DateTime(2026, 12, 30)).single.name, 'Tom');
      expect(s.prayedOn(DateTime(2026, 12, 31)), isEmpty);
      await NovenaCircles.markPrayed(h.code, DateTime(2026, 12, 30), on: false);
      expect(NovenaCircles.membership(h.code)!.cached!.prayedOn(DateTime(2026, 12, 30)), isEmpty);

      await NovenaCircles.leave(h.code);
      expect(NovenaCircles.all(), isEmpty);
      expect(server.requests.last['action'], 'leave');
    });

    test('offline keeps the saved copy', () async {
      Entitlement.instance.debugSet(complete: true);
      final CircleMembership h = await NovenaCircles.create(novenaId: 'novena', name: 'Tom');
      server.offline = true;
      await expectLater(
        NovenaCircles.refresh(h.code),
        throwsA(isA<CircleException>().having((CircleException e) => e.error, 'error', CircleError.network)),
      );
      expect(NovenaCircles.membership(h.code)!.cached, isNotNull);
    });
  });

  group('reminders', () {
    test('circle reminders use ids 17000 to 17099', () async {
      Entitlement.instance.debugSet(complete: true);
      final DateTime now = DateTime(2026, 12, 29, 6);
      final List<PlannedReminder> before = ReminderPlanner.build(
        ReminderStore.load(morningOn: true, morningMinute: 420, eveningOn: false, eveningMinute: 1200, feastsOn: false, now: now),
        now,
      );
      expect(before.where((PlannedReminder r) => r.id >= 17000 && r.id < 17100), isEmpty);
      await NovenaCircles.create(novenaId: 'novena', name: 'Tom', now: now);
      final List<PlannedReminder> after = ReminderPlanner.build(
        ReminderStore.load(morningOn: true, morningMinute: 420, eveningOn: false, eveningMinute: 1200, feastsOn: false, now: now),
        now,
      );
      final List<PlannedReminder> circles = after
          .where((PlannedReminder r) => r.payload == NovenaCircleReminders.payload)
          .toList();
      expect(circles, isNotEmpty);
      for (final PlannedReminder r in circles) {
        expect(r.id, inInclusiveRange(17000, 17099));
      }
      expect(circles.map((PlannedReminder r) => r.id).toSet().length, circles.length);
      expect(after.length, lessThanOrEqualTo(ReminderPlanner.maxPending));
      // Existing reminders keep their ids.
      final Set<int> beforeIds = before.map((PlannedReminder r) => r.id).toSet();
      final Set<int> keptIds = after
          .where((PlannedReminder r) => r.payload != NovenaCircleReminders.payload)
          .map((PlannedReminder r) => r.id)
          .toSet();
      expect(keptIds, beforeIds);
    });

    test('no circle reminder once today is prayed, or when turned off', () async {
      Entitlement.instance.debugSet(complete: true);
      final DateTime now = DateTime(2026, 12, 29, 6);
      final CircleMembership h = await NovenaCircles.create(novenaId: 'novena', name: 'Tom', now: now);
      await NovenaCircles.markPrayed(h.code, now);
      List<PlannedReminder> plan = ReminderPlanner.build(
        ReminderStore.load(morningOn: true, morningMinute: 420, eveningOn: false, eveningMinute: 1200, feastsOn: false, now: now),
        now,
      );
      expect(
        plan.where((PlannedReminder r) => r.payload == NovenaCircleReminders.payload && r.when.day == 29),
        isEmpty,
      );
      NovenaCircles.setReminders(h.code, false);
      plan = ReminderPlanner.build(
        ReminderStore.load(morningOn: true, morningMinute: 420, eveningOn: false, eveningMinute: 1200, feastsOn: false, now: now),
        now,
      );
      expect(plan.where((PlannedReminder r) => r.payload == NovenaCircleReminders.payload), isEmpty);
    });
  });

  group('screens', () {
    testWidgets('free users see joining and the hosting note', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: NovenaCirclesScreen()));
      await tester.pump();
      expect(find.byKey(const Key('circle-join')), findsOneWidget);
      expect(find.byKey(const Key('circle-start-locked')), findsOneWidget);
      expect(find.byKey(const Key('circles-none')), findsOneWidget);
    });

    testWidgets('an invite link opens the join form with the code', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(home: NovenaCirclesScreen(joinCode: 'ABCDEFGHJK')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('circle-code')), findsOneWidget);
      expect(find.text('ABCDEFGHJK'), findsOneWidget);
    });

    testWidgets('privacy screen explains Novena Circles', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 30000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: PrivacyScreen()));
      await tester.pump();
      expect(find.text(AppStrings.circlesPrivacyText), findsOneWidget);
      expect(AppStrings.summaryText, contains('Novena Circle'));
    });

    test('text is British English and never mentions AI', () {
      final RegExp ai = RegExp(r'b(AI|artificial intelligence)\b');
      for (final Map<String, String> t in CircleStrings.all.values) {
        for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
          expect(t[lang], isNotNull);
          expect(ai.hasMatch(t[lang]!), isFalse);
        }
      }
      expect(CircleStrings.t('invite'), 'Invite family');
    });
  });
}
