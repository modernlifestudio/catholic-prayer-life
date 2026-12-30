import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:catholic_prayer/core/app_colors.dart';
import 'package:catholic_prayer/core/day_clock.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/core/intentions_controller.dart';
import 'package:catholic_prayer/core/journey_text.dart';
import 'package:catholic_prayer/core/liturgical_theme.dart';
import 'package:catholic_prayer/core/saved_prayers_controller.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/app_storage.dart';
import 'package:catholic_prayer/data/intention_reminders.dart';
import 'package:catholic_prayer/data/journeys.dart';
import 'package:catholic_prayer/models/intention.dart';
import 'package:catholic_prayer/novenas/novena_catalogue.dart';
import 'package:catholic_prayer/screens/journey_screen.dart';
import 'package:catholic_prayer/screens/novena_catalogue_screen.dart';
import 'package:catholic_prayer/screens/prayer_journey_screen.dart';
import 'package:catholic_prayer/widgets/app_switch.dart';
import 'package:catholic_prayer/widgets/journeys_section.dart';
import 'package:catholic_prayer/widgets/liturgical_look.dart';

double _contrast(Color a, Color b) {
  final double x = a.computeLuminance();
  final double y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

Color _background(Element e, Color fallback) {
  final List<Color> layers = <Color>[];
  void add(Color? c) {
    if (c != null && c.a > 0) layers.add(c);
  }

  e.visitAncestorElements((Element ancestor) {
    final Widget w = ancestor.widget;
    if (w is Material) {
      if (w.type != MaterialType.transparency) add(w.color);
    } else if (w is ColoredBox) {
      add(w.color);
    } else if (w is DecoratedBox && w.decoration is BoxDecoration) {
      add((w.decoration as BoxDecoration).color);
    }
    return layers.isEmpty || layers.last.a < 1;
  });
  Color result = fallback;
  for (final Color layer in layers.reversed) {
    result = Color.alphaBlend(layer, result);
  }
  return result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Map<LiturgicalLook, DateTime> dates = <LiturgicalLook, DateTime>{
    LiturgicalLook.advent: DateTime(2026, 12, 2, 9),
    LiturgicalLook.christmas: DateTime(2026, 12, 30, 9),
    LiturgicalLook.lent: DateTime(2027, 2, 10, 9),
    LiturgicalLook.rose: DateTime(2027, 3, 7, 9),
    LiturgicalLook.easter: DateTime(2027, 3, 28, 9),
    LiturgicalLook.pentecost: DateTime(2027, 5, 16, 9),
    LiturgicalLook.ordinary: DateTime(2027, 7, 1, 9),
  };

  tearDown(() {
    DayClock.instance.clock = DateTime.now;
    UiCopy.debugSystemCode = null;
    AppColors.dark = false;
    Entitlement.instance.debugReset();
    AppStorage.debugClearMemory();
  });

  test('every season is covered', () {
    expect(dates.keys.toSet(), LiturgicalLook.values.toSet());
  });

  for (final MapEntry<LiturgicalLook, DateTime> entry in dates.entries) {
    for (final bool dark in <bool>[false, true]) {
      final String mode = dark ? 'dark' : 'light';
      final String name = '${entry.key.name} $mode';
      testWidgets('Journey screens meet WCAG AA: $name', (
        WidgetTester tester,
      ) async {
        AppStorage.debugClearMemory();
        SharedPreferences.setMockInitialValues(<String, Object>{});
        await AppStorage.init();
        AppStorage.setOnboardSeen();
        UiCopy.debugSystemCode = 'en';
        DateTime now = entry.value;
        DayClock.instance.clock = () => now;
        AppColors.dark = dark;
        Entitlement.instance.debugSet(complete: true);
        final LiturgicalPalette p = LiturgicalTheme.paletteFor(now);
        expect(p.look, entry.key);

        tester.view.physicalSize = const Size(430, 4000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final List<String> failures = <String>[];
        int checked = 0;

        void check(String label, Color fg, Color bg, double minimum) {
          final Color shown = Color.alphaBlend(fg, bg);
          final double ratio = _contrast(shown, bg);
          checked++;
          if (ratio < minimum) {
            failures.add(
              '$name $label: ${ratio.toStringAsFixed(2)} < $minimum',
            );
          }
        }

        void inspect(String screen) {
          for (final Element e in find.byType(RichText).evaluate()) {
            final RichText rich = e.widget as RichText;
            final Color bg = _background(e, p.background);
            void span(InlineSpan s, TextStyle inherited) {
              final TextStyle style = inherited.merge(s.style);
              if (s is TextSpan) {
                final String text = s.text ?? '';
                if (text.trim().isNotEmpty) {
                  final bool icon =
                      style.fontFamily != null &&
                      style.fontFamily!.contains('Icons');
                  final String short = text.length > 40
                      ? text.substring(0, 40)
                      : text;
                  check(
                    '$screen "$short"',
                    style.color ?? Colors.black,
                    bg,
                    icon ? 3 : 4.5,
                  );
                  if (!icon &&
                      style.fontFamily != LookText.serif &&
                      style.fontFamily != LookText.sans) {
                    failures.add(
                      '$name $screen "$short": font ${style.fontFamily ?? 'default'}',
                    );
                  }
                }
                for (final InlineSpan child in s.children ?? <InlineSpan>[]) {
                  span(child, style);
                }
              }
            }

            span(rich.text, const TextStyle());
          }

          for (final Element e in find.byType(LookCard).evaluate()) {
            final LookCard card = e.widget as LookCard;
            expect(card.palette.look, p.look, reason: '$name $screen');
            expect(card.palette.dark, dark, reason: '$name $screen');
            expect(
              card.padding,
              const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            );
            expect(card.radius, 16);
          }

          for (final Element e in find.byType(AppSwitch).evaluate()) {
            final AppSwitch sw = e.widget as AppSwitch;
            final Finder within = find.byElementPredicate(
              (Element candidate) => identical(candidate, e),
            );
            final AnimatedContainer track = tester.widget<AnimatedContainer>(
              find
                  .descendant(
                    of: within,
                    matching: find.byType(AnimatedContainer),
                  )
                  .first,
            );
            final Color trackColor =
                (track.decoration! as BoxDecoration).color!;
            if (sw.value) {
              expect(trackColor, p.accent, reason: '$name $screen switch');
              check('$screen switch track', trackColor, p.card, 3);
            }
            final Container thumb = tester.widget<Container>(
              find
                  .descendant(
                    of: within,
                    matching: find.byWidgetPredicate(
                      (Widget w) =>
                          w is Container &&
                          w.decoration is BoxDecoration &&
                          (w.decoration! as BoxDecoration).shape ==
                              BoxShape.circle,
                    ),
                  )
                  .first,
            );
            check(
              '$screen switch thumb',
              (thumb.decoration! as BoxDecoration).color!,
              trackColor,
              3,
            );
          }

          final Object? error = tester.takeException();
          expect(error, isNull, reason: '$name $screen');
        }

        Future<void> show(Widget screen, String label) async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? ThemeData.dark() : ThemeData.light(),
              home: SavedPrayersScope(
                controller: SavedPrayersController(),
                child: IntentionsScope(
                  controller: IntentionsController(),
                  child: screen,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          inspect(label);
        }

        await show(
          Scaffold(
            backgroundColor: p.background,
            body: SingleChildScrollView(child: JourneysSection(now: now)),
          ),
          'journey list',
        );
        await show(const NovenaCatalogueScreen(), 'novena catalogue');
        await show(const JourneyScreen(journeyId: 'novena'), 'novena setup');
        expect(find.byKey(const Key('journey-start')), findsOneWidget);

        expect(
          Journeys.start('novena', optionId: 'family', remindersOn: true),
          isTrue,
        );
        await show(const JourneyScreen(journeyId: 'novena'), 'novena');
        final LookButton prayed = tester.widget<LookButton>(
          find.descendant(
            of: find.byKey(const Key('journey-prayed')),
            matching: find.byType(LookButton),
          ),
        );
        expect(prayed.palette.accent, p.accent);
        expect(prayed.quiet, isFalse);
        await tester.tap(find.text(JourneyStrings.t('about')));
        await tester.pumpAndSettle();
        inspect('expanded novena');

        final NovenaEntry feast = NovenaCatalogue.entries.firstWhere(
          (NovenaEntry n) => n.feast != null,
        );
        await show(JourneyScreen(journeyId: feast.journey.id), 'feast novena');

        Journeys.markPrayed('novena');
        await show(const JourneyScreen(journeyId: 'novena'), 'prayed novena');
        await tester.tap(find.byKey(const Key('journey-end')));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        inspect('end confirmation');
        await tester.tap(find.byKey(const Key('journey-end-confirm')));
        await tester.pumpAndSettle();

        AppStorage.saveIntentions(const <Intention>[
          Intention(name: 'Mum'),
          Intention(name: 'Dad'),
        ]);
        IntentionReminders.set('Mum', minuteOfDay: 18 * 60 + 15);
        await show(PrayerJourneyScreen(now: now), 'personal prayer journey');
        expect(find.byKey(const Key('prayer-year-card')), findsOneWidget);

        await show(const JourneyScreen(journeyId: 'lent'), 'Lent');
        if (entry.key == LiturgicalLook.lent ||
            entry.key == LiturgicalLook.rose) {
          expect(
            Journeys.start('lent', optionId: 'prayer', remindersOn: false),
            isTrue,
          );
          await show(const JourneyScreen(journeyId: 'lent'), 'active Lent');
          expect(find.byKey(const Key('lent-tracker')), findsOneWidget);
          if (entry.key == LiturgicalLook.lent) {
            for (int count = 0; count < 7;) {
              if (Journeys.markPrayed('lent')) count++;
              now = DateTime(now.year, now.month, now.day + 1, 12);
            }
            Entitlement.instance.debugSet(complete: false);
            await show(const JourneyScreen(journeyId: 'lent'), 'locked Lent');
            expect(find.byKey(const Key('journey-locked')), findsOneWidget);
          }
        }

        final LookStyles styles = LookStyles(p);
        for (final Color surface in <Color>[p.background, p.card, p.soft]) {
          check('end journey', p.destructive, surface, 4.5);
          for (final TextStyle style in <TextStyle>[
            styles.title,
            styles.heading,
            styles.body,
            styles.secondary,
            styles.meta,
            styles.label,
            styles.labelStrong,
          ]) {
            check('shared text style', style.color!, surface, 4.5);
          }
        }

        expect(checked, greaterThan(30));
        expect(failures.toSet(), isEmpty, reason: failures.toSet().join('\n'));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 21));
      });
    }
  }
}
