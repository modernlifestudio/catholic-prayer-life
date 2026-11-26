import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<String> langs = <String>['en', 'es', 'fr', 'pt', 'it'];

  List<String> bundleLocalizations(String path) {
    final String text = File(path).readAsStringSync();
    final int start = text.indexOf('<key>CFBundleLocalizations</key>');
    expect(start, isNonNegative, reason: '$path has no CFBundleLocalizations');
    final int arrayStart = text.indexOf('<array>', start);
    final int arrayEnd = text.indexOf('</array>', arrayStart);
    final String body = text.substring(arrayStart, arrayEnd);
    return RegExp(r'<string>([^<]+)</string>')
        .allMatches(body)
        .map((Match m) => m.group(1)!)
        .toList();
  }

  test('the iOS app, watch and widget declare en, es, fr, pt and it', () {
    for (final String path in <String>[
      'ios/Runner/Info.plist',
      'ios/PrayerLifeWatch/Info.plist',
      'ios/PrayerLifeWidget/Info.plist',
    ]) {
      expect(File(path).readAsStringSync(), contains('CFBundleDevelopmentRegion'));
      expect(bundleLocalizations(path), langs, reason: path);
    }
  });

  test("Xcode knownRegions lists those languages", () {
    final String text = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    final RegExpMatch match = RegExp(r'knownRegions = \((.*?)\);', dotAll: true).firstMatch(text)!;
    final List<String> regions = RegExp(r'\b([A-Za-z]+)\b')
        .allMatches(match.group(1)!)
        .map((Match m) => m.group(1)!)
        .toList();
    expect(regions, containsAll(<String>['Base', ...langs]));
  });

  test('each language has an InfoPlist.strings in the app, watch and widget', () {
    for (final String folder in <String>[
      'ios/Runner',
      'ios/PrayerLifeWatch',
      'ios/PrayerLifeWidget',
    ]) {
      for (final String lang in langs) {
        expect(
          File('$folder/$lang.lproj/InfoPlist.strings').existsSync(),
          isTrue,
          reason: '$folder $lang',
        );
      }
    }
  });
}
