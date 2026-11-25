import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catholic_prayer/core/feature_flags.dart';
import 'package:catholic_prayer/data/learn_pages.dart';
import 'package:catholic_prayer/screens/learn_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    LearnPages.install(File('assets/data/learn_pages.json').readAsStringSync());
  });

  test('examination and teaching pages are OFF for release', () {
    expect(FeatureFlags.examination, isFalse);
    expect(FeatureFlags.learnPages, isFalse);
    expect(LearnPages.visible, isEmpty);
  });

  test('content: ten commandments plus precepts, every section referenced', () {
    final LearnPage exam = LearnPages.all.firstWhere((LearnPage p) => p.isExamination);
    expect(exam.sections.length, 11);
    for (final LearnSection s in exam.sections) {
      expect(s.refs, startsWith('CCC '), reason: s.heading);
      expect(s.paragraphs, isNotEmpty);
    }
    expect(LearnPages.all.map((LearnPage p) => p.id),
        containsAll(<String>['learn-rosary', 'learn-holy-days', 'learn-candles']));
  });

  test('the priest-review export matches the shipped JSON', () {
    final File f = File('/workspace/aso/priest-review-1.2.0.md');
    if (!f.existsSync()) return; // Only on the build box.
    final String md = f.readAsStringSync();
    for (final LearnPage p in LearnPages.all) {
      for (final LearnSection s in p.sections) {
        for (final String x in s.paragraphs) {
          expect(md, contains(x));
        }
      }
    }
  });

  testWidgets('a page renders with its not-from-the-book label', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: LearnPageScreen(page: LearnPages.all.first)));
    expect(find.textContaining('Written for Prayer Life'), findsOneWidget);
  });
}
