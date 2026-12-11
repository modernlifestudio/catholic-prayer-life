import 'dart:convert';

import '../core/entitlement.dart';
import '../core/ui_copy.dart';
import '../models/prayer.dart';
import 'app_storage.dart';
import 'pray_with_me_text.dart';
import 'prayer_l10n.dart';
import 'prayer_repository.dart';
import 'spiritual_days.dart';

/// Where a source can be read in full.
class PwmLinks {
  const PwmLinks._();
  static const String catechism = 'https://www.vatican.va/archive/ENG0015/_INDEX.HTM';
  static const String bible = 'https://www.vatican.va/archive/ENG0839/_INDEX.HTM';
  static const String deiVerbum =
      'https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19651118_dei-verbum_en.html';
  static const String sacrosanctum =
      'https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19631204_sacrosanctum-concilium_en.html';
  static const String rosarium =
      'https://www.vatican.va/content/john-paul-ii/en/apost_letters/2002/documents/hf_jp-ii_apl_20021016_rosarium-virginis-mariae.html';
  static const String exercises = 'https://ccel.org/ccel/ignatius/exercises';
  static const String teresaLife = 'https://ccel.org/ccel/teresa/life';
}

/// How a piece of content is used.
enum PwmTreatment { paraphrased, quotedShort, original }

/// Review steps a module has passed (see docs/pray-with-me.md).
enum PwmReview { draft, sourceVerified, theologicallyReviewed, copyrightChecked, approved }

/// The structured source record every Pray with Me day carries.
class PwmSource {
  const PwmSource({
    required this.ccc,
    required this.scripture,
    this.document,
    this.documentUrl,
    this.suggestedPractice = false,
  });

  /// Catechism of the Catholic Church paragraph numbers or ranges.
  final List<String> ccc;

  /// Scripture references (cited, never quoted from a licensed translation).
  final List<String> scripture;

  /// A magisterial document or a public-domain spiritual classic.
  final String? document;
  final String? documentUrl;

  /// True when the day's exercise is a suggested practice, not Church teaching.
  final bool suggestedPractice;

  String get author => 'Holy See (Catechism of the Catholic Church, 2nd ed.)';
  String get cccUrl => PwmLinks.catechism;
  String get scriptureUrl => PwmLinks.bible;
  PwmTreatment get treatment => PwmTreatment.paraphrased;
  String get copyright =>
      'Teaching: original text written for Catholic Prayer Life, paraphrasing the cited sources with short quotations. Scripture: references only. Prayer: traditional text from the Catholic Prayers book (public domain).';
  List<PwmReview> get review => const <PwmReview>[
    PwmReview.sourceVerified,
    PwmReview.copyrightChecked,
  ];
}

class PwmDay {
  const PwmDay({
    required this.day,
    required this.stage,
    required this.prayerId,
    required this.source,
  });

  final int day;

  /// 1 to 5, following CCC 2558–2865.
  final int stage;

  /// Book prayer id (shown in the person's language).
  final String prayerId;
  final PwmSource source;

  String get id => 'pwm-${day.toString().padLeft(2, '0')}';

  List<String> get _t {
    final List<List<String>> l = pwmText[UiCopy.code] ?? pwmText['en']!;
    return l[day - 1];
  }

  String get title => _t[0];
  String get teaching => _t[1];
  String get reflection => _t[2];
  String get practice => PrayWithMe.practice(stage);

  /// Suggested silence for the day, in minutes (the person may choose).
  int get silenceMinutes => switch (stage) { 1 || 2 => 1, 3 => 3, _ => 2 };

  Prayer? get prayer {
    for (final Prayer p in PrayerRepository.allPrayers) {
      if (p.bookId == prayerId) return PrayerL10n.shown(p);
    }
    return null;
  }
}

/// Pray with Me: a 30-day guide to learning how to pray.
/// Progress is private, on the device (and iCloud when sync is on): only
/// which days were prayed, never a run of days or anything about days missed.
class PrayWithMe {
  const PrayWithMe._();

  static const String key = 'pray_with_me_v1';
  static const int freeDays = 3;
  static const int stageCount = 5;

  static String practice(int stage) {
    final Map<String, String> m = pwmPractice[UiCopy.code] ?? pwmPractice['en']!;
    return m['$stage'] ?? pwmPractice['en']!['$stage']!;
  }

