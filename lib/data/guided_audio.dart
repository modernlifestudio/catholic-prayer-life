import '../core/s12.dart';
import '../models/prayer.dart';
import 'human_voice.dart';
import 'prayer_repository.dart';
import 'rights_flags.dart';
import 'rosary.dart';

/// The guided audio prayers: the Rosary, Night Prayer and prayers for sleep.
enum GuidedAudioKind {
  rosary('rosary'),
  nightPrayer('night-prayer'),
  sleep('sleep');

  const GuidedAudioKind(this.slug);

  /// The last part of the deep link, e.g. audio/night-prayer.
  final String slug;

  static GuidedAudioKind? fromSlug(String? slug) {
    for (final GuidedAudioKind k in GuidedAudioKind.values) {
      if (k.slug == slug) return k;
    }
    return null;
  }
}

/// One spoken part of a guided audio prayer.
class GuidedCue {
  const GuidedCue({
    required this.asset,
    required this.label,
    required this.text,
    required this.pauseMs,
    this.decade,
    this.bead,
  });

  /// Bundled recording.
  final String asset;

  /// Short heading shown while it plays, e.g. "Hail Mary".
  final String label;

  /// The words being prayed, shown under the heading.
  final String text;

  /// Silence after this part, in whole seconds.
  final int pauseMs;

  /// Rosary decade (1-5) and Hail Mary bead (1-10), where they apply.
  final int? decade;
  final int? bead;
}

/// Builds the playlists for guided audio.
///
/// The prayers reuse the app's bundled natural-voice recordings, and only
/// when the recording matches the prayer's current English words
/// ([HumanVoice.clipFor]). Lines those recordings do not cover (mystery
/// announcements, introductions, closings and the Compline responsory in the
/// app's own translation from the Latin) are in assets/audio/guided/.
class GuidedAudio {
  const GuidedAudio._();

  static const String dir = 'assets/audio/guided';
  static const String silenceAsset = '$dir/silence.m4a';

  /// Pauses between parts, in seconds.
  static const int rosaryPause = 1;
  static const int nightPause = 3;
  static const int sleepPause = 5;

  /// Sleep timer choices, in minutes. Null means no timer.
  static const List<int?> sleepTimerChoices = <int?>[null, 10, 20, 30, 45, 60];

  static String guided(String id) => '$dir/$id.m4a';

  static Prayer? _book(String id) {
    for (final Prayer p in PrayerRepository.allPrayers) {
      if (p.bookId == id) return p;
    }
    return null;
  }

  /// The bundled recording and English words of book prayer [id], or null
  /// when there is no matching recording or the prayer is rights-flagged.
  static ({String asset, String text})? bookClip(String id) {
    if (isRightsFlagged(id)) return null;
    final Prayer? found = _book(id);
    if (found == null) return null;
    // The recordings are English, so use the book's English words even when
    // the app is in another language.
    final Prayer p = found.contentLanguage == 'en'
        ? found
        : Prayer(
            title: found.title,
            attribution: found.attribution,
            paragraphs: found.paragraphs,
            aboutText: found.aboutText,
            category: found.category,
            excerpt: found.excerpt,
            bookId: found.bookId,
          );
    final VoiceClip? clip = HumanVoice.clipFor(p);
    if (clip == null) return null;
    return (asset: clip.asset, text: p.paragraphs.join('\n\n'));
  }

  static List<GuidedCue> cues(
    GuidedAudioKind kind, {
    MysterySet? mysteries,
    DateTime? now,
  }) => switch (kind) {
    GuidedAudioKind.rosary => rosary(
      mysteries ?? Rosary.forDay(now ?? DateTime.now()),
    ),
    GuidedAudioKind.nightPrayer => nightPrayer(),
    GuidedAudioKind.sleep => sleep(),
  };

  static const Map<MysterySet, String> _setClip = <MysterySet, String>{
    MysterySet.joyful: 'ga-set-joyful',
    MysterySet.luminous: 'ga-set-luminous',
    MysterySet.sorrowful: 'ga-set-sorrowful',
    MysterySet.glorious: 'ga-set-glorious',
  };

