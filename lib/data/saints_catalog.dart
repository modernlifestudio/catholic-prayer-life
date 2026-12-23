import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'app_analytics.dart';
import 'app_storage.dart';

/// A curated, doctrinally accurate Saint of the Day entry (Phase 8).
@immutable
class SaintEntry {
  const SaintEntry({
    required this.id,
    required this.name,
    required this.feastLabel,
    required this.month,
    required this.day,
    required this.patronage,
    required this.biography,
    required this.historicalContext,
    required this.teachings,
    required this.quotation,
    required this.quotationAttribution,
    required this.relatedPrayerTitle,
    required this.relatedPrayerText,
  });

  final String id;
  final String name;
  final String feastLabel;
  final int month;
  final int day;
  final String patronage;
  final String biography;
  final String historicalContext;
  final String teachings;
  final String quotation;
  final String quotationAttribution;
  final String relatedPrayerTitle;
  final String relatedPrayerText;
}

/// Saint of the Day catalog & favourite-saints persistence.
class SaintsCatalog {
  const SaintsCatalog._();

  static const String favouritesKey = 'cpl_favourite_saints_v1';

  static const List<SaintEntry> entries = <SaintEntry>[
    SaintEntry(
      id: 'st-joseph',
      name: 'St Joseph, Spouse of the Blessed Virgin Mary',
      feastLabel: '19 March',
      month: 3,
      day: 19,
      patronage: 'Universal Church, families, fathers, workers, a happy death',
      biography:
          'A righteous carpenter of the house of David, St Joseph was chosen by God to be the husband of the Blessed Virgin Mary and foster-father of Jesus Christ. Though no words of his are recorded in Scripture, his obedience in dreams and quiet protection of the Holy Family shine as a model of faithful action.',
      historicalContext:
          'First-century Judea and Nazareth under Roman rule, where St Joseph protected the Child Jesus during the flight into Egypt and raised Him in the craft of carpentry.',
      teachings:
          'St Joseph teaches silent fidelity, courageous protection of the vulnerable, and sanctifying ordinary daily work through love of God.',
      quotation:
          'Go to Joseph; and do all that he shall say to you.',
      quotationAttribution: 'Genesis 41:55, traditionally applied to St Joseph by the Church',
      relatedPrayerTitle: 'Prayer to St Joseph',
      relatedPrayerText:
          'O glorious St Joseph, faithful guardian of Jesus and Mary, watch over our home and our work today. Intercede for us that we may walk in quiet obedience to God’s will and live in peace. Amen.',
    ),
    SaintEntry(
      id: 'st-therese-lisieux',
      name: 'St Thérèse of Lisieux',
      feastLabel: '1 October',
      month: 10,
      day: 1,
      patronage: 'Missions, florists, those seeking simplicity in prayer',
      biography:
          'Born in Alençon, France in 1873, Thérèse Martin entered the Carmelite monastery of Lisieux at fifteen. Before her death at twenty-four, she wrote Story of a Soul, revealing her “Little Way” of spiritual childhood. She was named a Doctor of the Church in 1997.',
      historicalContext:
          'Late nineteenth-century France, a time of deep secularisation when Thérèse offered her hidden Carmelite life for priests and missionaries around the world.',
      teachings:
          'Holiness is accessible to everyone—not through dramatic feats, but by doing small, ordinary duties with great love and childlike confidence in God’s mercy.',
      quotation:
          'For me, prayer is a surge of the heart; it is a simple look turned toward heaven, it is a cry of recognition and of love, embracing both trial and joy.',
      quotationAttribution: 'St Thérèse of Lisieux, Story of a Soul (quoted in CCC 2558)',
      relatedPrayerTitle: 'Prayer of the Little Way',
      relatedPrayerText:
          'St Thérèse, Little Flower of Jesus, teach me to offer today’s small tasks and hidden sacrifices with great love and childlike trust in God’s mercy. Amen.',
    ),
    SaintEntry(
      id: 'st-francis-assisi',
      name: 'St Francis of Assisi',
      feastLabel: '4 October',
      month: 10,
      day: 4,
      patronage: 'Ecology, animals, merchants, Italy, peacemakers',
      biography:
          'Born to a wealthy cloth merchant in Assisi in 1181, Francis renounced riches after hearing Christ call him to “rebuild my Church.” He founded the Order of Friars Minor, embracing Gospel poverty, joyful brotherhood, and deep devotion to the Incarnation and the Cross.',
      historicalContext:
          'Thirteenth-century medieval Italy, marked by civic conflict and growing urban wealth; Francis renewed the Church through radical Gospel simplicity.',
      teachings:
          'Francis teaches evangelical poverty, reverence for all creation as God’s handiwork, and humble peacemaking rooted in Christ crucified.',
      quotation:
          'Start by doing what is necessary; then do what is possible; and suddenly you are doing the impossible.',
      quotationAttribution: 'Traditional Franciscan maxim (attributed to St Francis of Assisi)',
      relatedPrayerTitle: 'Prayer Before the Crucifix (St Francis)',
      relatedPrayerText:
          'Most High, glorious God, enlighten the darkness of my heart and give me true faith, certain hope, and perfect charity, sense and knowledge, Lord, that I may carry out Your holy and true command. Amen.',
    ),
    SaintEntry(
      id: 'st-augustine',
      name: 'St Augustine of Hippo',
      feastLabel: '28 August',
      month: 8,
      day: 28,
      patronage: 'Theologians, seekers of truth, printers, brewers',
      biography:
          'Born in Tagaste in North Africa in 354, Augustine spent years searching through philosophy and worldly ambition before his conversion in Milan through the prayers of his mother, St Monica, and the preaching of St Ambrose. As Bishop of Hippo, he became one of the greatest Doctors of the Church.',
      historicalContext:
          'Fourth- and fifth-century Roman North Africa during the twilight of the Western Roman Empire.',
      teachings:
          'Human hearts are made for God and remain restless until they rest in Him; grace heals and elevates human freedom.',
      quotation:
          'Thou hast made us for Thyself, O Lord, and our heart is restless until it rests in Thee.',
      quotationAttribution: 'St Augustine of Hippo, Confessions, Book I, 1',
      relatedPrayerTitle: 'Prayer of St Augustine',
      relatedPrayerText:
          'Breathe in me, O Holy Spirit, that my thoughts may all be holy. Act in me, O Holy Spirit, that my work, too, may be holy. Draw my heart, O Holy Spirit, that I love but what is holy. Amen.',
    ),
    SaintEntry(
      id: 'st-teresa-avila',
      name: 'St Teresa of Ávila',
      feastLabel: '15 October',
      month: 10,
      day: 15,
      patronage: 'Writers, those in need of grace in prayer, Spain',
      biography:
          'Born in Ávila, Spain in 1515, Teresa entered the Carmelite order and led a courageous renewal of contemplative life alongside St John of the Cross. Her classics The Interior Castle and The Way of Perfection earned her recognition as a Doctor of the Church.',
      historicalContext:
          'Sixteenth-century Spain during the Catholic Reformation, when Teresa founded seventeen reformed Carmelite convents.',
      teachings:
          'Mental prayer is nothing else than an intimate sharing between friends—taking time frequently to be alone with Him who we know loves us.',
      quotation:
          'Let nothing disturb you, let nothing frighten you. All things are passing; God never changes. Patience obtains all things.',
      quotationAttribution: 'St Teresa of Ávila, Bookmark Poem (Nada te turbe)',
      relatedPrayerTitle: 'St Teresa’s Prayer of Peace',
      relatedPrayerText:
          'Lord, let nothing disturb me and nothing frighten me today. Keep my heart steadfast in patience, knowing that whoever has You lacks nothing. Amen.',
    ),
    SaintEntry(
      id: 'st-thomas-aquinas',
      name: 'St Thomas Aquinas',
      feastLabel: '28 January',
      month: 1,
      day: 28,
      patronage: 'Students, schools, universities, theologians',
      biography:
          'Born in Roccasecca, Italy around 1225, Thomas joined the Dominican Order and studied under St Albert the Great. Known as the Angelic Doctor, he authored the Summa Theologiae and the great Eucharistic hymns Pange Lingua and Adoro Te Devote.',
      historicalContext:
          'Thirteenth-century Europe during the rise of the great medieval universities in Paris and Naples.',
      teachings:
          'Faith and reason are harmonious gifts from the same Creator; truth leads the mind to adore God, above all in the Blessed Sacrament.',
      quotation:
          'To one who has faith, no explanation is necessary. To one without faith, no explanation is possible.',
      quotationAttribution: 'Traditional summary of St Thomas Aquinas’s teaching on faith',
      relatedPrayerTitle: 'Prayer Before Study (St Thomas Aquinas)',
      relatedPrayerText:
          'Creator of all things, true source of light and wisdom, pour forth a ray of Your brightness upon my mind today. Guide my understanding, my speech, and my work to Your glory. Amen.',
    ),
    SaintEntry(
      id: 'st-patrick',
      name: 'St Patrick, Bishop',
      feastLabel: '17 March',
      month: 3,
      day: 17,
      patronage: 'Ireland, engineers, missionaries',
      biography:
          'Kidnapped from Roman Britain as a teenager and enslaved in Ireland, Patrick turned to constant prayer during his captivity. After escaping and becoming a bishop, he returned willingly to Ireland to preach the Gospel of the Holy Trinity.',
      historicalContext:
          'Fifth-century Britain and Ireland on the frontier of the Roman world.',
      teachings:
          'Forgiveness of enemies, fearless trust in the Holy Trinity, and awareness of Christ surrounding us in every moment of the day.',
      quotation:
          'Christ with me, Christ before me, Christ behind me, Christ in me.',
      quotationAttribution: 'St Patrick’s Breastplate (Lorica of St Patrick)',
      relatedPrayerTitle: 'Short Breastplate of St Patrick',
      relatedPrayerText:
          'Christ be with me, Christ within me, Christ behind me, Christ before me, Christ beside me to win me, Christ to comfort and restore me today. Amen.',
    ),
    SaintEntry(
      id: 'st-padre-pio',
      name: 'St Pio of Pietrelcina (Padre Pio)',
      feastLabel: '23 September',
      month: 9,
      day: 23,
      patronage: 'Confessors, civil defence volunteers, those suffering in body or soul',
      biography:
          'Francesco Forgione was born in Pietrelcina, Italy in 1887 and became a Capuchin Franciscan friar. For fifty years at San Giovanni Rotondo he bore the stigmata, spent countless hours hearing confessions, and founded the Home for the Relief of Suffering hospital.',
      historicalContext:
          'Twentieth-century southern Italy through two World Wars, where pilgrims travelled from across the globe to attend his Mass and confession.',
      teachings:
          'Persevering prayer, frequent Confession, devotion to the Eucharist and the Rosary, and turning worry into trust.',
      quotation:
          'Pray, hope, and don’t worry. Worry is useless. God is merciful and will hear your prayer.',
      quotationAttribution: 'St Pio of Pietrelcina',
      relatedPrayerTitle: 'Stay With Me, Lord (St Padre Pio)',
      relatedPrayerText:
          'Stay with me, Lord, for it is necessary to have You present so that I do not forget You. Stay with me, Jesus, for I am weak and I need Your strength today. Amen.',
    ),
    SaintEntry(
      id: 'st-john-henry-newman',
      name: 'St John Henry Newman',
      feastLabel: '9 October',
      month: 10,
      day: 9,
      patronage: 'Educators, converts, England’s Catholic intellectual heritage',
      biography:
          'An Oxford scholar and preacher who entered the Catholic Church in 1845, John Henry Newman founded the Birmingham Oratory, championed the role of conscience and the laity, and was created a cardinal in 1879. Canonised in 2019.',
      historicalContext:
          'Nineteenth-century Victorian England, during the renewal of Catholic parish and intellectual life.',
      teachings:
          'Every person has a unique mission entrusted by God; conscience is the aboriginal Vicar of Christ calling us to truth.',
      quotation:
          'God has created me to do Him some definite service. He has committed some work to me which He has not committed to another.',
      quotationAttribution: 'St John Henry Newman, Meditations and Devotions',
      relatedPrayerTitle: 'Prayer of St John Henry Newman',
      relatedPrayerText:
          'Lord, I am created to do something for which no one else is created. Therefore I will trust You; wherever I am today, I can never be thrown away. Amen.',
    ),
    SaintEntry(
      id: 'st-monica',
      name: 'St Monica',
      feastLabel: '27 August',
      month: 8,
      day: 27,
      patronage: 'Mothers, wives, families praying for loved ones away from the faith',
      biography:
          'Born in North Africa in 331, Monica endured a difficult marriage and decades of anxiety over her son Augustine’s wandering life. Through patient charity and unceasing prayer, she lived to witness his baptism before her peaceful death at Ostia.',
      historicalContext:
          'Fourth-century North Africa and Italy in the early post-Constantinian Church.',
      teachings:
          'Persevering intercessory prayer for family members is never wasted; God works in His own time.',
      quotation:
          'Nothing is far from God.',
      quotationAttribution: 'St Monica, recorded by St Augustine in Confessions, Book IX, 11',
      relatedPrayerTitle: 'Prayer to St Monica for Loved Ones',
      relatedPrayerText:
          'St Monica, model of persevering prayer, intercede for our family members and all those who have drifted from the faith, that they may return to the mercy of Christ. Amen.',
    ),
    SaintEntry(
      id: 'st-maximilian-kolbe',
      name: 'St Maximilian Kolbe',
      feastLabel: '14 August',
      month: 8,
      day: 14,
      patronage: 'Families, prisoners, journalists, those struggling with addiction',
      biography:
          'A Polish Conventual Franciscan priest and missionary, Fr Maximilian promoted devotion to the Immaculate Conception through print and radio. Imprisoned at Auschwitz in 1941, he stepped forward to take the place of a condemned father of a family.',
      historicalContext:
          'Poland and Japan in the early twentieth century, culminating in his martyrdom at Auschwitz during World War II.',
      teachings:
          'Self-giving charity overcomes hatred; consecration to Mary leads directly to fearless love of Christ.',
      quotation:
          'No one in the world can change Truth. What we can do and should do is to seek truth and to serve it when we have found it.',
      quotationAttribution: 'St Maximilian Kolbe',
      relatedPrayerTitle: 'Prayer to St Maximilian Kolbe',
      relatedPrayerText:
          'St Maximilian Kolbe, martyr of charity, obtain for us a generous heart ready to put love of God and neighbour above our own comfort. Amen.',
    ),
    SaintEntry(
      id: 'st-john-paul-ii',
      name: 'St John Paul II, Pope',
      feastLabel: '22 October',
      month: 10,
      day: 22,
      patronage: 'World Youth Day, families, defending human dignity',
      biography:
          'Karol Wojtyła, born in Wadowice, Poland in 1920, served as Bishop of Rome from 1978 to 2005. He proclaimed Divine Mercy, championed the dignity of every human person, and inspired millions of young Catholics across the globe.',
      historicalContext:
          'Late twentieth-century Europe and the global Church through the Cold War and into the Third Millennium.',
      teachings:
          'Do not be afraid to open wide the doors to Christ; human life and family are sacred gifts of God.',
      quotation:
          'Do not be afraid. Open wide the doors for Christ.',
      quotationAttribution: 'St John Paul II, Inaugural Homily, 22 October 1978',
      relatedPrayerTitle: 'Prayer of Trust (St John Paul II)',
      relatedPrayerText:
          'Lord Jesus, drive fear from our hearts and help us open wide the doors of our lives, our families, and our work to Your grace. Amen.',
    ),
    SaintEntry(
      id: 'st-mother-teresa',
      name: 'St Teresa of Calcutta',
      feastLabel: '5 September',
      month: 9,
      day: 5,
      patronage: 'Missionaries of Charity, the poor, caregivers',
      biography:
          'Born Agnes Gonxha Bojaxhiu in Skopje in 1910, Mother Teresa founded the Missionaries of Charity in Calcutta to serve the poorest of the poor—the dying, the abandoned, and the forgotten—seeing Christ Himself in every suffering person.',
      historicalContext:
          'Twentieth-century India and the worldwide mission of the Missionaries of Charity.',
      teachings:
          'We are called not necessarily to do great things, but small things with great love, beginning in our own home.',
      quotation:
          'Not all of us can do great things. But we can do small things with great love.',
      quotationAttribution: 'St Teresa of Calcutta',
      relatedPrayerTitle: 'Prayer of St Teresa of Calcutta',
      relatedPrayerText:
          'Lord, help me to see Your face in everyone I meet today, especially the lonely, the burdened, and those most easily overlooked. Amen.',
    ),
    SaintEntry(
      id: 'st-catherine-siena',
      name: 'St Catherine of Siena',
      feastLabel: '29 April',
      month: 4,
      day: 29,
      patronage: 'Europe, Italy, nurses, peacemakers',
      biography:
          'A lay Dominican tertiary born in Siena in 1347, Catherine cared for the plague-stricken, counselled popes and rulers to heal divisions in the Church, and dictated The Dialogue. She was declared a Doctor of the Church in 1970.',
      historicalContext:
          'Fourteenth-century Italy during the Avignon Papacy and the Great Western Schism.',
      teachings:
          'Self-knowledge in the light of God’s mercy ignites bold love for the Church and neighbour.',
      quotation:
          'Be who God meant you to be and you will set the world on fire.',
      quotationAttribution: 'St Catherine of Siena (paraphrase of Letter 368)',
      relatedPrayerTitle: 'Prayer to St Catherine of Siena',
      relatedPrayerText:
          'St Catherine, Doctor of the Church, pray that we may know God’s mercy deeply and serve His Church with courage and fidelity. Amen.',
    ),
    SaintEntry(
      id: 'st-anthony-padua',
      name: 'St Anthony of Padua',
      feastLabel: '13 June',
      month: 6,
      day: 13,
      patronage: 'Lost things, the poor, travellers, preachers',
      biography:
          'Born in Lisbon in 1195, Fernando joined the Franciscans as Anthony and became renowned across Italy and France for his scriptural preaching and care for the poor. He was named the Evangelical Doctor of the Church.',
      historicalContext:
          'Early thirteenth-century Portugal, Italy, and southern France during the first generation of the Franciscan movement.',
      teachings:
          'Actions speak louder than words; let our words teach and our actions speak.',
      quotation:
          'Actions speak louder than words; let your words teach and your actions speak.',
      quotationAttribution: 'St Anthony of Padua, Sermons',
      relatedPrayerTitle: 'Prayer to St Anthony of Padua',
      relatedPrayerText:
          'St Anthony, friend of the poor and faithful preacher of the Gospel, help us recover whatever peace, grace, or trust we have misplaced, and guide us back to Christ. Amen.',
    ),
  ];

