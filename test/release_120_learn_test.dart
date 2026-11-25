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

  test('examination and teaching pages are ON for 1.2.0 (sourced, Tom 25 Nov 13:50)', () {
    expect(FeatureFlags.examination, isTrue);
    expect(FeatureFlags.learnPages, isTrue);
    expect(LearnPages.visible.length, LearnPages.all.length);
  });

  test('every page links its sources and belongs to a hub', () {
    for (final LearnPage p in LearnPages.all) {
      expect(p.sources, isNotEmpty, reason: p.id);
      expect(<String>['pray', 'prepare', 'family', 'remember'], contains(p.hub));
      for (final List<String> s in p.sources) {
        expect(s[1], startsWith('https://'));
      }
    }
    for (final String hub in <String>['prepare', 'family', 'remember']) {
      expect(LearnPages.inHub(hub), isNotEmpty, reason: hub);
    }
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

  test('the sources list matches the shipped JSON', () {
    final File f = File('/workspace/aso/priest-review-1.2.0.md');
    if (!f.existsSync()) return; // Only on the build box.
    final String md = f.readAsStringSync();
    for (final LearnPage p in LearnPages.all) {
      expect(md, contains(p.title));
      for (final List<String> s in p.sources) {
        expect(md, contains(s[1]));
      }
    }
  });

  testWidgets('a page renders with its not-from-the-book label', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: LearnPageScreen(page: LearnPages.all.first)));
    expect(find.textContaining('Written for Prayer Life'), findsOneWidget);
  });
}
