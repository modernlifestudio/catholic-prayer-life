import '../core/s12.dart';
import '../core/ui_copy.dart';
import '../models/prayer.dart';
import 'prayer_l10n.dart';
import 'prayer_repository.dart';

enum MysterySet { joyful, luminous, sorrowful, glorious }

class Mystery {
  const Mystery(this.key, this.scripture);

  /// Key into the 1.2.0 strings (j1…g5).
  final String key;

  /// Where the mystery is told. Null where it rests on Tradition rather than
  /// a Gospel narrative; [note] then says so.
  final String? scripture;

  String get name => S12.t(key);

  static const Map<String, List<String>> _books = <String, List<String>>{
    // en: es, fr, pt, it
    'Luke': <String>['Lucas', 'Luc', 'Lucas', 'Luca'],
    'Matthew': <String>['Mateo', 'Matthieu', 'Mateus', 'Matteo'],
    'Mark': <String>['Marcos', 'Marc', 'Marcos', 'Marco'],
    'John': <String>['Juan', 'Jean', 'João', 'Giovanni'],
    'Acts': <String>['Hechos', 'Actes', 'Atos', 'Atti'],
    'Revelation': <String>['Apocalipsis', 'Apocalypse', 'Apocalipse', 'Apocalisse'],
  };

  /// The reference with the book name in the app's language.
  String? get scriptureShown {
    final String? ref = scripture;
    if (ref == null) return null;
    const List<String> order = <String>['es', 'fr', 'pt', 'it'];
    final int lang = order.indexOf(UiCopy.code);
    if (lang < 0) return ref;
    String out = ref;
    for (final MapEntry<String, List<String>> b in _books.entries) {
      out = out.replaceFirst(b.key, b.value[lang]);
    }
    return out;
  }
}

class RosaryStep {
  const RosaryStep({
    required this.label,
    required this.text,
    this.decade,
    this.bead,
    this.mystery,
    this.inEnglish = false,
  });

  final String label;
  final String text;

  /// 1-5 inside a decade.
  final int? decade;

  /// 1-10 for the Hail Marys of a decade.
  final int? bead;
  final Mystery? mystery;

  /// The words are shown in the book's English in a non-English UI.
  final bool inEnglish;
}

/// A guided Rosary built only from the book's own prayers (Essential
/// prayers chapter). The order is the common Latin-rite form; the mysteries
/// for each weekday follow St John Paul II, Rosarium Virginis Mariae, 38.
class Rosary {
  const Rosary._();

  static const Map<MysterySet, List<Mystery>> mysteries = <MysterySet, List<Mystery>>{
    MysterySet.joyful: <Mystery>[
      Mystery('j1', 'Luke 1:26–38'),
      Mystery('j2', 'Luke 1:39–56'),
      Mystery('j3', 'Luke 2:1–20'),
      Mystery('j4', 'Luke 2:22–38'),
      Mystery('j5', 'Luke 2:41–52'),
    ],
    MysterySet.luminous: <Mystery>[
      Mystery('l1', 'Matthew 3:13–17'),
      Mystery('l2', 'John 2:1–11'),
      Mystery('l3', 'Mark 1:14–15'),
      Mystery('l4', 'Luke 9:28–36'),
      Mystery('l5', 'Luke 22:14–20'),
    ],
    MysterySet.sorrowful: <Mystery>[
      Mystery('s1', 'Luke 22:39–46'),
      Mystery('s2', 'John 19:1'),
      Mystery('s3', 'Matthew 27:27–31'),
      Mystery('s4', 'John 19:16–17'),
      Mystery('s5', 'Luke 23:33–46'),
    ],
    MysterySet.glorious: <Mystery>[
      Mystery('g1', 'Luke 24:1–12'),
      Mystery('g2', 'Acts 1:6–11'),
      Mystery('g3', 'Acts 2:1–13'),
      // The Assumption and the Coronation are not Gospel narratives.
      Mystery('g4', null),
      Mystery('g5', 'cf. Revelation 12:1'),
    ],
  };

  static String setName(MysterySet set) => S12.t(switch (set) {
    MysterySet.joyful => 'mJoyful',
    MysterySet.luminous => 'mLuminous',
    MysterySet.sorrowful => 'mSorrowful',
    MysterySet.glorious => 'mGlorious',
  });

