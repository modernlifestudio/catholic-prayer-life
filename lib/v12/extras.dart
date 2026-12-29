import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/day_math.dart';
import '../core/ui_copy.dart';
import '../data/app_analytics.dart';
import '../data/app_storage.dart';
import '../data/church_calendar.dart';
import '../data/intentions_feed.dart';

/// 1.2.0 additions (Tom, 25 Nov 2026, 13:46): daily Scripture, the saint or
/// feast of the day with a prayer, the Pope's monthly intention, the studio
/// book page, family prompts, breath prayers and novena day tracking.
/// Everything here works offline; links are the only network use.

class Passage {
  const Passage(this.ref, this.text);
  final String ref;
  final String text;
}

/// Douay-Rheims only (public domain). Built by tool/scripture/build.py.
class Scripture {
  const Scripture._();

  static const String assetPath = 'assets/data/scripture.json';
  static List<Passage> _daily = <Passage>[];
  static Map<String, List<Passage>> _by = <String, List<Passage>>{};

  /// Today's Mass readings are linked, never shipped (lectionary
  /// translations are copyrighted).
  static const String massReadingsUrl =
      'https://www.vaticannews.va/en/word-of-the-day.html';

  static Future<void> load() async {
    try {
      install(await rootBundle.loadString(assetPath));
    } catch (_) {}
  }

  static void install(String raw) {
    final Map<String, dynamic> d = jsonDecode(raw) as Map<String, dynamic>;
    List<Passage> list(dynamic l) => <Passage>[
      for (final dynamic x in l as List<dynamic>)
        Passage('${(x as Map<String, dynamic>)['ref']}', '${x['text']}'),
    ];
    _daily = list(d['daily']);
    _by = <String, List<Passage>>{
      for (final MapEntry<String, dynamic> e
          in (d['byChapter'] as Map<String, dynamic>).entries)
        e.key: list(e.value),
    };
  }

  static bool get loaded => _daily.isNotEmpty;

  static Passage? forDay(DateTime day) {
    if (_daily.isEmpty) return null;
    final int n = DayMath.daysBetween(DateTime(day.year), day);
    return _daily[(n + day.year) % _daily.length];
  }

  /// Passages for a book chapter ("HEALING PRAYERS" → "Healing") or a hub
  /// ("Family", "Remember").
  static List<Passage> forChapter(String name) =>
      _by[chapterKey(name)] ?? const <Passage>[];

  static String chapterKey(String name) {
    String s = name.trim();
    s = s.replaceAll(RegExp(r'\s+PRAYERS$'), '');
    s = s.replaceAll(RegExp(r'\s+Prayers$'), '');
    if (s == s.toUpperCase()) s = sentenceCaseTitle(s);
    return s;
  }
}

/// "MENTAL AND EMOTIONAL WELLBEING PRAYERS" → "Mental and Emotional
/// Wellbeing Prayers". Used so no heading in the app is set in capitals.
String sentenceCaseTitle(String s) {
  if (s != s.toUpperCase() || s.toLowerCase() == s) return s;
  const Set<String> small = <String>{'and', 'of', 'the', 'for', 'in', 'a', 'to', 'at', 'on', 'with'};
  final List<String> words = s.toLowerCase().split(' ');
  for (int i = 0; i < words.length; i++) {
    final String w = words[i];
    if (w.isEmpty) continue;
    if (i > 0 && small.contains(w)) continue;
    words[i] = w[0].toUpperCase() + w.substring(1);
  }
  return words.join(' ');
}

/// The Pope's monthly intention: the topic (a short fact) and one sentence in
/// our own words; the full text is linked, not copied.
class PopeIntention {
  const PopeIntention._();

  static const String url = 'https://www.popesprayer.va/pray/#intentions';

