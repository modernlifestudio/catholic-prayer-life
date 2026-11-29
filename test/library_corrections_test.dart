import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String blob;
  late List<dynamic> prayers;

  setUpAll(() {
    final String raw =
        File('assets/data/book_prayers.json').readAsStringSync();
    final Map<String, dynamic> data =
        jsonDecode(raw) as Map<String, dynamic>;
    prayers = data['prayers'] as List<dynamic>;
    blob = raw;
  });

  test('known typographical errors from the uncorrected book are gone', () {
    expect(blob.contains('sanctifier nomen tuum'), isFalse);
    expect(blob.contains('sanctificetur nomen tuum'), isTrue);
    expect(blob.contains('ones forehead'), isFalse);
    expect(blob.contains('both shoulder,'), isFalse);
    expect(blob.contains('one’s forehead, torso and both shoulders'), isTrue);
    expect(blob.contains('1.The Apostles'), isFalse);
    expect(blob.contains('"title": "The Apostles’ Creed"'), isTrue);
    expect(blob.contains('1.The Nicene'), isFalse);
    expect(blob.contains('"title": "The Nicene Creed"'), isTrue);
    expect(blob.contains('detail into the rosary'), isFalse);
    expect(blob.contains('pray the rosary properly'), isFalse);
    expect(blob.contains('prayed to the Rosary'), isFalse);
    expect(blob.contains('Veni Sancte piritus'), isFalse);
    expect(blob.contains('Sequence Prayer (Veni Sancte Spiritus'), isTrue);
  });

  test('the library still has 729 prayer units with non-empty text', () {
    expect(prayers, hasLength(729));
    for (final dynamic row in prayers) {
      final Map<String, dynamic> p = row as Map<String, dynamic>;
      expect((p['text'] as String?)?.trim(), isNotEmpty, reason: p['id'] as String?);
    }
  });
}
