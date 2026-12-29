import 'prayer_year.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'app_analytics.dart';
import 'app_storage.dart';
import 'spiritual_days.dart';

/// One complete Daily Prayer entry (2–5 minute Catholic daily devotion).
@immutable
class DailyPrayerEntry {
  const DailyPrayerEntry({
    required this.theme,
    required this.title,
    required this.prayerText,
    required this.scriptureRef,
    required this.scriptureText,
    required this.reflection,
    required this.dailyIntention,
    required this.closingPrayer,
  });

  final String theme;
  final String title;
  final String prayerText;
  final String scriptureRef;
  final String scriptureText;
  final String reflection;
  final String dailyIntention;
  final String closingPrayer;
}

/// The three distinct daily prayer times (Phase 4).
enum PrayerTimeSlot { morning, midday, evening }

/// One section inside a Morning, Midday, or Evening Prayer.
@immutable
class TimePrayerSection {
  const TimePrayerSection({
    required this.heading,
    required this.body,
    this.citation,
  });

  final String heading;
  final String body;
  final String? citation;
}

/// A complete Morning, Midday, or Evening Prayer experience.
@immutable
class TimeOfDayPrayer {
  const TimeOfDayPrayer({
    required this.slot,
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final PrayerTimeSlot slot;
  final String title;
  final String subtitle;
  final List<TimePrayerSection> sections;
}

/// One recorded prayer completion for the Personal Prayer Journey history.
@immutable
class PrayerCompletionRecord {
  const PrayerCompletionRecord({
    required this.id,
    required this.title,
    required this.kind,
    required this.at,
  });

  final String id;
  final String title;
  /// 'daily', 'morning', 'midday', 'evening', 'programme', or 'prayer'.
  final String kind;
  final DateTime at;

  Map<String, Object> toJson() => <String, Object>{
    'id': id,
    't': title,
    'k': kind,
    'at': at.millisecondsSinceEpoch,
  };

  static PrayerCompletionRecord? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final Object? t = raw['t'];
    final Object? k = raw['k'];
    final Object? at = raw['at'];
    if (id is! String || t is! String || k is! String || at is! int) {
      return null;
    }
    return PrayerCompletionRecord(
      id: id,
      title: t,
      kind: k,
      at: DateTime.fromMillisecondsSinceEpoch(at),
    );
  }
}

/// Central Daily Prayer & Morning/Midday/Evening Prayer service.
///
/// Always free for all users. Uses public-domain Douay-Rheims Scripture
/// passages and doctrinally accurate Catholic prayers and reflections.
class DailyPrayerService {
  const DailyPrayerService._();

  static const String _dailyDoneKey = 'cpl_daily_prayer_done_v1';
  static const String _slotDoneKey = 'cpl_slot_prayer_done_v1';
  static const String _historyKey = 'cpl_prayer_completion_history_v1';
  static const int maxHistory = 120;