  /// 2026 intentions of Pope Leo XIV (published by the Pope's Worldwide
  /// Prayer Network, 1 July 2025). Summaries are ours.
  static const Map<int, Map<int, List<String>>> _byYear = <int, Map<int, List<String>>>{
    2026: <int, List<String>>{
      1: <String>['For prayer with the Word of God', 'That praying with Scripture may feed our lives and our communities.'],
      2: <String>['For children with incurable diseases', 'For sick children and their families: care, support and hope.'],
      3: <String>['For disarmament and peace', 'That nations choose dialogue over weapons.'],
      4: <String>['For priests in crisis', 'For priests struggling in their vocation, and for communities to support them.'],
      5: <String>['That everyone might have food', 'That food is not wasted and everyone has enough.'],
      6: <String>['For the values of sports', 'That sport may build peace, respect and friendship.'],
      7: <String>['For respect for human life', 'That every human life is protected as God\'s gift.'],
      8: <String>['For evangelization in the city', 'That lonely city-dwellers may find the Gospel and community.'],
      9: <String>['For the care of water', 'That everyone may have fair access to clean water.'],
      10: <String>['For mental health ministry', 'For care of people with mental illness, without stigma.'],
      11: <String>['For the proper use of wealth', 'That wealth serves the common good and those who have less.'],
      12: <String>['For single-parent families', 'For families missing a mother or father: support and strength.'],
    },
    // 2027 intentions of Pope Leo XIV, officially published by the Pope's
    // Worldwide Prayer Network and Vatican News on 30 January 2026:
    // https://www.vaticannews.va/en/pope/news/2026-01/pope-worldwide-prayer-network-2027-intentions.html
    // Titles are the official wording in each language (es/fr/it PDFs on
    // popesprayer.va, pt from Vatican News); summaries are ours.
    // Never invent an intention: a month with no published entry shows no card.
    2027: <int, List<String>>{
      1: <String>['That the power of prayer might be discovered', 'That we may find in prayer a real meeting with the Lord that changes us.'],
      2: <String>['That those who care for others might receive care', 'For carers, doctors and nurses: the support they need to keep giving hope.'],
      3: <String>['That the dignity of human life might be respected', 'That we see the worth of every person, not only what they produce.'],
      4: <String>['That art might be a gift that humanizes', 'That art may lift our spirits and show us the beauty of God’s creation.'],
      5: <String>['That there be job opportunities for everyone', 'That new technology brings dignified work, and that young and old build the future together.'],
      6: <String>['For the good use of artificial intelligence', 'That artificial intelligence serves human dignity and is used wisely.'],
      7: <String>['For grandparents and the elderly', 'That we value the faith and wisdom of older people and learn from them.'],
      8: <String>['For the vocation of young people', 'That young people searching for their path find a companion in Jesus.'],
      9: <String>['For integral ecological conversion', 'That we care for creation with justice and live more gratefully.'],
      10: <String>['For Christian communities', 'That every parish and group reaches out and forms new disciples.'],
      11: <String>['For the integration of migrants', 'That migrants and displaced people find communities that welcome them.'],
      12: <String>['For the Christian vocation of the family', 'That Christian families may be homes of faith, hope and love.'],
    },
  };

