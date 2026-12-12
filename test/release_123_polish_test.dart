import 'dart:io';

import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/strings_126.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/widget_sync.dart';
import 'package:catholic_prayer/screens/church_calendar_screen.dart';
import 'package:catholic_prayer/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const List<Size> _phones = <Size>[Size(375, 667), Size(393, 852), Size(430, 932)];
const MethodChannel _channel = MethodChannel('prayerlife/entitlement');

void _phone(WidgetTester tester, Size size) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

bool _isTeal(Color c) {
  final HSVColor h = HSVColor.fromColor(c);
  return h.saturation > 0.25 && h.hue > 150 && h.hue < 200;
}

void main() {
  setUpAll(() {
    PrayerRepository.install(
      BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()),
    );
  });

  setUp(() {
    AppStorage.debugClearMemory();
    Entitlement.instance.debugReset();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async => null);
  });

  group('Settings Home Screen widget picker', () {
    for (final Size size in _phones) {
      final int w = size.width.toInt();
      final int h = size.height.toInt();
      testWidgets('$w x $h: scrolls, no overflow, every choice reachable', (WidgetTester tester) async {
        _phone(tester, size);
        await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
        await tester.pumpAndSettle();
        final Finder row = find.byKey(const Key('widget-prayer-row'));
        for (int i = 0; i < 60 && row.evaluate().isEmpty; i++) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final Finder list = find.byKey(const Key('settings-sheet-list'));
        expect(list, findsOneWidget);
        expect(tester.getSize(list).height, lessThanOrEqualTo(size.height * 0.75 + 0.5));
        final List<String> keys = <String>[WidgetSync.auto, ...WidgetSync.choices.keys];
        for (final String k in keys) {
          final Finder item = find.byKey(Key('settings-sheet-$k'));
          await tester.scrollUntilVisible(item, 80,
              scrollable: find.descendant(of: list, matching: find.byType(Scrollable)));
          expect(item.hitTestable(), findsOneWidget, reason: k);
        }
        expect(tester.takeException(), isNull);
        final String last = WidgetSync.choices.keys.last;
        await tester.tap(find.byKey(Key('settings-sheet-$last')));
        await tester.pumpAndSettle();
        expect(WidgetSync.choice, last);
        expect(find.text(S126.t('widgetAuto')), findsNothing);
      });
    }
  });

  group('Calendar tabs', () {
    for (final bool dark in <bool>[false, true]) {
      testWidgets('selected tab is gilt on parchment, never teal (dark: $dark)', (WidgetTester tester) async {
        AppColors.dark = dark;
        addTearDown(() => AppColors.dark = false);
        final ButtonStyle s = calendarTabStyle();
        const Set<WidgetState> sel = <WidgetState>{WidgetState.selected};
        const Set<WidgetState> none = <WidgetState>{};
        final Color bg = s.backgroundColor!.resolve(sel)!;
        expect(bg, AppColors.gilt.withValues(alpha: 0.16));
        expect(s.foregroundColor!.resolve(sel), AppColors.ink);
        expect(s.side!.resolve(sel)!.color, AppColors.gilt);
        expect(s.backgroundColor!.resolve(none), AppColors.paper);
        for (final Color c in <Color>[bg, s.foregroundColor!.resolve(sel)!, s.side!.resolve(sel)!.color]) {
          expect(_isTeal(c), isFalse);
        }
      });
    }

    testWidgets('the calendar screen uses that style', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(home: ChurchCalendarScreen(now: DateTime(2026, 12, 11, 9))));
      await tester.pumpAndSettle();
      final SegmentedButton<int> b = tester.widget<SegmentedButton<int>>(find.byKey(const Key('calendar-tabs')));
      expect(b.style, isNotNull);
      expect(b.style!.backgroundColor!.resolve(<WidgetState>{WidgetState.selected}),
          AppColors.gilt.withValues(alpha: 0.16));
    });
  });

  group('Promoted In-App Purchase', () {
    Future<void> fromNative(String method, Object? args) async {
      final ByteData data = const StandardMethodCodec().encodeMethodCall(MethodCall(method, args));
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage('prayerlife/entitlement', data, (ByteData? _) {});
    }

    test('success from the App Store page unlocks Complete', () async {
      await Entitlement.instance.init();
      expect(Entitlement.instance.isComplete, isFalse);
      await fromNative('promotedPurchase', 'success');
      expect(Entitlement.instance.isComplete, isTrue);
    });

    test('cancelled, pending and failed leave the free tier as it was', () async {
      for (final String r in <String>['cancelled', 'pending', 'failed']) {
        Entitlement.instance.debugReset();
        final PurchaseOutcome o = await Entitlement.instance.handlePromotedPurchase(r);
        expect(o.name, r == 'cancelled' ? 'cancelled' : r == 'pending' ? 'pending' : 'failed');
        expect(Entitlement.instance.isComplete, isFalse);
      }
    });

    test('Swift handles PurchaseIntent on iOS 16.4+ for the Complete product only', () {
      final String swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
      expect(swift, contains('if #available(iOS 16.4, *)'));
      expect(swift, contains('for await intent in PurchaseIntent.intents'));
      expect(swift, contains('intent.product.id == EntitlementBridge.productID'));
      expect(swift, contains('purchase(product: intent.product)'));
      expect(swift, contains('"promotedPurchase"'));
      expect(swift, contains('intents?.cancel()'));
      final int guard = swift.indexOf('if #available(iOS 16.4, *)');
      expect(guard, lessThan(swift.indexOf('PurchaseIntent.intents')));
    });
  });
}