  /// All 15 rotating themes required by the Daily Prayer brief.
  static const List<DailyPrayerEntry> entries = <DailyPrayerEntry>[
    DailyPrayerEntry(
      theme: 'Gratitude',
      title: 'A Prayer of Thanksgiving for Today',
      prayerText:
          'Almighty and loving Father, we thank You for the gift of this new day, for breath and life, and for the quiet mercies You pour upon us without ceasing. Teach us to recognise Your hand in small blessings as well as great ones, and let a grateful heart draw us ever closer to You. Through Christ our Lord. Amen.',
      scriptureRef: '1 Thessalonians 5:16–18 (Douay-Rheims)',
      scriptureText:
          'Always rejoice. Pray without ceasing. In all things give thanks; for this is the will of God in Christ Jesus concerning you all.',
      reflection:
          'Christian gratitude is not merely a feeling when life is easy; it is an act of faith that recognises God as the giver of every good gift. St Paul invites us to give thanks in all circumstances because Christ remains with us in every season.',
      dailyIntention:
          'Name three concrete blessings from the past twenty-four hours and offer them to God in silent thanksgiving.',
      closingPrayer:
          'Lord Jesus, receive our thanks and keep our hearts attentive to Your goodness throughout this day. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Forgiveness',
      title: 'A Prayer for a Merciful Heart',
      prayerText:
          'Lord Jesus Christ, rich in mercy and slow to anger, You forgave from the Cross those who wounded You. Cleanse our hearts of resentment, heal the memories that still ache, and grant us the grace both to seek Your forgiveness and to forgive those who have hurt us. Amen.',
      scriptureRef: 'Ephesians 4:32 (Douay-Rheims)',
      scriptureText:
          'And be ye kind one to another; merciful, forgiving one another, even as God hath forgiven you in Christ.',
      reflection:
          'Forgiveness does not pretend that sin did not matter; rather, it hands the debt over to the mercy of God. When we forgive, we imitate the Father who continually welcomes us back in the Sacrament of Reconciliation.',
      dailyIntention:
          'Bring before the Lord one person you find difficult to forgive, and ask God to bless them and soften your heart.',
      closingPrayer:
          'Jesus, meek and humble of heart, make our hearts like unto Thine. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Patience',
      title: 'A Prayer for Steadfast Patience',
      prayerText:
          'O God, who order all things with wisdom and gentleness, calm our restless hurry. When delays, interruptions, or trials test our temper, steady our spirit with Your peace, and teach us to wait upon Your timing with quiet trust. Through Christ our Lord. Amen.',
      scriptureRef: 'Romans 12:12 (Douay-Rheims)',
      scriptureText:
          'Rejoicing in hope. Patient in tribulation. Instant in prayer.',
      reflection:
          'St Teresa of Avila wrote that patience obtains all things. In a world that demands instant results, Catholic patience is a quiet act of charity—making room for others and trusting that God is at work even when we cannot yet see the fruit.',
      dailyIntention:
          'Offer today’s small frustrations and waits as quiet prayers for someone carrying a heavier cross.',
      closingPrayer:
          'Come, Holy Spirit, grant us patience in trial and gentleness with all we meet today. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Family',
      title: 'A Prayer for Our Home and Family',
      prayerText:
          'Heavenly Father, we place our family under the protection of the Holy Family of Nazareth. Bless our home with charity, mutual respect, and lively faith. Watch over our loved ones near and far, heal any division, and guide parents and children alike in Your ways. Amen.',
      scriptureRef: 'Colossians 3:14 (Douay-Rheims)',
      scriptureText:
          'But above all these things have charity, which is the bond of perfection.',
      reflection:
          'The Church calls the Christian family the domestic church—the first place where faith, mercy, and prayer are learned. Even ordinary acts of care around the table or home become sacred when offered in love of Christ.',
      dailyIntention:
          'Pray by name for each member of your family today, and offer one small act of kindness to someone in your household.',
      closingPrayer:
          'Jesus, Mary, and Joseph, bless our family and keep us always in Your peace. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Healing',
      title: 'A Prayer to Christ the Divine Physician',
      prayerText:
          'Lord Jesus, healer of body and soul, You walked among the sick and comforted the broken-hearted. Lay Your healing hand upon all who suffer in mind, body, or spirit today. Give strength to the weary, wisdom to those who care for them, and deep trust in Your loving providence. Amen.',
      scriptureRef: 'Psalm 146:3 (Douay-Rheims)',
      scriptureText:
          'Who healeth the broken of heart, and bindeth up their bruises.',
      reflection:
          'In the Gospels, Christ never turns away from human suffering. Whether He restores physical health or grants interior peace to endure a trial, His presence transforms suffering into a place of grace and communion with Him.',
      dailyIntention:
          'Lift up someone who is ill, anxious, or recovering today, asking Our Lady Health of the Sick to intercede for them.',
      closingPrayer:
          'Lord, by Your wounds we are healed; stay close to all who suffer today. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Grief',
      title: 'A Prayer in Time of Sorrow and Loss',
      prayerText:
          'Father of mercies and God of all consolation, You wept at the tomb of Your friend Lazarus and know the weight of human sorrow. Hold close all who mourn today, grant eternal rest to our beloved dead, and shine the light of the Resurrection into our grief. Amen.',
      scriptureRef: 'Matthew 5:5 (Douay-Rheims)',
      scriptureText:
          'Blessed are they that mourn: for they shall be comforted.',
      reflection:
          'The Church does not ask us to hide our grief; she prays with us in the communion of saints. In Christ, love is stronger than death, and every prayer offered for the faithful departed is an act of enduring love.',
      dailyIntention:
          'Remember a departed loved one by name and pray Eternal Rest for their soul.',
      closingPrayer:
          'Eternal rest grant unto them, O Lord, and let perpetual light shine upon them. May they rest in peace. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Courage',
      title: 'A Prayer for Christian Courage',
      prayerText:
          'Lord God, our strength and our shield, drive away timidity and fear from our hearts. Grant us the courage to speak the truth in charity, to stand faithfully by Your Gospel, and to face today’s responsibilities with calm confidence in Your help. Amen.',
      scriptureRef: 'Josue 1:9 (Douay-Rheims)',
      scriptureText:
          'Behold I command thee, take courage, and be strong. Fear not and be not dismayed: because the Lord thy God is with thee in all things whatsoever thou shalt go to.',
      reflection:
          'Fortitude is one of the cardinal virtues and a gift of the Holy Spirit. True courage is not the absence of fear, but the quiet decision to do what is right and faithful because God walks beside us.',
      dailyIntention:
          'Identify one right or difficult step you have been putting off, and ask the Holy Spirit for strength to take it today.',
      closingPrayer:
          'Be with us, Lord, in every challenge today; in You we shall not be afraid. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Trust',
      title: 'A Prayer of Surrender and Trust',
      prayerText:
          'Lord Jesus, I place my life, my plans, and my anxieties into Your hands. Where I cannot see the path ahead, let me trust Your wisdom. Free me from needless worry and teach my heart to say in peace: Jesus, I trust in You. Amen.',
      scriptureRef: 'Proverbs 3:5–6 (Douay-Rheims)',
      scriptureText:
          'Have confidence in the Lord with all thy heart, and lean not upon thy own prudence. In all thy ways think on him, and he will direct thy steps.',
      reflection:
          'Trust grows one day at a time. When we release our need to control every outcome and entrust our concerns to God’s fatherly care, we discover a steadiness that circumstances cannot take away.',
      dailyIntention:
          'Hand over your greatest worry today with the simple prayer: “Jesus, I trust in You.”',
      closingPrayer:
          'Sacred Heart of Jesus, I place all my trust in You. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Hope',
      title: 'A Prayer for Renewed Hope',
      prayerText:
          'God of hope, who raised Jesus Christ from the dead, kindle in us a living hope that does not disappoint. Lift our eyes beyond present discouragement to Your promises, and make us witnesses of quiet joy to everyone we meet. Amen.',
      scriptureRef: 'Romans 15:13 (Douay-Rheims)',
      scriptureText:
          'Now the God of hope fill you with all joy and peace in believing; that you may abound in hope, and in the power of the Holy Ghost.',
      reflection:
          'Christian hope is anchored not in wishful thinking, but in the Resurrection of Christ. Because God is faithful, no darkness has the final word.',
      dailyIntention:
          'Offer a word of encouragement today to someone who seems discouraged or weary.',
      closingPrayer:
          'Lord, anchor our hearts in Your promises today and always. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Peace',
      title: 'A Prayer for the Peace of Christ',
      prayerText:
          'Prince of Peace, quiet the noise within our minds and the restlessness of our hearts. Guard our thoughts in Your presence, reconcile whatever is strained in our relationships, and make us instruments of Your peace wherever we go today. Amen.',
      scriptureRef: 'John 14:27 (Douay-Rheims)',
      scriptureText:
          'Peace I leave with you, my peace I give unto you: not as the world giveth, do I give unto you. Let not your heart be troubled, nor let it be afraid.',
      reflection:
          'The peace Christ gives does not depend on a trouble-free schedule; it is the fruit of friendship with God. A brief pause to breathe and remember His presence can restore peace in the busiest afternoon.',
      dailyIntention:
          'Take two unhurried minutes of silence today to rest in the presence of Christ.',
      closingPrayer:
          'Lord Jesus, speak Your peace to our hearts and to our world. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Humility',
      title: 'A Prayer for a Humble Heart',
      prayerText:
          'Lord Jesus, who humbled Yourself to become a servant for our salvation, free us from pride, vanity, and the desire to be noticed. Teach us to walk truthfully before You, grateful for Your grace and ready to serve others in hidden ways. Amen.',
      scriptureRef: 'Micah 6:8 (Douay-Rheims)',
      scriptureText:
          'I will shew thee, O man, what is good, and what the Lord requireth of thee: Verily, to do judgment, and to love mercy, and to walk solicitous with thy God.',
      reflection:
          'Humility is not thinking less of ourselves, but seeing ourselves honestly in the light of God’s love. Like Our Lady in the Magnificat, the humble soul rejoices in what the Almighty has done.',
      dailyIntention:
          'Perform one quiet act of service today without seeking credit or attention.',
      closingPrayer:
          'Our Lady, handmaid of the Lord, teach us your humble “yes” to God. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Love',
      title: 'A Prayer to Grow in Charity',
      prayerText:
          'O God, who are love itself, pour Your charity into our hearts through the Holy Spirit. Help us to love You above all things and to love our neighbour with patience, honesty, and practical kindness—especially those who are hardest to love. Amen.',
      scriptureRef: '1 Corinthians 13:4, 7 (Douay-Rheims)',
      scriptureText:
          'Charity is patient, is kind: charity envieth not, dealeth not perversely; is not puffed up... beareth all things, believeth all things, hopeth all things, endureth all things.',
      reflection:
          'Charity is the greatest of the theological virtues because it unites us to God and to one another. Every ordinary encounter today is an invitation to choose love over impatience.',
      dailyIntention:
          'Choose charity deliberately in your next conversation—listen attentively and speak with kindness.',
      closingPrayer:
          'Lord, teach us to love as You have loved us. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Faith',
      title: 'A Prayer for Deeper Faith',
      prayerText:
          'Lord, we believe; help our unbelief. Strengthen our faith in Your Word, Your Church, and Your abiding presence in the Eucharist. Even when feelings grow dry, keep us faithful in prayer and steadfast in following You. Amen.',
      scriptureRef: 'Hebrews 11:1 (Douay-Rheims)',
      scriptureText:
          'Now faith is the substance of things to be hoped for, the evidence of things that appear not.',
      reflection:
          'Faith is a gift we receive at Baptism and nurture through daily prayer and the sacraments. Turning to God even in small, ordinary moments keeps the flame of faith bright.',
      dailyIntention:
          'Pray the Apostles’ Creed or a slow Our Father today, pausing on each phrase.',
      closingPrayer:
          'Lord, increase our faith and keep us close to You today. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Guidance',
      title: 'A Prayer for Wisdom and Light',
      prayerText:
          'Come, Holy Spirit, Spirit of counsel and wisdom, illuminate our minds for the decisions before us today. Guard us from hasty choices, show us the path that pleases You, and give us the willingness to follow where You lead. Amen.',
      scriptureRef: 'Psalm 118:105 (Douay-Rheims)',
      scriptureText:
          'Thy word is a lamp to my feet, and a light to my paths.',
      reflection:
          'God rarely reveals the whole map years in advance; He gives us enough light for the next faithful step. Listening to Scripture and praying before we decide aligns our choices with His wisdom.',
      dailyIntention:
          'Before your most important decision today, pause and ask the Holy Spirit for light.',
      closingPrayer:
          'Lead us, Lord, in Your truth and teach us, for You are the God of our salvation. Amen.',
    ),
    DailyPrayerEntry(
      theme: 'Strength',
      title: 'A Prayer for Strength in Weakness',
      prayerText:
          'Almighty God, You know our frailty and the burdens we carry today. Renew our strength when we grow weary, uphold us when our resolve falters, and remind us that Your grace is sufficient for every duty You entrust to us. Amen.',
      scriptureRef: 'Philippians 4:13 (Douay-Rheims)',
      scriptureText:
          'I can do all these things in him who strengtheneth me.',
      reflection:
          'Christian strength is never self-sufficiency; it is drawing daily upon the grace of Christ. When we admit our need for God, His power is made perfect in our weakness.',
      dailyIntention:
          'Offer your work and fatigue today in union with Christ, asking Him to renew your strength.',
      closingPrayer:
          'Lord, You are our strength and our refuge; uphold us throughout this day. Amen.',
    ),
  ];