  /// The same intentions in the other app languages (titles follow the
  /// Network's own wording where published; summaries are ours).
  static const Map<String, Map<int, Map<int, List<String>>>> _l10n = <String, Map<int, Map<int, List<String>>>>{
    'es': <int, Map<int, List<String>>>{
      2026: <int, List<String>>{
        11: <String>['Por el buen uso de la riqueza', 'Que la riqueza sirva al bien común y a los que tienen menos.'],
        12: <String>['Por las familias monoparentales', 'Por las familias a las que les falta una madre o un padre: apoyo y fortaleza.'],
      },
      2027: <int, List<String>>{
        1: <String>['Por el descubrimiento de la fuerza de la oración', 'Que encontremos en la oración un encuentro real con el Señor que nos transforma.'],
        2: <String>['Por el cuidado de quienes cuidan', 'Por los cuidadores, médicos y enfermeros: el apoyo que necesitan para seguir dando esperanza.'],
        3: <String>['Por el respeto de la dignidad de la vida humana', 'Que veamos el valor de cada persona, no solo lo que produce.'],
        4: <String>['Por el arte como don que humaniza', 'Que el arte eleve nuestro espíritu y nos muestre la belleza de la creación de Dios.'],
        5: <String>['Por las oportunidades laborales para todos', 'Que la tecnología traiga un trabajo digno y que jóvenes y mayores construyan juntos el futuro.'],
        6: <String>['Por un buen uso de la inteligencia artificial', 'Que la inteligencia artificial sirva a la dignidad humana y se use con sabiduría.'],
        7: <String>['Por los abuelos y ancianos', 'Que valoremos la fe y la sabiduría de los mayores y aprendamos de ellos.'],
        8: <String>['Por la vocación de los jóvenes', 'Que los jóvenes que buscan su camino encuentren en Jesús un compañero.'],
        9: <String>['Por la conversión ecológica integral', 'Que cuidemos la creación con justicia y vivamos con más gratitud.'],
        10: <String>['Por las comunidades cristianas', 'Que cada parroquia y grupo salga al encuentro y forme nuevos discípulos.'],
        11: <String>['Por la integración de los migrantes', 'Que los migrantes y desplazados encuentren comunidades que los acojan.'],
        12: <String>['Por la vocación cristiana de la familia', 'Que las familias cristianas sean hogares de fe, esperanza y amor.'],
      },
    },
    'fr': <int, Map<int, List<String>>>{
      2026: <int, List<String>>{
        11: <String>['Pour le bon usage de la richesse', 'Que la richesse serve le bien commun et les plus démunis.'],
        12: <String>['Pour les familles monoparentales', 'Pour les familles privées d’une mère ou d’un père : soutien et force.'],
      },
      2027: <int, List<String>>{
        1: <String>['Pour la découverte de la force de la prière', 'Que nous trouvions dans la prière une vraie rencontre avec le Seigneur qui nous transforme.'],
        2: <String>['Pour le soutien des personnes qui prennent soin des autres', 'Pour les aidants, médecins et soignants : le soutien dont ils ont besoin pour continuer à donner l’espérance.'],
        3: <String>['Pour le respect de la dignité de la vie humaine', 'Que nous voyions la valeur de chaque personne, et pas seulement ce qu’elle produit.'],
        4: <String>['Pour l’art, un don qui humanise', 'Que l’art élève notre esprit et nous montre la beauté de la création de Dieu.'],
        5: <String>['Pour des opportunités de travail pour tous', 'Que la technologie ouvre à un travail digne et que jeunes et anciens bâtissent ensemble l’avenir.'],
        6: <String>['Pour un bon usage de l’intelligence artificielle', 'Que l’intelligence artificielle serve la dignité humaine et soit utilisée avec sagesse.'],
        7: <String>['Pour les grands-parents et les personnes âgées', 'Que nous sachions valoriser la foi et la sagesse des anciens et apprendre d’eux.'],
        8: <String>['Pour la vocation des jeunes', 'Que les jeunes qui cherchent leur chemin trouvent en Jésus un compagnon.'],
        9: <String>['Pour une conversion écologique intégrale', 'Que nous prenions soin de la création avec justice et vivions avec plus de gratitude.'],
        10: <String>['Pour les communautés chrétiennes', 'Que chaque paroisse et chaque groupe rayonne et forme de nouveaux disciples.'],
        11: <String>['Pour l’intégration des migrants', 'Que les migrants et les personnes déplacées trouvent des communautés qui les accueillent.'],
        12: <String>['Pour la vocation chrétienne de la famille', 'Que les familles chrétiennes soient des foyers de foi, d’espérance et d’amour.'],
      },
    },
    'pt': <int, Map<int, List<String>>>{
      2026: <int, List<String>>{
        11: <String>['Pelo bom uso da riqueza', 'Que a riqueza sirva o bem comum e os que têm menos.'],
        12: <String>['Pelas famílias monoparentais', 'Pelas famílias a quem falta uma mãe ou um pai: apoio e força.'],
      },
      2027: <int, List<String>>{
        1: <String>['Pela descoberta da força da oração', 'Que encontremos na oração um verdadeiro encontro com o Senhor que nos transforma.'],
        2: <String>['Pelo cuidado dos que cuidam da saúde integral dos outros', 'Pelos cuidadores, médicos e enfermeiros: o apoio de que precisam para continuar a dar esperança.'],
        3: <String>['Pelo respeito pela dignidade da vida humana', 'Que vejamos o valor de cada pessoa, e não apenas o que ela produz.'],
        4: <String>['Pela arte como dom que humaniza', 'Que a arte eleve o nosso espírito e nos mostre a beleza da criação de Deus.'],
        5: <String>['Por oportunidades de trabalho para todos', 'Que a tecnologia traga trabalho digno e que jovens e idosos construam juntos o futuro.'],
        6: <String>['Pelo bom uso da inteligência artificial', 'Que a inteligência artificial sirva a dignidade humana e seja usada com sabedoria.'],
        7: <String>['Pelos avós e idosos', 'Que valorizemos a fé e a sabedoria dos mais velhos e aprendamos com eles.'],
        8: <String>['Pela vocação dos jovens', 'Que os jovens que procuram o seu caminho encontrem em Jesus um companheiro.'],
        9: <String>['Por uma conversão ecológica integral', 'Que cuidemos da criação com justiça e vivamos com mais gratidão.'],
        10: <String>['Pelas comunidades cristãs', 'Que cada paróquia e grupo saia ao encontro dos outros e forme novos discípulos.'],
        11: <String>['Pela integração dos migrantes', 'Que os migrantes e deslocados encontrem comunidades que os acolham.'],
        12: <String>['Pela vocação cristã da família', 'Que as famílias cristãs sejam lares de fé, esperança e amor.'],
      },
    },
    'it': <int, Map<int, List<String>>>{
      2026: <int, List<String>>{
        11: <String>['Per il buon uso della ricchezza', 'Che la ricchezza serva il bene comune e chi ha di meno.'],
        12: <String>['Per le famiglie monoparentali', 'Per le famiglie a cui manca una madre o un padre: sostegno e forza.'],
      },
      2027: <int, List<String>>{
        1: <String>['Per la scoperta della forza della preghiera', 'Che troviamo nella preghiera un vero incontro con il Signore che ci trasforma.'],
        2: <String>['Per la cura di chi si prende cura degli altri', 'Per chi assiste, medici e infermieri: il sostegno di cui hanno bisogno per continuare a donare speranza.'],
        3: <String>['Per il rispetto della dignità della vita umana', 'Che vediamo il valore di ogni persona, non solo ciò che produce.'],
        4: <String>['Per l’arte, dono che umanizza', 'Che l’arte elevi il nostro spirito e ci mostri la bellezza della creazione di Dio.'],
        5: <String>['Per le opportunità lavorative per tutti', 'Che la tecnologia porti un lavoro dignitoso e che giovani e anziani costruiscano insieme il futuro.'],
        6: <String>['Per un buon uso dell’intelligenza artificiale', 'Che l’intelligenza artificiale serva la dignità umana e sia usata con saggezza.'],
        7: <String>['Per i nonni e gli anziani', 'Che sappiamo apprezzare la fede e la saggezza degli anziani e imparare da loro.'],
        8: <String>['Per la vocazione dei giovani', 'Che i giovani in cerca della loro strada trovino in Gesù un compagno.'],
        9: <String>['Per una conversione ecologica integrale', 'Che custodiamo il creato con giustizia e viviamo con più gratitudine.'],
        10: <String>['Per le comunità cristiane', 'Che ogni parrocchia e gruppo esca incontro agli altri e formi nuovi discepoli.'],
        11: <String>['Per l’integrazione dei migranti', 'Che i migranti e gli sfollati trovino comunità che li accolgano.'],
        12: <String>['Per la vocazione cristiana della famiglia', 'Che le famiglie cristiane siano case di fede, speranza e amore.'],
      },
    },
  };