  static const Map<MysterySet, String> _setLetter = <MysterySet, String>{
    MysterySet.joyful: 'j',
    MysterySet.luminous: 'l',
    MysterySet.sorrowful: 's',
    MysterySet.glorious: 'g',
  };

  static const List<String> _ordinals = <String>[
    'First',
    'Second',
    'Third',
    'Fourth',
    'Fifth',
  ];

  /// The English announcement of mystery [d] (1-5) of [set].
  static String mysteryAnnouncement(MysterySet set, int d) {
    final String adjective = switch (set) {
      MysterySet.joyful => 'Joyful',
      MysterySet.luminous => 'Luminous',
      MysterySet.sorrowful => 'Sorrowful',
      MysterySet.glorious => 'Glorious',
    };
    final Mystery m = Rosary.mysteries[set]![d - 1];
    return 'The ${_ordinals[d - 1]} $adjective Mystery: ${_englishName(m.key)}.';
  }

  static const Map<String, String> _names = <String, String>{
    'j1': 'the Annunciation',
    'j2': 'the Visitation',
    'j3': 'the Nativity',
    'j4': 'the Presentation in the Temple',
    'j5': 'the Finding in the Temple',
    'l1': 'the Baptism of the Lord',
    'l2': 'the Wedding at Cana',
    'l3': 'the Proclamation of the Kingdom',
    'l4': 'the Transfiguration',
    'l5': 'the Institution of the Eucharist',
    's1': 'the Agony in the Garden',
    's2': 'the Scourging at the Pillar',
    's3': 'the Crowning with Thorns',
    's4': 'the Carrying of the Cross',
    's5': 'the Crucifixion',
    'g1': 'the Resurrection',
    'g2': 'the Ascension',
    'g3': 'the Descent of the Holy Spirit',
    'g4': 'the Assumption of Mary',
    'g5': 'the Coronation of Mary',
  };

  static String _englishName(String key) => _names[key] ?? key;

  /// The Rosary for [set], in the same order as the guided Rosary screen.
  static List<GuidedCue> rosary(MysterySet set) {
    final List<GuidedCue> out = <GuidedCue>[];
    void narration(String id, String label, String text, {int? decade}) {
      out.add(
        GuidedCue(
          asset: guided(id),
          label: label,
          text: text,
          pauseMs: rosaryPause * 1000,
          decade: decade,
        ),
      );
    }

    void prayer(String id, String label, {int? decade, int? bead}) {
      final ({String asset, String text})? c = bookClip(id);
      if (c == null) return;
      out.add(
        GuidedCue(
          asset: c.asset,
          label: label,
          text: c.text,
          pauseMs: rosaryPause * 1000,
          decade: decade,
          bead: bead,
        ),
      );
    }

    final String setName = _englishSet(set);
    narration(
      'ga-rosary-intro',
      'The Holy Rosary',
      'Let us pray the Holy Rosary.',
    );
    narration(_setClip[set]!, setName, '$setName.');
    prayer('cpl-0001', 'The Sign of the Cross');
    prayer('cpl-0014', 'The Apostles\u2019 Creed');
    prayer('cpl-0007', 'Our Father');
    for (int i = 0; i < 3; i++) {
      prayer('cpl-0004', 'Hail Mary');
    }
    prayer('cpl-0011', 'Glory Be');
    for (int d = 1; d <= 5; d++) {
      final Mystery m = Rosary.mysteries[set]![d - 1];
      final String title = '${S12.t('ord$d')} mystery: ${S12.t(m.key)}';
      narration(
        'ga-${_setLetter[set]}$d',
        title,
        mysteryAnnouncement(set, d),
        decade: d,
      );
      prayer('cpl-0007', 'Our Father', decade: d);
      for (int b = 1; b <= 10; b++) {
        prayer('cpl-0004', 'Hail Mary', decade: d, bead: b);
      }
      prayer('cpl-0011', 'Glory Be', decade: d);
      prayer('cpl-0013', 'The Fatima Prayer', decade: d);
    }
    prayer('cpl-0019', 'Hail, Holy Queen');
    prayer('cpl-0020', 'The Concluding Prayer');
    prayer('cpl-0001', 'The Sign of the Cross');
    return out;
  }

