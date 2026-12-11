import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/core/entitlement.dart';
import 'package:catholic_prayer/data/devotions.dart';
import 'package:catholic_prayer/screens/devotions_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    Devotions.install(File('assets/data/devotions.json').readAsStringSync());
  });

  tearDown(() => UiCopy.debugSystemCode = null);

  String textOf(Devotion d) => <String>[
    for (final DevotionSection s in d.sections) ...<String>[
      s.heading,
      ...s.paragraphs,
    ],
  ].join('\n');

  group('public-domain devotions', () {
    test('every devotion has a pre-1900 Wikisource source and text', () {
      // 1.2.0: the 9 devotions from pre-1900 Wikisource books. 1.2.4 adds the
      // St Joseph novena and the two saints pages, checked below.
      final List<Devotion> original = Devotions.all
          .where(
            (Devotion d) =>
                d.kind != DevotionKind.saint &&
                d.id != 'pd-novena-st-joseph' &&
                !<String>{'pd-novena-st-andrew','pd-novena-passion'}.contains(d.id),
          )
          .toList();
      expect(original.length, 9);
      // 1.2.5 adds seven saints and two novenas (checked in release_125_test).
      expect(Devotions.all.length, 21);
      for (final Devotion d in original) {
        expect(d.url, startsWith('https://en.wikisource.org/'), reason: d.id);
        expect(d.year, lessThanOrEqualTo(1899), reason: d.id);
        expect(d.book, isNotEmpty);
        expect(d.sections, isNotEmpty, reason: d.id);
        expect(textOf(d).trim().length, greaterThan(1500), reason: d.id);
      }
      final Devotion joseph = Devotions.byId('pd-novena-st-joseph')!;
      expect(joseph.url, startsWith('https://www.vatican.va/'));
      expect(joseph.year, 1889);
      expect(joseph.sections, isNotEmpty);
      for (final Devotion d in Devotions.ofKind(DevotionKind.saint)) {
        expect(d.url, startsWith('https://'), reason: d.id);
        expect(d.book, isNotEmpty);
        expect(textOf(d).trim().length, greaterThan(400), reason: d.id);
      }
      expect(Devotions.ofKind(DevotionKind.litany).length, 4);
      expect(Devotions.ofKind(DevotionKind.stations).length, 1);
      expect(Devotions.ofKind(DevotionKind.novena).length, 7);
      expect(Devotions.ofKind(DevotionKind.saint).length, 9);
    });

    test('no extraction debris: footnote marks, page links, drop caps', () {
      for (final Devotion d in Devotions.all) {
        final String t = textOf(d);
        expect(t, isNot(contains('↑')), reason: d.id);
        expect(t, isNot(contains('Page:')), reason: d.id);
        expect(RegExp(r'\[\d+\]').hasMatch(t), isFalse, reason: d.id);
        expect(t, isNot(contains('  ')), reason: d.id);
        for (final DevotionSection s in d.sections) {
          for (final String p in s.paragraphs) {
            expect(
              RegExp(r'^(O )?[A-Z]{3,}[ ,]').hasMatch(p),
              isFalse,
              reason: '${d.id}: $p',
            );
          }
        }
      }
    });

    test(
      'Stations: an opening prayer and fourteen stations, no indulgence notes',
      () {
        final Devotion s = Devotions.byId('pd-stations')!;
        expect(s.sections.length, 15);
        expect(s.sections.first.heading, 'Opening prayer');
        expect(s.sections.last.heading, startsWith('Fourteenth station'));
        expect(textOf(s).toLowerCase(), isNot(contains('indulgence')));
      },
    );

    test('novenas have nine days', () {
      for (final String id in <String>[
        'pd-novena-holy-ghost',
        'pd-novena-francis-xavier',
        'pd-novena-immaculate',
      ]) {
        final Devotion n = Devotions.byId(id)!;
        final int days = n.sections
            .where(
              (DevotionSection s) => RegExp(
                r'\b(First|Second|Third|Fourth|Fifth|Sixth|Seventh|Eighth|Ninth) day',
                caseSensitive: false,
              ).hasMatch(s.heading),
            )
            .length;
        expect(days, 9, reason: id);
      }
    });

    test(
      'Litany of Loreto is the 1889 text with later additions noted, not inserted',
      () {
        final Devotion l = Devotions.byId('pd-litany-loreto')!;
        final String t = textOf(l);
        expect(t, contains('Queen of the most holy Rosary, pray for us.'));
        expect(t, isNot(contains('Queen of Peace, pray for us.')));
        expect(l.note, contains('Queen of Peace (1917)'));
        expect(Devotions.byId('pd-litany-saints')!.excerpt, isTrue);
      },
    );

    testWidgets('devotions are part of Prayer Life Complete', (
      WidgetTester tester,
    ) async {
      expect(Devotions.requiresComplete, isTrue);
      Entitlement.instance.debugSet(complete: false);
      addTearDown(Entitlement.instance.debugReset);
      await tester.pumpWidget(const MaterialApp(home: DevotionsScreen()));
      expect(
        find.byKey(const Key('devotion-lock-pd-stations')),
        findsOneWidget,
      );
      expect(DevotionsScreen.locked, isTrue);
      Entitlement.instance.debugSet(complete: true);
      await tester.pump();
      expect(find.byKey(const Key('devotion-lock-pd-stations')), findsNothing);
      expect(DevotionsScreen.locked, isFalse);
    });

    testWidgets('list shows sources and the English-only notice', (
      WidgetTester tester,
    ) async {
      Entitlement.instance.debugSet(complete: true);
      addTearDown(Entitlement.instance.debugReset);
      UiCopy.debugSystemCode = 'es';
      await tester.pumpWidget(const MaterialApp(home: DevotionsScreen()));
      expect(find.byKey(const Key('devotions-english-only')), findsOneWidget);
      expect(find.textContaining('No procede del libro'), findsWidgets);
      await tester.tap(find.byKey(const Key('devotion-pd-stations')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('devotion-detail-pd-stations')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('devotion-source')), findsOneWidget);
    });
  });
}