  /// The intention for [d]'s month: the downloaded feed first (see
  /// [IntentionsFeed]), then the bundled list, else null (no card is shown).
  static ({String title, String summary})? forMonth(DateTime d) {
    final FeedIntention? f = IntentionsFeed.entry(d.year, d.month, UiCopy.code);
    if (f != null) return (title: f.title, summary: f.summary);
    final List<String>? m = _byYear[d.year]?[d.month];
    if (m == null) return null;
    final List<String>? t = _l10n[UiCopy.code]?[d.year]?[d.month];
    if (t != null) return (title: t[0], summary: t[1]);
    return (title: m[0], summary: m[1]);
  }

  @visibleForTesting
  static Map<String, Map<int, Map<int, List<String>>>> get debugL10n => _l10n;

  @visibleForTesting
  static Map<int, Map<int, List<String>>> get debugBundled => _byYear;
}

/// Links in Settings › More from Modern Life.
///
/// The book row opens the studio book page, not Amazon and not an
/// Associates tag (the app is not an Approved Mobile Application).
/// Paperback ASIN B0HDJ2TZW7 is the physical edition sold on that page;
/// the Kindle ASIN is B0HDHP5QZ1.
class MoreFromModernLife {
  const MoreFromModernLife._();

  /// Hidden until Catholic Family has a public App Store listing.
  static const bool showCatholicFamily = false;