  /// Deterministic daily entry rotating cleanly across all 15 themes.
  static DailyPrayerEntry forDay(DateTime day) {
    final DateTime d = DateTime.utc(day.year, day.month, day.day);
    final int dayIndex = d.difference(DateTime.utc(2026, 1, 1)).inDays;
    final int i = ((dayIndex % entries.length) + entries.length) % entries.length;
    return entries[i];
  }

  /// Morning, Midday, or Evening Prayer for [day].
  static TimeOfDayPrayer forSlot(PrayerTimeSlot slot, DateTime day) {
    final DailyPrayerEntry daily = forDay(day);
    return switch (slot) {
      PrayerTimeSlot.morning => TimeOfDayPrayer(
        slot: slot,
        title: 'Morning Prayer',
        subtitle: 'Begin the day with offering, gratitude, guidance and Scripture',
        sections: <TimePrayerSection>[
          const TimePrayerSection(
            heading: 'Morning Offering',
            body:
                'O Jesus, through the Immaculate Heart of Mary, I offer You my prayers, works, joys, and sufferings of this day for all the intentions of Your Sacred Heart, in union with the Holy Sacrifice of the Mass throughout the world. Amen.',
          ),
          const TimePrayerSection(
            heading: 'Gratitude',
            body:
                'Father, thank You for the gift of rest through the night and for waking me to a new day. May I notice Your blessings and receive this day with a thankful heart.',
          ),
          const TimePrayerSection(
            heading: 'Guidance & Strength for the Day',
            body:
                'Holy Spirit, guide my words, my work, and my decisions today. Give me strength where I am weak, patience where I am tested, and charity toward everyone I encounter.',
          ),
          TimePrayerSection(
            heading: 'Daily Scripture',
            body: daily.scriptureText,
            citation: daily.scriptureRef,
          ),
        ],
      ),
      PrayerTimeSlot.midday => TimeOfDayPrayer(
        slot: slot,
        title: 'Midday Prayer',
        subtitle: 'A brief two-minute pause to reconnect with God',
        sections: <TimePrayerSection>[
          const TimePrayerSection(
            heading: 'A Short Pause',
            body:
                'Be still for a moment and remember that you stand in the loving presence of God. Breathe slowly and place the first half of your day into His hands.',
          ),
          TimePrayerSection(
            heading: 'Midday Reflection',
            body: daily.reflection,
          ),
          const TimePrayerSection(
            heading: 'Gratitude',
            body:
                'Lord, thank You for the grace that has sustained me thus far today, and for every person who has crossed my path.',
          ),
          const TimePrayerSection(
            heading: 'Prayer for Patience & Strength',
            body:
                'Lord Jesus, renew my patience and strength for the hours ahead. Guard me from hurry and harshness, and keep my heart anchored in Your peace. Amen.',
          ),
        ],
      ),
      PrayerTimeSlot.evening => const TimeOfDayPrayer(
        slot: PrayerTimeSlot.evening,
        title: 'Evening Prayer',
        subtitle: 'End the day with examen, gratitude, forgiveness and night prayer',
        sections: <TimePrayerSection>[
          TimePrayerSection(
            heading: 'Examination of Conscience',
            body:
                'Pause gently before God and review the day. Where did you sense His presence and respond with love? Where did impatience, pride, or neglect creep in? Bring both honestly into His light.',
          ),
          TimePrayerSection(
            heading: 'Gratitude',
            body:
                'Lord, I thank You for every grace, kindness, and quiet mercy of this day. All that was good came from Your hand.',
          ),
          TimePrayerSection(
            heading: 'Forgiveness',
            body:
                'O my God, I am heartily sorry for having offended Thee. Forgive my failings today, heal any harm I have caused, and help me to forgive anyone who has wounded me.',
          ),
          TimePrayerSection(
            heading: 'Prayer for Family & Loved Ones',
            body:
                'Heavenly Father, watch over my family, friends, and all who are close to my heart tonight. Grant peace to the anxious, comfort to the sick, and rest to the weary.',
          ),
          TimePrayerSection(
            heading: 'Night Prayer',
            body:
                'Into Your hands, O Lord, I commend my spirit. Protect us while we stay awake and watch over us while we sleep, that awake we may keep watch with Christ and asleep rest in His peace. Amen.',
          ),
        ],
      ),
    };
  }