  static String _englishSet(MysterySet set) => switch (set) {
    MysterySet.joyful => 'The Joyful Mysteries',
    MysterySet.luminous => 'The Luminous Mysteries',
    MysterySet.sorrowful => 'The Sorrowful Mysteries',
    MysterySet.glorious => 'The Glorious Mysteries',
  };

  /// Compline responsory and antiphon, the app's own translation from the
  /// Latin (as shown for cpl-0135).
  static const String complineResponsory =
      'Into Your hands, O Lord, I commend my spirit. '
      'You have redeemed us, O Lord, God of truth. '
      'Keep us, O Lord, as the apple of Your eye; protect us under the shadow of Your wings. '
      'Save us, O Lord, while we are awake, and guard us while we sleep, that we may keep watch with Christ and rest in peace. Amen.';

  /// The traditional blessing at the end of Compline.
  static const String complineBlessing =
      'May the Lord grant us a quiet night and a perfect end. Amen.';

  static List<GuidedCue> nightPrayer() {
    final List<GuidedCue> out = <GuidedCue>[];
    void narration(String id, String label, String text) => out.add(
      GuidedCue(
        asset: guided(id),
        label: label,
        text: text,
        pauseMs: nightPause * 1000,
      ),
    );
    void prayer(String id, String label) {
      final ({String asset, String text})? c = bookClip(id);
      if (c == null) return;
      out.add(
        GuidedCue(
          asset: c.asset,
          label: label,
          text: c.text,
          pauseMs: nightPause * 1000,
        ),
      );
    }

    narration(
      'ga-night-intro',
      'Night Prayer',
      'Night Prayer. Let us end the day in the presence of God.',
    );
    prayer('cpl-0001', 'The Sign of the Cross');
    narration('ga-compline-responsory', 'Compline', complineResponsory);
    prayer('cpl-0131', 'Psalms 138 and 4');
    prayer('cpl-0099', 'Canticle of Simeon');
    prayer('cpl-0130', 'Night Prayer of St Augustine');
    prayer('cpl-0132', 'Evening Offering');
    prayer('cpl-0295', 'Evening Prayer for Safe Rest');
    narration('ga-night-close', 'Blessing', complineBlessing);
    prayer('cpl-0001', 'The Sign of the Cross');
    return out;
  }

  static List<GuidedCue> sleep() {
    final List<GuidedCue> out = <GuidedCue>[];
    void narration(String id, String label, String text) => out.add(
      GuidedCue(
        asset: guided(id),
        label: label,
        text: text,
        pauseMs: sleepPause * 1000,
      ),
    );
    void prayer(String id, String label) {
      final ({String asset, String text})? c = bookClip(id);
      if (c == null) return;
      out.add(
        GuidedCue(
          asset: c.asset,
          label: label,
          text: c.text,
          pauseMs: sleepPause * 1000,
        ),
      );
    }

    narration(
      'ga-sleep-intro',
      'Prayers for sleep',
      'Prayers for sleep. Settle in, breathe slowly, and rest in God\u2019s care.',
    );
    prayer('cpl-0001', 'The Sign of the Cross');
    prayer('cpl-0132', 'Evening Offering');
    prayer('cpl-0133', 'Prayer for Peaceful Sleep');
    prayer('cpl-0134', 'Prayer to St Joseph for Peaceful Rest');
    prayer('cpl-0576', 'Intention Before Sleep');
    prayer('cpl-0130', 'Night Prayer of St Augustine');
    prayer('cpl-0295', 'Evening Prayer for Safe Rest');
    prayer('cpl-0131', 'Psalms 138 and 4');
    narration(
      'ga-sleep-close',
      'Rest',
      'Rest now in the peace of Christ. Amen.',
    );
    return out;
  }

  /// Every bundled asset a playlist uses, including the silence.
  static Set<String> assetsOf(List<GuidedCue> cues) => <String>{
    silenceAsset,
    for (final GuidedCue c in cues) c.asset,
  };
}
