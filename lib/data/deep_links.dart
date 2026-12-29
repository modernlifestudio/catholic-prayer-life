import '../models/section.dart';
import '../novenas/novena_catalogue.dart';
import 'candle_links.dart';
import 'prayer_repository.dart';

enum LinkKind {
  advent,
  lent,
  need,
  intentions,
  candles,
  saved,
  today,
  page,
  novena,
  prayerJourney,
  prayer,
  programme,
  intention,
  find,
  journal,
  rosary,
  prayWithMe,
  paywall,
  novenaCircle,
  saint,
  receivedCandle,
}

/// A parsed app link, e.g. catholicprayerlife://need/healing.
class DeepLink {
  const DeepLink(this.kind, [this.slug]);

  final LinkKind kind;

  /// For [LinkKind.need]: one of [DeepLinks.needSlugs]. For
  /// [LinkKind.novena]: the devotion id. For [LinkKind.page]: the page.
  /// For [LinkKind.prayer]: the book prayer id (e.g. cpl-0077).
  final String? slug;

  @override
  bool operator ==(Object other) =>
      other is DeepLink && other.kind == kind && other.slug == slug;

  @override
  int get hashCode => Object.hash(kind, slug);

  @override
  String toString() => 'DeepLink($kind${slug == null ? '' : ', $slug'})';
}

/// Routes for App Store links (custom product pages, in-app events):
/// `catholicprayerlife://advent`, `/lent`, `/need/{slug}`, `/intentions`, `/saved`,
/// /today. Anything else returns null, and the app simply opens home.
class DeepLinks {
  const DeepLinks._();

  static const String scheme = 'catholicprayerlife';

  /// Slug -> words that identify the book chapter (lower case).
  static const Map<String, String> needSlugs = <String, String>{
    'healing': 'healing',
    'sick': 'healing',
    'grief': 'loss',
    'loss': 'loss',
    'anxiety': 'mental',
    'strength': 'strength',
    'protection': 'protection',
    'family': 'family',
    'work': 'work',
    'mary': 'essential',
    'hope': 'hope',
    'forgiveness': 'forgiveness',
    'gratitude': 'gratitude',
    'guidance': 'guidance',
    'faith': 'faith',
  };

  /// Pages for [LinkKind.page].
  static const Set<String> pageSlugs = <String>{
    'pray', 'prepare', 'family', 'remember', 'church', 'moment',
    // 1.2.3, for reminders: the daily routine and the Church calendar.
    'routine', 'calendar',
    // Daily-use companion screens.
    'daily', 'morning', 'midday', 'evening', 'scripture', 'saint',
    'programmes', 'journey',
  };

  /// Book prayer ids as used in reminders and the widget.
  static final RegExp prayerId = RegExp(r'^cpl-\d{4}$');

  /// The reminder-style payload for a prayer link (`cpl:book:<id>`).
  static String prayerPayload(String id) =>
      '${PrayerRepository.bookPayloadPrefix}$id';

  /// Novena Circles invite: `circle/join?code=XXXXXXXXXX`, or `circle` for
  /// the circles list. The code is kept as given (upper case).
  static DeepLink? _circle(Uri uri, List<String> segments) {
    final List<String> seg = <String>[
      for (final String p in segments)
        if (p.trim().isNotEmpty) p.trim().toLowerCase(),
    ];
    if (seg.isNotEmpty && seg.first == 'open') seg.removeAt(0);
    if (seg.isEmpty || seg.first != 'circle') return null;
    if (seg.length == 1) return const DeepLink(LinkKind.novenaCircle);
    if (seg.length == 2 && seg[1] == 'join') {
      final String code = (uri.queryParameters['code'] ?? '')
          .toUpperCase()
          .replaceAll(RegExp(r'[^A-Z0-9]'), '');
      return DeepLink(LinkKind.novenaCircle, code.isEmpty ? null : code);
    }
    return null;
  }

  static List<String> _segments(Uri uri) {
    final String s = uri.scheme.toLowerCase();
    if (s == scheme) {
      return <String>[if (uri.host.isNotEmpty) uri.host, ...uri.pathSegments];
    } else if (s == 'https' || s == 'http') {
      if (uri.host.toLowerCase() != 'modernlife.studio' &&
          uri.host.toLowerCase() != 'www.modernlife.studio') {
        return const <String>[];
      }
      return uri.pathSegments;
    } else if (s.isEmpty) {
      return uri.pathSegments;
    }
    return const <String>[];
  }

  static DeepLink? parseUri(Uri uri) {
    final DeepLink? circle = _circle(uri, _segments(uri));
    if (circle != null) return circle;
    if (CandleLinks.isCandlePath(uri)) {
      if (CandleLinks.decode(uri) == null) {
        return const DeepLink(LinkKind.receivedCandle);
      }
      final String query = uri.query;
      return DeepLink(
        LinkKind.receivedCandle,
        query.isEmpty ? '4' : query.substring(2),
      );
    }
    final String s = uri.scheme.toLowerCase();
    List<String> segments;
    if (s == scheme) {
      segments = <String>[
        if (uri.host.isNotEmpty) uri.host,
        ...uri.pathSegments,
      ];
    } else if (s == 'https' || s == 'http') {
      const Set<String> sites = <String>{
        'modernlife.studio',
        'www.modernlife.studio',
      };
      if (!sites.contains(uri.host.toLowerCase())) return null;
      segments = uri.pathSegments;
    } else if (s.isEmpty) {
      segments = uri.pathSegments;
    } else {
      return null;
    }
    return _match(segments);
  }

