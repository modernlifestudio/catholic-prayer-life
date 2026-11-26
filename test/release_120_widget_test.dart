import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Static checks on the WidgetKit extension. The widget itself is Swift and
/// is not run here (untested on device and simulator).
void main() {
  final String swift = File('ios/PrayerLifeWidget/WidgetTexts.swift').readAsStringSync();
  final String pbx = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();

  test('widget target is in the project, embedded in Runner, with its own bundle id', () {
    expect(pbx, contains('PrayerLifeWidget.appex in Embed Foundation Extensions'));
    expect(pbx, contains('PRODUCT_BUNDLE_IDENTIFIER = com.modernlife.catholicPrayer.widget;'));
    expect(File('ios/PrayerLifeWidget/Info.plist').readAsStringSync(),
        contains('com.apple.widgetkit-extension'));
  });

  test('bundled texts match the app data (regenerate with tool/widget/gen_widget_texts.py)', () {
    final Map<String, dynamic> book = <String, dynamic>{
      for (final dynamic p in (jsonDecode(File('assets/data/book_prayers.json').readAsStringSync())
          as Map<String, dynamic>)['prayers'] as List<dynamic>)
        (p as Map<String, dynamic>)['id'] as String: p,
    };
    final Map<String, dynamic> l10n =
        jsonDecode(File('assets/data/prayers_l10n.json').readAsStringSync()) as Map<String, dynamic>;
    for (final String id in <String>['cpl-0077', 'cpl-0132']) {
      expect(swift, contains('title: "${book[id]['title']}"'));
      for (final String lang in <String>['es', 'fr', 'pt', 'it']) {
        final Map<String, dynamic>? e = (l10n[lang] as Map<String, dynamic>)[id] as Map<String, dynamic>?;
        if (e != null) expect(swift, contains('title: "${e['title']}"'), reason: '$lang $id');
      }
    }
    // Only the opening is bundled: no full prayer text (both are Complete prayers).
    expect(swift, isNot(contains('reunion of all Christians')));
    expect(RegExp(r'note: "Tradu').allMatches(swift), isEmpty);
    expect(swift, isNot(contains('Traducción automática')));
    expect(swift, isNot(contains('Traduction automatique')));
    expect(swift, isNot(contains('Tradução automática')));
    expect(swift, isNot(contains('Traduzione automatica')));
  });
}