  /// Monday and Saturday joyful, Tuesday and Friday sorrowful, Wednesday and
  /// Sunday glorious, Thursday luminous (Rosarium Virginis Mariae, 38).
  static MysterySet forDay(DateTime day) => switch (day.weekday) {
    DateTime.monday || DateTime.saturday => MysterySet.joyful,
    DateTime.tuesday || DateTime.friday => MysterySet.sorrowful,
    DateTime.thursday => MysterySet.luminous,
    _ => MysterySet.glorious,
  };

  static Prayer? _book(String id) {
    for (final Prayer p in PrayerRepository.allPrayers) {
      if (p.bookId == id) return p;
    }
    return null;
  }

  static ({String text, bool inEnglish})? _words(String id) {
    final Prayer? p = _book(id);
    if (p == null) return null;
    final Prayer shown = PrayerL10n.shown(p);
    String text = shown.paragraphs.join('\n\n');
    // The book prints a heading line above the Our Father.
    if (id == 'cpl-0007') {
      text = shown.paragraphs
          .where((String s) => s.trim() != p.title.trim() && s.trim() != 'The Our Father')
          .join('\n');
    }
    return (
      text: text,
      inEnglish: UiCopy.code != 'en' && !PrayerL10n.isTranslated(p),
    );
  }

  static const Map<String, String> _salveOpening = <String, String>{
    'en': 'Hail, holy Queen, Mother of Mercy',
    'es': 'Dios te salve, Reina',
    'fr': 'Salut, ô Reine',
    'pt': 'Salve, Rainha',
    'it': 'Salve, Regina, Madre di misericordia',
  };

  /// The full Hail, Holy Queen, which the book prints inside its Rosary
  /// entry (cpl-0019); cpl-0006 is printed as an excerpt.
  static ({String text, bool inEnglish})? salve() {
    final ({String text, bool inEnglish})? w = _words('cpl-0019');
    if (w == null) return null;
    final String lang = w.inEnglish ? 'en' : UiCopy.code;
    final String opening = _salveOpening[lang] ?? _salveOpening['en']!;
    final int at = w.text.lastIndexOf(opening);
    if (at < 0) return null;
    return (text: w.text.substring(at).trim(), inEnglish: w.inEnglish);
  }

  /// Every step of the Rosary for [set], in order.
  static List<RosaryStep> steps(MysterySet set) {
    final List<RosaryStep> out = <RosaryStep>[];
    void add(String label, ({String text, bool inEnglish})? w,
        {int? decade, int? bead, Mystery? mystery}) {
      if (w == null) return;
      out.add(RosaryStep(
        label: label,
        text: w.text,
        decade: decade,
        bead: bead,
        mystery: mystery,
        inEnglish: w.inEnglish,
      ));
    }

    final ({String text, bool inEnglish})? hail = _words('cpl-0004');
    final ({String text, bool inEnglish})? father = _words('cpl-0007');
    final ({String text, bool inEnglish})? glory = _words('cpl-0011');
    final ({String text, bool inEnglish})? fatima = _words('cpl-0013');

    add(S12.t('stepSign'), _words('cpl-0001'));
    add(S12.t('stepCreed'), _words('cpl-0014'));
    add(S12.t('stepOurFather'), father);
    add(S12.t('stepHailFaith'), hail);
    add(S12.t('stepHailHope'), hail);
    add(S12.t('stepHailCharity'), hail);
    add(S12.t('stepGlory'), glory);

    final List<Mystery> ms = mysteries[set]!;
    for (int d = 1; d <= 5; d++) {
      final Mystery m = ms[d - 1];
      final String title = S12.t('stepMystery', <Object>[S12.t('ord$d'), m.name]);
      add('$title · ${S12.t('stepOurFather')}', father, decade: d, mystery: m);
      for (int b = 1; b <= 10; b++) {
        add(S12.t('stepHailMary'), hail, decade: d, bead: b, mystery: m);
      }
      add(S12.t('stepGlory'), glory, decade: d, mystery: m);
      add(S12.t('stepFatima'), fatima, decade: d, mystery: m);
    }
    add(S12.t('stepSalve'), salve());
    add(S12.t('stepClosing'), _words('cpl-0020'));
    add(S12.t('stepSign'), _words('cpl-0001'));
    return out;
  }
}
