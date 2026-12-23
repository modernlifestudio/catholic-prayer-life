import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'app_analytics.dart';
import 'app_storage.dart';
import 'daily_prayer.dart';
import 'spiritual_days.dart';

/// One day's session inside a guided prayer programme.
@immutable
class ProgrammeDay {
  const ProgrammeDay({
    required this.dayNumber,
    required this.title,
    required this.prayer,
    required this.scriptureRef,
    required this.scriptureText,
    required this.reflection,
    this.suggestedAction,
  });

  final int dayNumber;
  final String title;
  final String prayer;
  final String scriptureRef;
  final String scriptureText;
  final String reflection;
  final String? suggestedAction;
}

/// A reusable guided prayer programme definition.
@immutable
class GuidedProgramme {
  const GuidedProgramme({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.introduction,
    required this.totalDays,
    required this.category,
    required this.isFree,
    required this.days,
  });

  final String id;
  final String title;
  final String subtitle;
  final String introduction;
  final int totalDays;
  final String category;
  final bool isFree;
  final List<ProgrammeDay> days;

  ProgrammeDay sessionFor(int dayNumber) {
    final int idx = (dayNumber - 1).clamp(0, days.length - 1);
    return days[idx];
  }
}

/// Persisted user progress for one guided prayer programme.
@immutable
class ProgrammeProgress {
  const ProgrammeProgress({
    required this.programmeId,
    required this.enrolledAt,
    required this.completedDays,
    this.paused = false,
    this.reminderEnabled = false,
    this.lastCompletedAt,
  });

  final String programmeId;
  final DateTime enrolledAt;
  final Set<int> completedDays;
  final bool paused;
  final bool reminderEnabled;
  final DateTime? lastCompletedAt;

  int nextDay(int totalDays) {
    for (int d = 1; d <= totalDays; d++) {
      if (!completedDays.contains(d)) return d;
    }
    return totalDays;
  }

  bool isFinished(int totalDays) => completedDays.length >= totalDays;

  ProgrammeProgress copyWith({
    Set<int>? completedDays,
    bool? paused,
    bool? reminderEnabled,
    DateTime? lastCompletedAt,
  }) => ProgrammeProgress(
    programmeId: programmeId,
    enrolledAt: enrolledAt,
    completedDays: completedDays ?? this.completedDays,
    paused: paused ?? this.paused,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    lastCompletedAt: lastCompletedAt ?? this.lastCompletedAt,
  );

  Map<String, Object> toJson() => <String, Object>{
    'id': programmeId,
    'en': enrolledAt.millisecondsSinceEpoch,
    'done': completedDays.toList()..sort(),
    'p': paused,
    'r': reminderEnabled,
    if (lastCompletedAt != null) 'lc': lastCompletedAt!.millisecondsSinceEpoch,
  };

  static ProgrammeProgress? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final Object? en = raw['en'];
    if (id is! String || en is! int) return null;
    final Set<int> done = <int>{};
    if (raw['done'] is List) {
      for (final Object? x in raw['done'] as List<dynamic>) {
        if (x is int) done.add(x);
      }
    }
    return ProgrammeProgress(
      programmeId: id,
      enrolledAt: DateTime.fromMillisecondsSinceEpoch(en),
      completedDays: done,
      paused: raw['p'] == true,
      reminderEnabled: raw['r'] == true,
      lastCompletedAt: raw['lc'] is int
          ? DateTime.fromMillisecondsSinceEpoch(raw['lc'] as int)
          : null,
    );
  }
}

/// Reusable Guided Prayer Programme system (Phase 6).
///
/// Ships with all 15 initial programmes from the brief and supports registering
/// additional programmes through [registerExtra].
class GuidedProgrammes {
  const GuidedProgrammes._();

  static const String storageKey = 'cpl_guided_programmes_v1';

  static final List<GuidedProgramme> _extra = <GuidedProgramme>[];

  static void registerExtra(GuidedProgramme programme) {
    _extra.removeWhere((GuidedProgramme p) => p.id == programme.id);
    _extra.add(programme);
  }

  static void clearExtras() => _extra.clear();

