import 'package:flutter_test/flutter_test.dart';
import 'package:catholic_prayer/data/deep_links.dart';
import 'package:catholic_prayer/data/journeys.dart';
import 'package:catholic_prayer/data/notification_service.dart';
import 'package:catholic_prayer/main.dart';
import 'package:catholic_prayer/screens/journey_screen.dart';
import 'package:catholic_prayer/screens/prayer_journey_screen.dart';

import 'deep_link_app_test.dart' show pushLink;
import 'dart:io';

import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';

void main() {
  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);

  test('novena journey links and existing routes parse', () {
    const DeepLink novena = DeepLink(LinkKind.prayerJourney, 'novena');
    expect(
      DeepLinks.parseUri(Uri.parse('catholicprayerlife://journeys/novena')),
      novena,
    );
    expect(DeepLinks.parseRoute('/journeys/novena'), novena);
    expect(
      DeepLinks.parseRoute('https://modernlife.studio/journeys/novena'),
      novena,
    );
    expect(NotificationService.linkForPayload('open:journeys/novena'), novena);
    expect(
      NotificationService.linkForPayload(Journeys.byId('novena')!.payload),
      novena,
    );
    expect(
      NotificationService.linkForPayload('open:journey'),
      const DeepLink(LinkKind.page, 'journey'),
    );
    expect(
      DeepLinks.parseRoute('catholicprayerlife://lent'),
      const DeepLink(LinkKind.lent),
    );
    expect(
      DeepLinks.parseRoute('catholicprayerlife://novena/pd-novena-st-joseph'),
      const DeepLink(LinkKind.novena, 'pd-novena-st-joseph'),
    );
    expect(DeepLinks.parseRoute('/journeys/unknown'), isNull);
    expect(DeepLinks.parseRoute('/journeys'), isNull);
  });

  testWidgets('novena journey opens and the earlier journey link still works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    await pushLink(tester, 'catholicprayerlife://journeys/novena');
    expect(find.byType(JourneyScreen), findsOneWidget);
    expect(
      tester.widget<JourneyScreen>(find.byType(JourneyScreen)).journeyId,
      'novena',
    );

    await pushLink(tester, 'catholicprayerlife://journey');
    expect(find.byType(PrayerJourneyScreen), findsOneWidget);
    expect(find.byType(JourneyScreen), findsNothing);

    NotificationService.instance.onSelect!('open:journeys/novena');
    await tester.pumpAndSettle();
    expect(find.byType(JourneyScreen), findsOneWidget);
  });

  testWidgets('cold start opens the novena journey', (
    WidgetTester tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        'catholicprayerlife://journeys/novena';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    expect(find.byType(JourneyScreen), findsOneWidget);
  });
}
