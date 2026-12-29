import 'dart:convert';

class CandlePrayer {
  const CandlePrayer(this.id, this.label, this.text);

  final String id;
  final String label;
  final String text;
}

class CandleGift {
  const CandleGift(this.prayer, [this.name = '']);

  final CandlePrayer prayer;
  final String name;

  String get heading =>
      name.isEmpty ? 'Someone sent you a candle' : '$name sent you a candle';
}

class CandleLinks {
  const CandleLinks._();

  static const int maxNameLength = 20;
  static const int maxQueryLength = 256;
  static const String baseUrl = 'https://modernlife.studio/candle/';

  static const List<CandlePrayer> prayers = <CandlePrayer>[
    CandlePrayer(
      "1",
      "For the sick",
      "Lord Jesus, be close to those who are unwell. Give them comfort, strength and healing, and surround those caring for them with your love. Amen.",
    ),
    CandlePrayer(
      "2",
      "For the departed",
      "Merciful Father, welcome those who have died into your loving presence. Grant them eternal rest, and comfort all who mourn with the hope of the resurrection. Amen.",
    ),
    CandlePrayer(
      "3",
      "Thanksgiving",
      "Loving God, thank you for the blessings of this day and for every kindness I have received. Keep my heart grateful and help me to share your goodness with others. Amen.",
    ),
    CandlePrayer(
      "4",
      "For an intention",
      "Heavenly Father, I place this intention in your hands. Guide me by your Holy Spirit, and give me the grace to trust in your loving will. Amen.",
    ),
    CandlePrayer(
      "5",
      "For peace",
      "Prince of peace, calm every troubled heart. Quiet our worries, heal our divisions and fill our homes with your peace. Amen.",
    ),
    CandlePrayer(
      "6",
      "For family",
      "Holy Family of Nazareth, watch over our families. Teach us to be patient with one another, and help us to grow in love each day. Amen.",
    ),
    CandlePrayer(
      "7",
      "For strength",
      "Lord, when I am weary, renew my strength. Walk beside me through every difficulty and remind me that you are always near. Amen.",
    ),
    CandlePrayer(
      "8",
      "For forgiveness",
      "God of mercy, forgive my sins and help me to forgive others. Heal what has been broken, and lead us into a new beginning through your grace. Amen.",
    ),
  ];

  static const Set<String> _blocked = <String>{
    "fuck",
    "fucking",
    "shit",
    "bitch",
    "cunt",
    "nigger",
    "nigga",
    "faggot",
    "whore",
    "porn",
    "pornography",
    "hitler",
    "cock",
    "dickhead",
    "asshole",
    "bastard",
    "retard",
    "suicide",
    "rape",
    "www",
    "http",
    "https",
    "admin",
    "administrator",
  };

  static final RegExp _name = RegExp(
    r"^\p{L}\p{M}{0,2}(?:\p{L}\p{M}{0,2}|['’-]\p{L}\p{M}{0,2})*$",
    unicode: true,
  );
  static final RegExp _marks = RegExp(r'\p{M}', unicode: true);
  static final RegExp _query = RegExp(
    r'^c=([1-8])(?:\.((?:[A-Za-z0-9_.~-]|%[0-9A-Fa-f]{2})+))?$',
  );

  static CandlePrayer? prayer(String id) {
    for (final CandlePrayer p in prayers) {
      if (p.id == id) return p;
    }
    return null;
  }

  static String? normaliseName(String input) {
    final String name = input.trim();
    if (name.isEmpty) return '';
    if (name.runes.length > maxNameLength || !_name.hasMatch(name)) {
      return null;
    }
    final String simple = name
        .toLowerCase()
        .replaceAll(_marks, '')
        .replaceAll(RegExp(r"['’-]"), '');
    if (_blocked.contains(simple)) return null;
    return name;
  }

  static String build(CandlePrayer prayer, [String name = '']) {
    final String? clean = normaliseName(name);
    if (clean == null) {
      throw ArgumentError('Invalid first name');
    }
    final String value = clean.isEmpty
        ? prayer.id
        : '${prayer.id}.${Uri.encodeComponent(clean).replaceAll("'", '%27').replaceAll('(', '%28').replaceAll(')', '%29').replaceAll('!', '%21').replaceAll('*', '%2A')}';
    return '$baseUrl?c=$value';
  }

  static CandleGift? decode(Uri uri) {
    try {
      final String query = uri.query;
      if (query.length > maxQueryLength) return null;
      if (query.isEmpty && uri.fragment.isEmpty) {
        return CandleGift(prayers[3]);
      }
      if (uri.fragment.isNotEmpty) return null;
      final RegExpMatch? match = _query.firstMatch(query);
      if (match == null) return null;
      final CandlePrayer? p = prayer(match.group(1)!);
      if (p == null) return null;
      final String? encoded = match.group(2);
      if (encoded == null) return CandleGift(p);
      final List<int> bytes = <int>[];
      for (int i = 0; i < encoded.length; i++) {
        if (encoded[i] == '%') {
          bytes.add(int.parse(encoded.substring(i + 1, i + 3), radix: 16));
          i += 2;
        } else {
          bytes.add(encoded.codeUnitAt(i));
        }
      }
      final String decoded = utf8.decode(bytes);
      final String? name = normaliseName(decoded);
      if (name == null || name.isEmpty || name != decoded) return null;
      return CandleGift(p, name);
    } on FormatException {
      return null;
    }
  }

  static bool isCandlePath(Uri uri) {
    final String scheme = uri.scheme.toLowerCase();
    final String path = uri.path.toLowerCase();
    if (scheme == 'catholicprayerlife') {
      if (uri.userInfo.isNotEmpty || uri.hasPort) return false;
      final String host = uri.host.toLowerCase();
      if (host == 'candle') return path.isEmpty || path == '/';
      return host == 'open' && (path == '/candle' || path == '/candle/');
    }
    if (scheme == 'https' || scheme == 'http') {
      if (uri.host.toLowerCase() != 'modernlife.studio' &&
          uri.host.toLowerCase() != 'www.modernlife.studio') {
        return false;
      }
      if (uri.userInfo.isNotEmpty || uri.hasPort) return false;
    } else if (scheme.isNotEmpty || uri.hasAuthority) {
      return false;
    }
    return path == '/candle' ||
        path == '/candle/' ||
        path == '/open/candle' ||
        path == '/open/candle/';
  }

  static String appLink(CandleGift gift) => build(
    gift.prayer,
    gift.name,
  ).replaceFirst(baseUrl, 'catholicprayerlife://candle/');
}