  static const List<PwmDay> days = <PwmDay>[
    PwmDay(day: 1, stage: 1, prayerId: 'cpl-0011', source: PwmSource(ccc: <String>['2558–2565'], scripture: <String>['Lk 11:1', 'Jn 4:10'])),
    PwmDay(day: 2, stage: 1, prayerId: 'cpl-0001', source: PwmSource(ccc: <String>['2157', '2166'], scripture: <String>['Mt 28:19'])),
    PwmDay(day: 3, stage: 1, prayerId: 'cpl-0018', source: PwmSource(ccc: <String>['2562–2565'], scripture: <String>['Ps 46:10'], suggestedPractice: true)),
    PwmDay(day: 4, stage: 1, prayerId: 'cpl-0004', source: PwmSource(ccc: <String>['2700–2704'], scripture: <String>['Mt 6:7–9'])),
    PwmDay(day: 5, stage: 1, prayerId: 'cpl-0077', source: PwmSource(ccc: <String>['2697–2699'], scripture: <String>['Ps 5:3'], suggestedPractice: true)),
    PwmDay(day: 6, stage: 1, prayerId: 'cpl-0132', source: PwmSource(ccc: <String>['2697–2699'], scripture: <String>['Ps 141:2'], suggestedPractice: true)),
    PwmDay(day: 7, stage: 2, prayerId: 'cpl-0007', source: PwmSource(ccc: <String>['2759–2765', '2777–2802'], scripture: <String>['Lk 11:1–4', 'Mt 6:9'])),
    PwmDay(day: 8, stage: 2, prayerId: 'cpl-0007', source: PwmSource(ccc: <String>['2803–2827'], scripture: <String>['Mt 6:9–10'])),
    PwmDay(day: 9, stage: 2, prayerId: 'cpl-0007', source: PwmSource(ccc: <String>['2828–2845'], scripture: <String>['Mt 6:11–12', 'Mt 6:14–15'])),
    PwmDay(day: 10, stage: 2, prayerId: 'cpl-0007', source: PwmSource(ccc: <String>['2846–2856'], scripture: <String>['Mt 6:13', '1 Cor 10:13'])),
    PwmDay(day: 11, stage: 2, prayerId: 'cpl-0091', source: PwmSource(ccc: <String>['2585–2589'], scripture: <String>['Ps 23'])),
    PwmDay(day: 12, stage: 2, prayerId: 'cpl-0533', source: PwmSource(ccc: <String>['2653–2654', '2708'], scripture: <String>['Heb 4:12'], document: 'Second Vatican Council, Dei Verbum 25', documentUrl: PwmLinks.deiVerbum, suggestedPractice: true)),
    PwmDay(day: 13, stage: 3, prayerId: 'cpl-0009', source: PwmSource(ccc: <String>['2705–2706'], scripture: <String>['Lk 2:19'])),
    PwmDay(day: 14, stage: 3, prayerId: 'cpl-0011', source: PwmSource(ccc: <String>['2705–2708'], scripture: <String>['Ps 1:2'], suggestedPractice: true)),
    PwmDay(day: 15, stage: 3, prayerId: 'cpl-0018', source: PwmSource(ccc: <String>['2709–2719'], scripture: <String>['Ps 27:4'])),
    PwmDay(day: 16, stage: 3, prayerId: 'cpl-0093', source: PwmSource(ccc: <String>['2707'], scripture: <String>['Mt 8:23–27'], document: 'St Ignatius of Loyola, Spiritual Exercises 121–126 (public domain)', documentUrl: PwmLinks.exercises, suggestedPractice: true)),
    PwmDay(day: 17, stage: 3, prayerId: 'cpl-0062', source: PwmSource(ccc: <String>['2709–2711'], scripture: <String>['Lk 10:38–42'], document: 'St Teresa of Ávila, The Life, ch. 8 (public domain)', documentUrl: PwmLinks.teresaLife, suggestedPractice: true)),
    PwmDay(day: 18, stage: 3, prayerId: 'cpl-0004', source: PwmSource(ccc: <String>['971', '2678', '2708'], scripture: <String>['Lk 1:26–38'], document: 'St John Paul II, Rosarium Virginis Mariae 1, 19', documentUrl: PwmLinks.rosarium)),
    PwmDay(day: 19, stage: 4, prayerId: 'cpl-0018', source: PwmSource(ccc: <String>['2729'], scripture: <String>['Mt 6:21'])),
    PwmDay(day: 20, stage: 4, prayerId: 'cpl-0043', source: PwmSource(ccc: <String>['2731'], scripture: <String>['Jn 12:24'])),
    PwmDay(day: 21, stage: 4, prayerId: 'cpl-0497', source: PwmSource(ccc: <String>['2732–2733'], scripture: <String>['Mk 9:24'])),
    PwmDay(day: 22, stage: 4, prayerId: 'cpl-0126', source: PwmSource(ccc: <String>['2734–2741'], scripture: <String>['Lk 11:9–13', 'Rom 8:26'])),
    PwmDay(day: 23, stage: 4, prayerId: 'cpl-0005', source: PwmSource(ccc: <String>['2742–2745'], scripture: <String>['Lk 18:1', '1 Thess 5:17'])),
    PwmDay(day: 24, stage: 4, prayerId: 'cpl-0016', source: PwmSource(ccc: <String>['1454'], scripture: <String>['Ps 139:23–24'], document: 'St Ignatius of Loyola, Spiritual Exercises 43 (public domain)', documentUrl: PwmLinks.exercises, suggestedPractice: true)),
    PwmDay(day: 25, stage: 5, prayerId: 'cpl-0571', source: PwmSource(ccc: <String>['2697–2699', '1174–1178'], scripture: <String>['Ps 119:164'], document: 'Second Vatican Council, Sacrosanctum Concilium 84', documentUrl: PwmLinks.sacrosanctum)),
    PwmDay(day: 26, stage: 5, prayerId: 'cpl-0626', source: PwmSource(ccc: <String>['2629–2636'], scripture: <String>['1 Tim 2:1–2'])),
    PwmDay(day: 27, stage: 5, prayerId: 'cpl-0602', source: PwmSource(ccc: <String>['2637–2638'], scripture: <String>['1 Thess 5:18'])),
    PwmDay(day: 28, stage: 5, prayerId: 'cpl-0601', source: PwmSource(ccc: <String>['2639–2643'], scripture: <String>['Ps 150'])),
    PwmDay(day: 29, stage: 5, prayerId: 'cpl-0012', source: PwmSource(ccc: <String>['2096–2097', '2626–2628'], scripture: <String>['Jn 4:23–24'])),
    PwmDay(day: 30, stage: 5, prayerId: 'cpl-0007', source: PwmSource(ccc: <String>['2659', '2697'], scripture: <String>['Mt 6:6', 'Jn 15:4'], suggestedPractice: true)),
  ];