  /// Suggested time slot for the current clock hour.
  static PrayerTimeSlot currentSlot(DateTime now) {
    if (now.hour < 11) return PrayerTimeSlot.morning;
    if (now.hour < 17) return PrayerTimeSlot.midday;
    return PrayerTimeSlot.evening;
  }

  // ---- Completion tracking -------------------------------------------------

  static bool isDailyCompleted(DateTime day) =>
      _loadDaySet(_dailyDoneKey).contains(SpiritualDays.dayKey(day));

  static bool markDailyCompleted(DateTime now) {
    final String k = SpiritualDays.dayKey(now);
    final Set<String> set = _loadDaySet(_dailyDoneKey);
    final bool added = set.add(k);
    if (added) {
      _saveDaySet(_dailyDoneKey, set);
    }
    SpiritualDays.record(now);
    final DailyPrayerEntry entry = forDay(now);
    recordCompletion(
      id: 'daily:$k',
      title: 'Daily Prayer — ${entry.theme}',
      kind: 'daily',
      at: now,
    );
    AppAnalytics.trackOnce('first_prayer_completed', AnalyticsCategory.activation, now: now);
    AppAnalytics.track(
      'daily_prayer_completed',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'theme': entry.theme},
      now: now,
    );
    AppAnalytics.track('prayer_completed', AnalyticsCategory.engagement, now: now);
    return added;
  }

