// Writes tool/watch/demo_payload.json: the real phone-to-watch payload
// (WatchSync.payload) for a store-screenshot week, so the cloud build can
// seed the watch simulator, which has no paired phone. Run with
// `flutter test tool/watch/make_demo_payload_test.dart`. Not part of the app.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:catholic_prayer/core/ui_copy.dart';
import 'package:catholic_prayer/data/book_corpus.dart';
import 'package:catholic_prayer/data/prayer_l10n.dart';
import 'package:catholic_prayer/data/prayer_repository.dart';
import 'package:catholic_prayer/data/watch_sync.dart';
import 'package:catholic_prayer/models/intention.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('write demo payload', () {
    PrayerRepository.install(
        BookCorpus.parse(File('assets/data/book_prayers.json').readAsStringSync()));
    PrayerL10n.install(File('assets/data/prayers_l10n.json').readAsStringSync());
    // ignore: invalid_use_of_visible_for_testing_member
    UiCopy.debugSystemCode = 'en';
    final Map<String, Object?> p = WatchSync.payload(
      now: DateTime(2026, 11, 25, 9),
      intentions: <Intention>[
        Intention(name: 'Mum'),
        Intention(name: 'Peace in the world'),
        Intention(name: 'James, recovering'),
      ],
      complete: true,
    );
    File('tool/watch/demo_payload.json')
        .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(p));
  });
}