  static const String bookUrl =
      'https://modernlife.studio/catholic-prayers-book/?from=prayerlife_app';
  static const String studioUrl =
      'https://modernlife.studio/?from=prayerlife_app';
  static const String catholicFamilyAppId = '6827214727';
  static const String campaignToken = 'prayerlife-more';
  static const String providerToken = '129238607';

  static final Uri bookUri = Uri.parse(bookUrl);
  static final Uri studioUri = Uri.parse(studioUrl);
  static final Uri catholicFamilyUri = Uri.https(
    'apps.apple.com',
    '/app/id$catholicFamilyAppId',
    <String, String>{'pt': providerToken, 'ct': campaignToken},
  );

  /// Other Catholic apps from Modern Life Studio.
  static const String pontifexAppId = '6846537971';
  static const String spreadTheGospelAppId = '6846736972';

  static Uri _appUri(String appId) => Uri.https(
    'apps.apple.com',
    '/app/id$appId',
    <String, String>{'pt': providerToken, 'ct': campaignToken},
  );

  static final Uri pontifexUri = _appUri(pontifexAppId);
  static final Uri spreadTheGospelUri = _appUri(spreadTheGospelAppId);

  /// The apps listed in Settings, in order. Catholic Family only appears
  /// once [showCatholicFamily] is true. Apps outside the Catholic range
  /// are never listed.
  static List<({String id, String name, Uri uri})> get appLinks =>
      <({String id, String name, Uri uri})>[
        (id: pontifexAppId, name: 'Pontifex', uri: pontifexUri),
        (
          id: spreadTheGospelAppId,
          name: 'Spread the Gospel',
          uri: spreadTheGospelUri,
        ),
        if (showCatholicFamily)
          (
            id: catholicFamilyAppId,
            name: 'Catholic Family',
            uri: catholicFamilyUri,
          ),
      ];

  static const MethodChannel _storeChannel = MethodChannel('prayerlife/store');