  static bool isSlotCompleted(PrayerTimeSlot slot, DateTime day) =>
      _loadDaySet(_slotDoneKey).contains('${SpiritualDays.dayKey(day)}:${slot.name}');

  static bool markSlotCompleted(PrayerTimeSlot slot, DateTime now) {
    final String k = '${SpiritualDays.dayKey(now)}:${slot.name}';
    final Set<String> set = _loadDaySet(_slotDoneKey);
    final bool added = set.add(k);
    if (added) {
      _saveDaySet(_slotDoneKey, set);
    }
    SpiritualDays.record(now);
    final TimeOfDayPrayer p = forSlot(slot, now);
    recordCompletion(
      id: 'slot:$k',
      title: p.title,
      kind: slot.name,
      at: now,
    );
    AppAnalytics.trackOnce('first_prayer_completed', AnalyticsCategory.activation, now: now);
    AppAnalytics.track(
      '${slot.name}_prayer_completed',
      AnalyticsCategory.engagement,
      now: now,
    );
    AppAnalytics.track('prayer_completed', AnalyticsCategory.engagement, now: now);
    return added;
  }

  static void recordCompletion({
    required String id,
    required String title,
    required String kind,
    DateTime? at,
  }) {
    final DateTime when = at ?? DateTime.now();
    PrayerYear.ensureStarted(when);
    final List<PrayerCompletionRecord> list = completionHistory();
    list.insert(
      0,
      PrayerCompletionRecord(id: id, title: title, kind: kind, at: when),
    );
    PrayerYear.record(
      kind == 'prayer' || kind == 'programme'
          ? YearActivity.prayer
          : YearActivity.daily,
      when,
    );
    final List<PrayerCompletionRecord> trimmed =
        list.length > maxHistory ? list.sublist(0, maxHistory) : list;
    AppStorage.setStr(
      _historyKey,
      jsonEncode(<Map<String, Object>>[
        for (final PrayerCompletionRecord r in trimmed) r.toJson(),
      ]),
    );
  }

  static List<PrayerCompletionRecord> completionHistory() {
    final String? raw = AppStorage.getStr(_historyKey);
    if (raw == null) return <PrayerCompletionRecord>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <PrayerCompletionRecord>[];
      return <PrayerCompletionRecord>[
        for (final Object? item in decoded)
          if (PrayerCompletionRecord.fromJson(item)
              case final PrayerCompletionRecord r)
            r,
      ];
    } catch (_) {
      return <PrayerCompletionRecord>[];
    }
  }

  static Set<String> _loadDaySet(String key) {
    final String? raw = AppStorage.getStr(key);
    if (raw == null) return <String>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return <String>{
        for (final Object? item in decoded)
          if (item is String) item,
      };
    } catch (_) {
      return <String>{};
    }
  }

  static void _saveDaySet(String key, Set<String> values) {
    final List<String> sorted = values.toList()..sort();
    final List<String> trimmed =
        sorted.length > 365 ? sorted.sublist(sorted.length - 365) : sorted;
    AppStorage.setStr(key, jsonEncode(trimmed));
  }
}