  /// A link in the app's own URL scheme (handled even if the path is unknown).
  static bool isOwnLink(Uri? uri) =>
      uri != null && uri.scheme.toLowerCase() == scheme;

  static DeepLink? parseRoute(String? route) {
    if (route == null) return null;
    final String trimmed = route.trim();
    if (trimmed.isEmpty || trimmed == '/') return null;
    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    return parseUri(uri);
  }

  static DeepLink? _match(List<String> raw) {
    final List<String> seg = <String>[
      for (final String p in raw)
        if (p.trim().isNotEmpty) p.trim().toLowerCase(),
    ];
    if (seg.isNotEmpty && seg.first == 'open') seg.removeAt(0);
    if (seg.isEmpty) return null;
    final String head = seg.first;
    switch (head) {
      // 1.3.0: guided journeys. The single-segment 'journey' route is the
      // earlier prayer journey and stays as it was.
      case 'journeys':
        if (seg.length == 2 &&
            (seg[1] == 'novena' ||
                seg[1] == 'lent' ||
                seg[1] == NovenaCatalogue.routeId ||
                NovenaCatalogue.forJourney(seg[1]) != null)) {
          return DeepLink(LinkKind.prayerJourney, seg[1]);
        }
        return null;
      case 'advent':
      case 'christmas':
        return const DeepLink(LinkKind.advent);
      case 'lent':
      case 'easter':
        return const DeepLink(LinkKind.lent);
      case 'intentions':
        return const DeepLink(LinkKind.intentions);
      case 'candles':
        return const DeepLink(LinkKind.candles);
      case 'saved':
      case 'favourites':
      case 'favorites':
        return const DeepLink(LinkKind.saved);
      case 'today':
        return const DeepLink(LinkKind.today);
      // 1.2.0 pages, for product pages and events: hub/pray, hub/prepare,
      // hub/family, hub/remember, church, moment.
      case 'hub':
        if (seg.length >= 2 && pageSlugs.contains(seg[1])) {
          return DeepLink(LinkKind.page, seg[1]);
        }
        return null;
      case 'my-routines':
        if (seg.length >= 2) return DeepLink(LinkKind.page, 'my-routines/${seg[1]}');
        return const DeepLink(LinkKind.page, 'my-routines');
      // Guided audio (Complete): audio, audio/rosary, audio/night-prayer,
      // audio/sleep.
      case 'audio':
        if (seg.length == 1) return const DeepLink(LinkKind.page, 'audio');
        if (seg.length == 2 &&
            (seg[1] == 'rosary' ||
                seg[1] == 'night-prayer' ||
                seg[1] == 'sleep')) {
          return DeepLink(LinkKind.page, 'audio/${seg[1]}');
        }
        return null;
      case 'church':
      case 'moment':
      case 'routine':
      case 'calendar':
      case 'daily':
      case 'morning':
      case 'midday':
      case 'evening':
      case 'saintle':
      case 'scripture':
      case 'programmes':
      case 'examen':
      case 'learn-by-heart':
      case 'prayer-year':
      case 'holy-hour':
      case 'divine-mercy':
      case 'collections':
      case 'journey':
        return DeepLink(LinkKind.page, head);
      // Growth standard: planned Custom Product Page routes.
      case 'saint':
        if (seg.length >= 2) return DeepLink(LinkKind.saint, seg[1]);
        return const DeepLink(LinkKind.page, 'saint');
      case 'find':
        return const DeepLink(LinkKind.find);
      case 'journal':
        return const DeepLink(LinkKind.journal);
      case 'rosary':
        return const DeepLink(LinkKind.rosary);
      case 'pray-with-me':
      case 'praywithme':
        return const DeepLink(LinkKind.prayWithMe);
      case 'paywall':
        return const DeepLink(LinkKind.paywall);
      case 'programme':
        if (seg.length >= 2) return DeepLink(LinkKind.programme, seg[1]);
        return const DeepLink(LinkKind.page, 'programmes');
      case 'intention':
        if (seg.length >= 2) {
          return DeepLink(
            LinkKind.intention,
            Uri.decodeComponent(seg.sublist(1).join('/')),
          );
        }
        return const DeepLink(LinkKind.intentions);
      // 1.2.3: a novena reminder opens that novena (devotion id).
      case 'novena':
        if (seg.length >= 2) return DeepLink(LinkKind.novena, seg[1]);
        return null;
      // 1.2.4: a widget tap opens the exact prayer it shows,
      // catholicprayerlife://prayer/cpl-0077.
      case 'prayer':
        if (seg.length >= 2 && prayerId.hasMatch(seg[1])) {
          return DeepLink(LinkKind.prayer, seg[1]);
        }
        return null;
      case 'need':
        if (seg.length >= 2 && needSlugs.containsKey(seg[1])) {
          return DeepLink(LinkKind.need, seg[1]);
        }
        return null;
    }
    if (seg.length == 1 && needSlugs.containsKey(head)) {
      return DeepLink(LinkKind.need, head);
    }
    return null;
  }

  /// The book chapter for a need slug, or null.
  static Section? sectionFor(String slug, [List<Section>? library]) {
    final String? key = needSlugs[slug];
    if (key == null) return null;
    for (final Section s in library ?? PrayerRepository.activeSections) {
      if (s.name.toLowerCase().contains(key)) return s;
    }
    return null;
  }
}