  static List<PwmDay> inStage(int stage) =>
      <PwmDay>[for (final PwmDay d in days) if (d.stage == stage) d];

  static bool isFree(int day) => day <= freeDays;

  static bool isOpen(int day) => isFree(day) || Entitlement.instance.isComplete;

  /// Prayed days, as day numbers.
  static Set<int> completed() {
    final String? raw = AppStorage.rawPref(key) ?? AppStorage.getStr(key);
    if (raw == null) return <int>{};
    try {
      final Object? list = jsonDecode(raw);
      if (list is! List) return <int>{};
      final Set<int> out = <int>{};
      for (final Object? o in list) {
        if (o is Map && o['id'] is String) {
          final int? n = int.tryParse((o['id'] as String).replaceFirst('pwm-', ''));
          if (n != null && n >= 1 && n <= days.length) out.add(n);
        }
      }
      return out;
    } catch (_) {
      return <int>{};
    }
  }

  static bool isDone(int day) => completed().contains(day);

  /// Marks [day] as prayed and lights today's candle in the sanctuary.
  static void complete(int day, DateTime now) {
    SpiritualDays.record(now);
    final Set<int> done = completed();
    if (!done.add(day)) return;
    final List<int> sorted = done.toList()..sort();
    AppStorage.setStr(
      key,
      jsonEncode(<Object>[
        for (final int d in sorted)
          <String, String>{'id': 'pwm-${d.toString().padLeft(2, '0')}'},
      ]),
    );
  }

  /// The first day not yet prayed (day 1 when all are done).
  static int nextDay() {
    final Set<int> done = completed();
    for (final PwmDay d in days) {
      if (!done.contains(d.day)) return d.day;
    }
    return 1;
  }
}