  /// Returns the exact feast-day saint if one matches [day], otherwise a
  /// deterministic daily saint so every day of the year has a Saint of the Day.
  static SaintEntry forDay(DateTime day) {
    for (final SaintEntry s in entries) {
      if (s.month == day.month && s.day == day.day) return s;
    }
    final DateTime d = DateTime.utc(day.year, day.month, day.day);
    final int idx = d.difference(DateTime.utc(2026, 1, 1)).inDays;
    return entries[((idx % entries.length) + entries.length) % entries.length];
  }

  static SaintEntry? byId(String id) {
    for (final SaintEntry s in entries) {
      if (s.id == id) return s;
    }
    return null;
  }

  static Set<String> favouriteIds() {
    final String? raw = AppStorage.getStr(favouritesKey);
    if (raw == null) return <String>{};
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <String>{};
      return <String>{
        for (final Object? x in decoded)
          if (x is String) x,
      };
    } catch (_) {
      return <String>{};
    }
  }

  static bool isFavourite(String id) => favouriteIds().contains(id);

  static bool toggleFavourite(String id, {DateTime? now}) {
    final Set<String> set = favouriteIds();
    final bool nowFav = set.add(id);
    if (!nowFav) set.remove(id);
    AppStorage.setStr(favouritesKey, jsonEncode(set.toList()..sort()));
    AppAnalytics.track(
      'saint_favourite_toggled',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'id': id, 'saved': nowFav},
      now: now,
    );
    return nowFav;
  }
}
