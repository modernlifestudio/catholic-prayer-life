import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show Key;
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/strings_130.dart';
import 'package:catholic_prayer/core/app_strings.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/main.dart';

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
  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(
        File('assets/data/book_prayers.json').readAsStringSync(),
      ),
    );
  });
  tearDownAll(PrayerRepository.resetInstalled);

  testWidgets('warm start: need, advent, lent, intentions and unknown links', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();

    await pushLink(tester, 'catholicprayerlife://need/healing');
    expect(find.text('Healing'), findsOneWidget);

    await pushLink(tester, 'catholicprayerlife://advent');
    expect(find.text(AppStrings.adventChristmasTitle), findsWidgets);
    expect(find.text('Healing'), findsNothing);

    await pushLink(tester, 'catholicprayerlife://lent');
    expect(find.text(AppStrings.lentEasterTitle), findsOneWidget);

    await pushLink(tester, 'catholicprayerlife://intentions');
    expect(find.text(AppStrings.lentEasterTitle), findsNothing);

    // Unknown: nothing crashes, home stays.
    await pushLink(tester, 'catholicprayerlife://nowhere/at/all');
    expect(tester.takeException(), isNull);
  });

  testWidgets('cold start: /need/grief opens Times of Loss', (
    WidgetTester tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        'catholicprayerlife://need/grief';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    expect(find.text('Times of Loss'), findsOneWidget);
  });

  testWidgets('cold start: unknown route opens home without error', (
    WidgetTester tester,
  ) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/settings/x';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    await tester.pumpWidget(const CatholicPrayerApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('today-focus-card')), findsOneWidget);
    expect(find.textContaining(S130.t('todaysPrayer')), findsOneWidget);
  });
}
