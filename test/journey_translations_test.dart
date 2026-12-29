import 'package:flutter_test/flutter_test.dart';
import 'package:catholic_prayer/core/journey_text.dart';
import 'package:catholic_prayer/data/journeys.dart';

void main() {
  test('every journey text is available in all supported languages', () {
    final List<LocalizedJourneyText?> texts = <LocalizedJourneyText?>[
      ...JourneyStrings.all.values,
    ];
    void source(JourneySource? s) {
      if (s == null) return;
      texts.addAll(<LocalizedJourneyText?>[s.reference, s.quote]);
    }

    for (final JourneyDefinition d in Journeys.all) {
      texts.addAll(<LocalizedJourneyText?>[
        d.title,
        d.summary,
        d.intro,
        d.completion,
        d.optionPrompt,
      ]);
      source(d.source);
      for (final JourneySource s in d.additionalSources) {
        source(s);
      }
      for (final JourneyOption o in d.options) {
        texts.addAll(<LocalizedJourneyText?>[o.label, o.prayer]);
      }
      for (final JourneyDay day in <JourneyDay>[...d.days, ...d.restDays]) {
        texts.addAll(<LocalizedJourneyText?>[
          day.title,
          day.prayer,
          day.reflection,
          day.label,
        ]);
        source(day.source);
      }
    }
    for (final LocalizedJourneyText? t in texts) {
      if (t == null) continue;
      for (final String lang in <String>['en', 'es', 'fr', 'pt', 'it']) {
        expect(
          t[lang]?.trim() ?? '',
          isNotEmpty,
          reason: <String>[lang, t['en'] ?? ''].join(': '),
        );
      }
    }
  });
}