  /// Opens another app's App Store page in the native App Store sheet
  /// (`SKStoreProductViewController`). If the sheet is not available, the
  /// App Store link opens instead.
  static void recordCrossLinkTap(String placement) {
    AppAnalytics.track(
      'cross_link_tap',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'placement': placement},
    );
  }

  static Future<void> openApp(String appId, Uri fallback) async {
    AppAnalytics.track(
      'cross_link_tap',
      AnalyticsCategory.engagement,
      properties: <String, Object>{'placement': 'settings', 'product': appId},
    );
    final Future<bool> Function(Uri uri)? hook = debugOpen;
    if (hook != null) {
      await hook(fallback);
      return;
    }
    try {
      final bool? shown = await _storeChannel.invokeMethod<bool>(
        'showProduct',
        <String, String>{'id': appId},
      );
      if (shown ?? false) return;
    } catch (_) {}
    await open(fallback);
  }

  /// Test hook: when set, used instead of [launchUrl].
  @visibleForTesting
  static Future<bool> Function(Uri uri)? debugOpen;

  static Future<void> open(Uri uri) async {
    final Future<bool> Function(Uri uri)? hook = debugOpen;
    if (hook != null) {
      await hook(uri);
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

enum ChurchDayKind { lord, mary, saint, none }

/// A traditional prayer for the feast or saint of the day. Nothing is
/// invented: the saint's invocation is the form of the Litany of the Saints
/// ("Saint N., pray for us"), and the linked prayer is a public-domain or
/// book prayer already in the app.
class ChurchDayPrayer {
  const ChurchDayPrayer._();

  /// Glory Be (Essential), Sub tuum praesidium (Essential), All Saints collect.
  static const String gloryBe = 'cpl-0011';
  static const String subTuum = 'cpl-0021';
  static const String allSaints = 'cpl-0724';

  static ChurchDayKind kindOf(Celebration c) {
    final String id = c.id;
    if (c.rank == CelebrationRank.weekday) return ChurchDayKind.none;
    if (RegExp(r'mary|virgin_mary|our_lady|blessed_virgin|mother_of_god|immaculate|assumption|annunciation|rosary|sorrows')
            .hasMatch(id) &&
        !id.contains('magdalene') &&
        !id.contains('_martha')) {
      return ChurchDayKind.mary;
    }
    if (RegExp(r'lord|christ|jesus|trinity|holy_spirit|pentecost|holy_family|sacred_heart|epiphany|nativity_of_the_lord|cross|body_and_blood|baptism_of|transfiguration|easter|palm_sunday|ascension')
            .hasMatch(id) ||
        c.rank == CelebrationRank.sunday) {
      return ChurchDayKind.lord;
    }
    return ChurchDayKind.saint;
  }

  /// "Saint Catherine of Alexandria, Virgin and Martyr" → "Saint Catherine
  /// of Alexandria, pray for us." (localised).
  static String? invocation(Celebration c) {
    final ChurchDayKind k = kindOf(c);
    if (k == ChurchDayKind.mary) return _mary[UiCopy.code] ?? _mary['en'];
    if (k != ChurchDayKind.saint) return null;
    final String who = c.name.split(',').first.trim();
    final bool plural = RegExp(r'^(Saints|Santos|Santas|Saintes?s|Santi|Sante|Ss)\b| and | y | et | e ').hasMatch(who);
    final String tail = (plural ? _many : _one)[UiCopy.code] ?? (plural ? _many : _one)['en']!;
    return '$who, $tail';
  }

  static String prayerIdFor(Celebration c) => switch (kindOf(c)) {
    ChurchDayKind.mary => subTuum,
    ChurchDayKind.saint => allSaints,
    _ => gloryBe,
  };

  static const Map<String, String> _one = <String, String>{
    'en': 'pray for us.', 'es': 'ruega por nosotros.', 'fr': 'priez pour nous.',
    'pt': 'rogai por nós.', 'it': 'prega per noi.',
  };
  static const Map<String, String> _many = <String, String>{
    'en': 'pray for us.', 'es': 'rogad por nosotros.', 'fr': 'priez pour nous.',
    'pt': 'rogai por nós.', 'it': 'pregate per noi.',
  };
  static const Map<String, String> _mary = <String, String>{
    'en': 'Holy Mary, Mother of God, pray for us.',
    'es': 'Santa María, Madre de Dios, ruega por nosotros.',
    'fr': 'Sainte Marie, Mère de Dieu, priez pour nous.',
    'pt': 'Santa Maria, Mãe de Deus, rogai por nós.',
    'it': 'Santa Maria, Madre di Dio, prega per noi.',
  };

  /// The prayer id that is free today because it belongs to Today in the
  /// Church (a 1.2.0 free item).
  static String? freeIdFor(DateTime day) {
    final Celebration? c = focus(day);
    if (c == null) return null;
    return prayerIdFor(c);
  }

  /// The celebration the prayer is for: the day's principal celebration, or
  /// on a plain weekday the first optional memorial (so the saint of the day
  /// still gets a prayer).
  static Celebration? focus(DateTime day) {
    final Celebration? c = ChurchCalendar.principal(day);
    if (c == null || c.rank != CelebrationRank.weekday) return c;
    final List<Celebration> optional = ChurchCalendar.optionalOn(day);
    return optional.isEmpty ? c : optional.first;
  }
}

/// Gentle topics shown after the family wheel lands. Topics, not prayers.
class FamilyPrompts {
  const FamilyPrompts._();
  static const List<String> en = <String>[
    'Thank God for one good thing today',
    'Pray for someone who is ill',
    'Thank God for our food and those who provide it',
    'Ask Jesus to stay with us tonight',
    'Ask Mary to pray for our family',
    'Pray for safety for everyone we love',
    'Pray for someone who is lonely',
    'Say sorry to God for one thing',
    'Pray for those who have died',
    'Pray for peace in the world',
    'Pray for the Pope and our priests',
    'Ask St Joseph to protect our home',
  ];
}

/// Breath prayers: traditional words only, one half on the in-breath and one
/// on the out-breath.
class BreathPrayer {
  const BreathPrayer(this.inhale, this.exhale, this.source);
  final String inhale;
  final String exhale;
  final String source;

  /// The breath prayers in the app language (traditional vernacular forms;
  /// the psalm verse follows the Vulgate numbering, as Douay-Rheims does).
  static List<BreathPrayer> get all => _byLang[UiCopy.code] ?? _byLang['en']!;

  static const Map<String, List<BreathPrayer>> _byLang = <String, List<BreathPrayer>>{
    'en': <BreathPrayer>[
      BreathPrayer('Lord Jesus Christ, Son of God,', 'have mercy on me, a sinner.',
          'The Jesus Prayer (Luke 18:13; traditional)'),
      BreathPrayer('Be still,', 'and see that I am God.', 'Psalm 45:11 (Douay-Rheims)'),
      BreathPrayer('Jesus, Mary and Joseph,', 'I give you my heart and my soul.',
          'Traditional aspiration (Raccolta)'),
      BreathPrayer('Jesus,', 'I trust in You.', 'St Faustina, Diary 47 (“Jezu, ufam Tobie”)'),
    ],
    'es': <BreathPrayer>[
      BreathPrayer('Señor Jesucristo, Hijo de Dios,', 'ten piedad de mí, pecador.',
          'Oración de Jesús (Lucas 18,13; tradicional)'),
      BreathPrayer('Deteneos,', 'y reconoced que yo soy Dios.', 'Salmo 45,11 (Vulgata)'),
      BreathPrayer('Jesús, José y María,', 'os doy el corazón y el alma mía.',
          'Jaculatoria tradicional (Raccolta)'),
      BreathPrayer('Jesús,', 'en ti confío.', 'Santa Faustina, Diario 47 («Jezu, ufam Tobie»)'),
    ],
    'fr': <BreathPrayer>[
      BreathPrayer('Seigneur Jésus-Christ, Fils de Dieu,', 'aie pitié de moi, pécheur.',
          'Prière de Jésus (Luc 18,13 ; tradition)'),
      BreathPrayer('Arrêtez,', 'et sachez que je suis Dieu.', 'Psaume 45,11 (Vulgate)'),
      BreathPrayer('Jésus, Marie, Joseph,', 'je vous donne mon cœur et mon âme.',
          'Oraison jaculatoire traditionnelle (Raccolta)'),
      BreathPrayer('Jésus,', 'j’ai confiance en toi.', 'Sainte Faustine, Petit Journal 47 (« Jezu, ufam Tobie »)'),
    ],
    'pt': <BreathPrayer>[
      BreathPrayer('Senhor Jesus Cristo, Filho de Deus,', 'tende piedade de mim, pecador.',
          'Oração de Jesus (Lucas 18,13; tradicional)'),
      BreathPrayer('Parai,', 'e sabei que eu sou Deus.', 'Salmo 45,11 (Vulgata)'),
      BreathPrayer('Jesus, Maria e José,', 'eu vos dou o meu coração e a minha alma.',
          'Jaculatória tradicional (Raccolta)'),
      BreathPrayer('Jesus,', 'eu confio em Vós.', 'Santa Faustina, Diário 47 («Jezu, ufam Tobie»)'),
    ],
    'it': <BreathPrayer>[
      BreathPrayer('Signore Gesù Cristo, Figlio di Dio,', 'abbi pietà di me peccatore.',
          'Preghiera di Gesù (Luca 18,13; tradizionale)'),
      BreathPrayer('Fermatevi,', 'e riconoscete che io sono Dio.', 'Salmo 45,11 (Vulgata)'),
      BreathPrayer('Gesù, Giuseppe e Maria,', 'vi dono il cuore e l’anima mia.',
          'Giaculatoria tradizionale (Raccolta)'),
      BreathPrayer('Gesù,', 'confido in te.', 'Santa Faustina, Diario 47 («Jezu, ufam Tobie»)'),
    ],
  };
}

/// Nine-day novena companion: which day you are on, and an optional gentle
/// daily reminder. Stored on the device only.
class NovenaProgress {
  const NovenaProgress._();

  static String _key(String id) => 'novena_start:$id';

  static DateTime? started(String id) {
    final String? s = AppStorage.getStr(_key(id));
    return s == null ? null : DateTime.tryParse(s);
  }

  static void start(String id, DateTime today) {
    AppStorage.setStr(_prayedKey(id), null);
    AppStorage.setStr(
        _key(id), DateTime(today.year, today.month, today.day).toIso8601String());
  }

  static void stop(String id) {
    AppStorage.setStr(_prayedKey(id), null);
    AppStorage.setStr(_key(id), null);
  }

  static String _prayedKey(String id) => 'novena_prayed:$id';

  /// Days (1 to 9) the person marked as prayed. Kept on this device only.
  static Set<int> prayedDays(String id) =>
      (AppStorage.getStr(_prayedKey(id)) ?? '')
          .split(',')
          .map(int.tryParse)
          .whereType<int>()
          .toSet();

  /// Marks [day] (1 to 9) as prayed. Returns false when it was out of range or
  /// already marked, so one tap counts once per day.
  static bool markPrayed(String id, int day) {
    if (day < 1 || day > 9) return false;
    final Set<int> days = prayedDays(id);
    if (!days.add(day)) return false;
    final List<int> sorted = days.toList()..sort();
    AppStorage.setStr(_prayedKey(id), sorted.join(','));
    return true;
  }

  /// 1 to 9 while the novena is running, 10 when it is finished, null if
  /// it has not been started.
  static int? day(String id, DateTime now) {
    final DateTime? s = started(id);
    if (s == null) return null;
    final int d = DayMath.daysBetween(s, now) + 1;
    return d < 1 ? 1 : (d > 9 ? 10 : d);
  }
}

/// Book prayers gathered into the 1.2.0 hubs (no new texts: these are the
/// book's own prayers, already in the app and already translated).
class HubPrayers {
  const HubPrayers._();
  static const List<String> confession = <String>['cpl-0245', 'cpl-0246', 'cpl-0016', 'cpl-0247'];
  static const List<String> mass = <String>['cpl-0514', 'cpl-0515', 'cpl-0516', 'cpl-0528', 'cpl-0010', 'cpl-0517', 'cpl-0518', 'cpl-0530', 'cpl-0531'];
  static const List<String> family = <String>['cpl-0346', 'cpl-0348', 'cpl-0349', 'cpl-0355', 'cpl-0357', 'cpl-0409', 'cpl-0433', 'cpl-0323'];
  static const List<String> remember = <String>['cpl-0727', 'cpl-0632', 'cpl-0625', 'cpl-0634', 'cpl-0627'];
}