  static List<GuidedProgramme> get all => <GuidedProgramme>[
    ..._builtIn,
    ..._extra,
  ];

  static GuidedProgramme? byId(String id) {
    for (final GuidedProgramme p in all) {
      if (p.id == id) return p;
    }
    return null;
  }

  static Map<String, ProgrammeProgress> loadAllProgress() {
    final String? raw = AppStorage.getStr(storageKey);
    if (raw == null) return <String, ProgrammeProgress>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, ProgrammeProgress>{};
      final Map<String, ProgrammeProgress> out = <String, ProgrammeProgress>{};
      decoded.forEach((dynamic k, dynamic v) {
        if (k is String) {
          final ProgrammeProgress? p = ProgrammeProgress.fromJson(v);
          if (p != null) out[k] = p;
        }
      });
      return out;
    } catch (_) {
      return <String, ProgrammeProgress>{};
    }
  }

  static void _saveAll(Map<String, ProgrammeProgress> map) {
    AppStorage.setStr(
      storageKey,
      jsonEncode(<String, Object>{
        for (final MapEntry<String, ProgrammeProgress> e in map.entries)
          e.key: e.value.toJson(),
      }),
    );
  }

  static ProgrammeProgress? progressOf(String programmeId) =>
      loadAllProgress()[programmeId];

  /// Returns the most recently active, non-paused, unfinished programme.
  static ({GuidedProgramme programme, ProgrammeProgress progress})? active() {
    final Map<String, ProgrammeProgress> map = loadAllProgress();
    ProgrammeProgress? best;
    GuidedProgramme? bestProg;
    for (final GuidedProgramme p in all) {
      final ProgrammeProgress? pr = map[p.id];
      if (pr == null || pr.paused || pr.isFinished(p.totalDays)) continue;
      if (best == null) {
        best = pr;
        bestProg = p;
      } else {
        final DateTime bestAt = best.lastCompletedAt ?? best.enrolledAt;
        final DateTime curAt = pr.lastCompletedAt ?? pr.enrolledAt;
        if (curAt.isAfter(bestAt)) {
          best = pr;
          bestProg = p;
        }
      }
    }
    if (best == null || bestProg == null) return null;
    return (programme: bestProg, progress: best);
  }

  static ProgrammeProgress enroll(
    String programmeId, {
    bool reminderEnabled = false,
    DateTime? now,
  }) {
    final DateTime when = now ?? DateTime.now();
    final Map<String, ProgrammeProgress> map = loadAllProgress();
    final ProgrammeProgress existing = map[programmeId] ??
        ProgrammeProgress(
          programmeId: programmeId,
          enrolledAt: when,
          completedDays: <int>{},
          reminderEnabled: reminderEnabled,
        );
    final ProgrammeProgress updated = existing.copyWith(
      paused: false,
      reminderEnabled: reminderEnabled || existing.reminderEnabled,
    );
    map[programmeId] = updated;
    _saveAll(map);
    AppAnalytics.track(
      'programme_enrolled',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'id': programmeId},
      now: when,
    );
    return updated;
  }

  static ProgrammeProgress? completeDay(
    String programmeId,
    int dayNumber, {
    DateTime? now,
  }) {
    final GuidedProgramme? prog = byId(programmeId);
    if (prog == null) return null;
    final DateTime when = now ?? DateTime.now();
    final Map<String, ProgrammeProgress> map = loadAllProgress();
    final ProgrammeProgress cur = map[programmeId] ??
        ProgrammeProgress(
          programmeId: programmeId,
          enrolledAt: when,
          completedDays: <int>{},
        );
    final Set<int> done = <int>{...cur.completedDays, dayNumber};
    final ProgrammeProgress updated = cur.copyWith(
      completedDays: done,
      paused: false,
      lastCompletedAt: when,
    );
    map[programmeId] = updated;
    _saveAll(map);
    SpiritualDays.record(when);
    DailyPrayerService.recordCompletion(
      id: 'prog:$programmeId:$dayNumber',
      title: '${prog.title} — Day $dayNumber',
      kind: 'programme',
      at: when,
    );
    AppAnalytics.trackOnce('first_prayer_completed', AnalyticsCategory.activation, now: when);
    AppAnalytics.track(
      'programme_day_completed',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'id': programmeId, 'day': dayNumber},
      now: when,
    );
    AppAnalytics.track('prayer_completed', AnalyticsCategory.engagement, now: when);
    if (updated.isFinished(prog.totalDays)) {
      AppAnalytics.track(
        'programme_completed',
        AnalyticsCategory.engagement,
        properties: <String, Object>{'id': programmeId},
        now: when,
      );
    }
    return updated;
  }

  static ProgrammeProgress? setPaused(String programmeId, bool paused) {
    final Map<String, ProgrammeProgress> map = loadAllProgress();
    final ProgrammeProgress? cur = map[programmeId];
    if (cur == null) return null;
    final ProgrammeProgress updated = cur.copyWith(paused: paused);
    map[programmeId] = updated;
    _saveAll(map);
    return updated;
  }

  static ProgrammeProgress? setReminderEnabled(String programmeId, bool enabled) {
    final Map<String, ProgrammeProgress> map = loadAllProgress();
    final ProgrammeProgress? cur = map[programmeId];
    if (cur == null) return null;
    final ProgrammeProgress updated = cur.copyWith(reminderEnabled: enabled);
    map[programmeId] = updated;
    _saveAll(map);
    return updated;
  }

  static List<ProgrammeDay> _buildDays(
    int count,
    List<({String title, String ref, String verse, String reflection, String prayer, String action})> seeds,
  ) {
    return List<ProgrammeDay>.generate(count, (int i) {
      final s = seeds[i % seeds.length];
      return ProgrammeDay(
        dayNumber: i + 1,
        title: count > seeds.length ? '${s.title} (Day ${i + 1})' : s.title,
        scriptureRef: '${s.ref} (Douay-Rheims)',
        scriptureText: s.verse,
        reflection: s.reflection,
        prayer: s.prayer,
        suggestedAction: s.action,
      );
    });
  }

  static final List<GuidedProgramme> _builtIn = <GuidedProgramme>[
    GuidedProgramme(
      id: 'seven-days-with-jesus',
      title: 'Seven Days with Jesus',
      subtitle: 'Walk daily with Christ through the Gospels',
      introduction:
          'Spend seven unhurried days drawing near to Jesus Christ—listening to His voice in the Gospels, resting in His mercy, and learning to follow Him in ordinary life.',
      totalDays: 7,
      category: 'Christ',
      isFree: true,
      days: _buildDays(7, const [
        (
          title: 'Come and See',
          ref: 'John 1:39',
          verse: 'He saith to them: Come and see. They came, and saw where he abode, and they stayed with him that day.',
          reflection: 'Discipleship begins not with a task, but with an invitation to stay with Jesus and know His heart.',
          prayer: 'Lord Jesus, I accept Your invitation today. Draw me close to You and teach me to abide in Your presence. Amen.',
          action: 'Pause for two quiet minutes today simply to remember that Christ is with you.',
        ),
        (
          title: 'The Good Shepherd',
          ref: 'John 10:11',
          verse: 'I am the good shepherd. The good shepherd giveth his life for his sheep.',
          reflection: 'Jesus knows each of us by name. He leads with gentleness and never abandons His flock.',
          prayer: 'Good Shepherd, lead me through every decision today and keep me safe in Your care. Amen.',
          action: 'Pray Psalm 22 slowly and entrust one worry to the Good Shepherd.',
        ),
        (
          title: 'Rest for the Weary',
          ref: 'Matthew 11:28',
          verse: 'Come to me, all you that labour, and are burdened, and I will refresh you.',
          reflection: 'Christ does not ask us to pretend we are strong; He invites us to bring our weariness straight to Him.',
          prayer: 'Lord Jesus, take the heaviness from my shoulders and refresh my soul with Your gentle yoke. Amen.',
          action: 'Name one burden you are carrying and hand it to Christ in prayer.',
        ),
        (
          title: 'Light of the World',
          ref: 'John 8:12',
          verse: 'I am the light of the world: he that followeth me, walketh not in darkness, but shall have the light of life.',
          reflection: 'Where confusion or discouragement clouds our path, the light of Christ brings clarity and hope.',
          prayer: 'Jesus, Light of the world, shine into every dark corner of my heart and guide my steps. Amen.',
          action: 'Bring light to someone else today through a kind word or message.',
        ),
        (
          title: 'Bread of Life',
          ref: 'John 6:35',
          verse: 'I am the bread of life: he that cometh to me shall not hunger: and he that believeth in me shall never thirst.',
          reflection: 'In the Eucharist, Jesus gives Himself completely to nourish us for the journey of faith.',
          prayer: 'Lord Jesus, deepen my hunger for You in the Eucharist and in daily prayer. Amen.',
          action: 'Make a brief Act of Spiritual Communion today.',
        ),
        (
          title: 'Mercy Without Measure',
          ref: 'Luke 15:20',
          verse: 'And when he was yet a great way off, his father saw him, and was moved with compassion.',
          reflection: 'God runs to meet the returning heart. No failure is beyond the reach of His mercy.',
          prayer: 'Merciful Saviour, forgive my sins and restore in me the joy of Your salvation. Amen.',
          action: 'Consider when you can next receive the Sacrament of Reconciliation.',
        ),
        (
          title: 'Abide in My Love',
          ref: 'John 15:9',
          verse: 'As the Father hath loved me, I also have loved you. Abide in my love.',
          reflection: 'The goal of every prayer is friendship with Christ that overflows in love of neighbour.',
          prayer: 'Lord Jesus, keep me faithful in Your love today and every day to come. Amen.',
          action: 'Give thanks for these seven days and choose one daily prayer habit to continue.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'seven-days-with-mary',
      title: 'Seven Days with Mary',
      subtitle: 'Learn quiet trust and discipleship from Our Lady',
      introduction:
          'Walk for seven days with the Blessed Virgin Mary—from her humble Fiat at Nazareth to her maternal care at the foot of the Cross—allowing her to lead you closer to her Son.',
      totalDays: 7,
      category: 'Our Lady',
      isFree: true,
      days: _buildDays(7, const [
        (
          title: 'Mary’s Humble “Yes”',
          ref: 'Luke 1:38',
          verse: 'Behold the handmaid of the Lord; be it done to me according to thy word.',
          reflection: 'Mary’s surrender opened the door to our salvation. Every small “yes” we offer God bears fruit.',
          prayer: 'Our Lady of Nazareth, teach me to say “yes” to God’s will with trust and peace. Amen.',
          action: 'Pray the Angelus or three Hail Marys today.',
        ),
        (
          title: 'Charity in Haste',
          ref: 'Luke 1:39',
          verse: 'And Mary rising up in those days, went into the hill country with haste.',
          reflection: 'Carrying Christ within her, Mary immediately went to serve her cousin Elizabeth.',
          prayer: 'Mother of Charity, help me notice someone in need today and serve them gladly. Amen.',
          action: 'Reach out to a relative or friend who would welcome a check-in.',
        ),
        (
          title: 'The Magnificat of Gratitude',
          ref: 'Luke 1:46–47',
          verse: 'My soul doth magnify the Lord. And my spirit hath rejoiced in God my Saviour.',
          reflection: 'Mary’s praise points wholly to God’s mercy and faithfulness across generations.',
          prayer: 'Lord, with Mary I praise You for the great things You have done in my life. Amen.',
          action: 'Write down one mercy of God you want to remember with gratitude.',
        ),
        (
          title: 'Pondering in the Heart',
          ref: 'Luke 2:19',
          verse: 'But Mary kept all these words, pondering them in her heart.',
          reflection: 'Mary teaches us contemplative silence—holding God’s Word patiently until its meaning unfolds.',
          prayer: 'Blessed Mother, teach me to treasure the words of Jesus in a quiet heart. Amen.',
          action: 'Re-read today’s Scripture verse slowly three times.',
        ),
        (
          title: 'Do Whatever He Tells You',
          ref: 'John 2:5',
          verse: 'Whatsoever he shall say to you, do ye.',
          reflection: 'At Cana, Mary notices human need before anyone else and points straight to Christ.',
          prayer: 'Our Lady of Cana, intercede for our needs and help us follow your Son faithfully. Amen.',
          action: 'Entrust one family intention to Our Lady’s intercession.',
        ),
        (
          title: 'Faithful at the Cross',
          ref: 'John 19:26–27',
          verse: 'Woman, behold thy son. After that, he saith to the disciple: Behold thy mother.',
          reflection: 'Mary stood firm in sorrow and became Mother of the Church. She stays close to us in every trial.',
          prayer: 'Mother of Sorrows, stand beside all who suffer today and keep us faithful to Christ. Amen.',
          action: 'Pray the Memorare for someone enduring a difficult season.',
        ),
        (
          title: 'Praying in the Upper Room',
          ref: 'Acts 1:14',
          verse: 'All these were persevering with one mind in prayer with the women, and Mary the mother of Jesus.',
          reflection: 'Mary gathers the Church in prayer awaiting the Holy Spirit.',
          prayer: 'Queen of Apostles, pray with us that the Holy Spirit may renew our hearts and homes. Amen.',
          action: 'Pray one decade of the Rosary in thanksgiving.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'nine-days-of-hope',
      title: 'Nine Days of Hope',
      subtitle: 'A nine-day novena of renewed Christian hope',
      introduction:
          'Nine days of prayer anchored in the promises of Christ, designed for seasons when you need fresh encouragement and steadfast hope.',
      totalDays: 9,
      category: 'Virtues',
      isFree: false,
      days: _buildDays(9, const [
        (
          title: 'Anchored in God’s Promises',
          ref: 'Romans 15:13',
          verse: 'Now the God of hope fill you with all joy and peace in believing.',
          reflection: 'Christian hope rests on God’s fidelity, never on our shifting circumstances.',
          prayer: 'God of hope, renew my trust in Your promises today. Amen.',
          action: 'Offer today’s intention with quiet confidence in God.',
        ),
        (
          title: 'Light in the Valley',
          ref: 'Psalm 22:4',
          verse: 'For though I should walk in the midst of the shadow of death, I will fear no evils, for thou art with me.',
          reflection: 'Even in dark valleys, the Shepherd’s presence turns fear into hope.',
          prayer: 'Lord, walk with me through every uncertainty today. Amen.',
          action: 'Speak a word of hope to someone who is anxious.',
        ),
        (
          title: 'New Mercies Every Morning',
          ref: 'Lamentations 3:22–23',
          verse: 'The mercies of the Lord that we are not consumed: because his commiserations have not failed. They are new every morning.',
          reflection: 'Every sunrise is a fresh sign of God’s faithful mercy.',
          prayer: 'Father, thank You for Your new mercies this morning. Amen.',
          action: 'Begin one task today with a short prayer of thanksgiving.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'thirty-days-growing-in-faith',
      title: 'Thirty Days of Growing in Faith',
      subtitle: 'Build a steady, lasting Catholic habit of daily prayer',
      introduction:
          'A thirty-day journey to deepen your friendship with God through Scripture, the virtues, the sacraments, and daily reflection.',
      totalDays: 30,
      category: 'Faith',
      isFree: false,
      days: _buildDays(30, const [
        (
          title: 'Listening to the Father',
          ref: 'Hebrews 11:1',
          verse: 'Now faith is the substance of things to be hoped for, the evidence of things that appear not.',
          reflection: 'Daily fidelity in small prayers builds a strong foundation of faith.',
          prayer: 'Lord, increase my faith and teach me to seek You each day. Amen.',
          action: 'Set aside five quiet minutes at the same time tomorrow.',
        ),
        (
          title: 'Rooted in Christ',
          ref: 'Colossians 2:6–7',
          verse: 'As therefore you have received Jesus Christ the Lord, walk ye in him; rooted and built up in him.',
          reflection: 'A living faith grows deeper roots through Scripture and the sacraments.',
          prayer: 'Jesus, root my life firmly in Your Word and Your grace. Amen.',
          action: 'Read one short chapter of a Gospel today.',
        ),
        (
          title: 'Faith Working Through Love',
          ref: 'Galatians 5:6',
          verse: 'For in Christ Jesus... faith that worketh by charity.',
          reflection: 'Authentic Catholic faith shows itself in everyday mercy and kindness.',
          prayer: 'Lord, let my faith bear fruit in practical love today. Amen.',
          action: 'Offer one hidden act of charity today.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'seven-days-of-gratitude',
      title: 'Seven Days of Gratitude',
      subtitle: 'Cultivate a thankful Catholic heart in one week',
      introduction:
          'Seven days of noticing God’s providence in ordinary life and offering the sacrifice of thanksgiving.',
      totalDays: 7,
      category: 'Virtues',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'Giving Thanks in All Things',
          ref: '1 Thessalonians 5:18',
          verse: 'In all things give thanks; for this is the will of God in Christ Jesus concerning you all.',
          reflection: 'Gratitude trains our eyes to see God’s generosity everywhere.',
          prayer: 'Father, thank You for the gift of this day and every blessing You bestow. Amen.',
          action: 'List three specific graces from today.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'seven-days-of-forgiveness',
      title: 'Seven Days of Forgiveness',
      subtitle: 'Receive God’s mercy and release resentment',
      introduction:
          'A gentle seven-day path of healing, entrusting old wounds to the Sacred Heart of Jesus and learning to forgive in His strength.',
      totalDays: 7,
      category: 'Healing',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'Forgiven to Forgive',
          ref: 'Ephesians 4:32',
          verse: 'Be ye kind one to another; merciful, forgiving one another, even as God hath forgiven you in Christ.',
          reflection: 'We forgive not by our own strength, but by drawing on the mercy Christ first gave us.',
          prayer: 'Lord Jesus, heal my heart and grant me the grace to forgive as You forgive. Amen.',
          action: 'Pray one Hail Mary for someone who has hurt you.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'praying-through-grief',
      title: 'Praying Through Grief',
      subtitle: 'Walk with Christ through sorrow, memory and hope',
      introduction:
          'Seven compassionate days of prayer for anyone carrying loss, uniting human sorrow with Christ’s tenderness and the hope of eternal life.',
      totalDays: 7,
      category: 'Healing',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'Blessed Are They That Mourn',
          ref: 'Matthew 5:5',
          verse: 'Blessed are they that mourn: for they shall be comforted.',
          reflection: 'Christ draws near to the broken-hearted and holds our beloved dead in His mercy.',
          prayer: 'Father of all consolation, comfort those who mourn and grant eternal rest to our loved ones. Amen.',
          action: 'Light a candle in the app for someone you miss.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'prayers-for-healing',
      title: 'Prayers for Healing',
      subtitle: 'Entrust body, mind and spirit to Christ the Healer',
      introduction:
          'Seven days of praying for physical, emotional, and spiritual healing for yourself or someone you love.',
      totalDays: 7,
      category: 'Healing',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'The Touch of the Lord',
          ref: 'Psalm 146:3',
          verse: 'Who healeth the broken of heart, and bindeth up their bruises.',
          reflection: 'Whether healing comes suddenly or gently over time, Christ is present in every step.',
          prayer: 'Lord Jesus, Divine Physician, pour Your healing grace upon body, mind, and soul. Amen.',
          action: 'Add someone in need of healing to your personal intentions.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'growing-in-trust',
      title: 'Growing in Trust',
      subtitle: 'Release anxiety and rest in Divine Providence',
      introduction:
          'Seven days of surrendering worry and learning to rest in the Father’s loving providence.',
      totalDays: 7,
      category: 'Virtues',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'Jesus, I Trust in You',
          ref: 'Proverbs 3:5',
          verse: 'Have confidence in the Lord with all thy heart, and lean not upon thy own prudence.',
          reflection: 'Trust frees us from carrying tomorrow’s weight today.',
          prayer: 'Lord Jesus, I place my anxieties into Your hands. Jesus, I trust in You. Amen.',
          action: 'Repeat “Jesus, I trust in You” whenever worry returns today.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'preparing-for-christmas',
      title: 'Preparing for Christmas',
      subtitle: 'Seven days of Advent stillness and joyful expectation',
      introduction:
          'Prepare room in your heart for the coming of Christ with seven days of Advent Scripture, reflection, and prayer.',
      totalDays: 7,
      category: 'Seasons',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'Come, Lord Jesus',
          ref: 'Isaiah 7:14',
          verse: 'Behold a virgin shall conceive, and bear a son, and his name shall be called Emmanuel.',
          reflection: 'Advent slows our pace so that we welcome Christ not in hurry, but in wonder.',
          prayer: 'Come, Lord Jesus; prepare my heart to welcome You with joy and peace. Amen.',
          action: 'Spend five quiet minutes before a nativity scene or cross.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'lent-prayer-journey',
      title: 'Lent Prayer Journey',
      subtitle: 'Seven days of conversion, mercy and renewal',
      introduction:
          'Walk the Lenten path of prayer, fasting, and almsgiving with seven focused days of repentance and renewal.',
      totalDays: 7,
      category: 'Seasons',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'Return to Me With All Your Heart',
          ref: 'Joel 2:12',
          verse: 'Be converted to me with all your heart, in fasting, and in weeping, and in mourning.',
          reflection: 'Lent is a season of grace—an invitation to clear away distractions and return to the Father.',
          prayer: 'Merciful Father, create a clean heart in me and renew a right spirit within me. Amen.',
          action: 'Choose one small Lenten sacrifice offered in love today.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'easter-prayer-journey',
      title: 'Easter Prayer Journey',
      subtitle: 'Rejoice in the Resurrection of Christ',
      introduction:
          'Seven days of Easter joy, meditating on the risen Lord and the new life He brings to the Church.',
      totalDays: 7,
      category: 'Seasons',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'He Is Risen, Alleluia',
          ref: 'Luke 24:6',
          verse: 'He is not here, but is risen.',
          reflection: 'The Resurrection transforms every sorrow and gives us unshakeable joy.',
          prayer: 'Risen Lord, fill our hearts and homes with Your Easter peace. Alleluia! Amen.',
          action: 'Pray the Regina Caeli or give thanks for the gift of Baptism.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'seven-days-of-patience',
      title: 'Seven Days of Patience',
      subtitle: 'Find calm and gentleness in busy daily life',
      introduction:
          'Seven days of learning steady Christian patience amid interruptions, delays, and everyday pressures.',
      totalDays: 7,
      category: 'Virtues',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'Patience Obtains All Things',
          ref: 'Romans 12:12',
          verse: 'Rejoicing in hope. Patient in tribulation. Instant in prayer.',
          reflection: 'Patience is love under pressure—choosing gentleness when hurry tempts us to snap.',
          prayer: 'Holy Spirit, slow my spirit and grant me patience with myself and others today. Amen.',
          action: 'Pause for one quiet breath before responding to an interruption.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'seven-days-of-family-prayer',
      title: 'Seven Days of Family Prayer',
      subtitle: 'Bless your home and loved ones with daily prayer',
      introduction:
          'Seven days of praying for and with your family, entrusting your home to the Holy Family of Nazareth.',
      totalDays: 7,
      category: 'Family',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'The Domestic Church',
          ref: 'Colossians 3:14',
          verse: 'Above all these things have charity, which is the bond of perfection.',
          reflection: 'A home that prays together—even briefly—invites Christ to the centre of family life.',
          prayer: 'Jesus, Mary, and Joseph, bless our home with peace, patience, and steadfast faith. Amen.',
          action: 'Pray a short grace before meals together today.',
        ),
      ]),
    ),
    GuidedProgramme(
      id: 'seven-days-of-finding-peace',
      title: 'Seven Days of Finding Peace',
      subtitle: 'Quiet the restless heart in the presence of Christ',
      introduction:
          'Seven calm days of Scripture and Catholic prayer to restore interior peace when life feels overwhelming.',
      totalDays: 7,
      category: 'Peace',
      isFree: false,
      days: _buildDays(7, const [
        (
          title: 'My Peace I Give Unto You',
          ref: 'John 14:27',
          verse: 'Peace I leave with you, my peace I give unto you: not as the world giveth, do I give unto you.',
          reflection: 'True peace begins when we remember that God is in charge and we are loved.',
          prayer: 'Prince of Peace, still my anxious thoughts and guard my heart in Your presence. Amen.',
          action: 'Step away from screens for ten quiet minutes this evening.',
        ),
      ]),
    ),
  ];
}
