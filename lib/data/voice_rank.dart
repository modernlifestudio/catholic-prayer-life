class RankedVoice {
  const RankedVoice({
    required this.id,
    required this.name,
    required this.locale,
    required this.qualityRank,
    required this.network,
  });

  final String id;
  final String name;
  final String locale;
  final int qualityRank;
  final bool network;

  String get language =>
      locale.toLowerCase().replaceAll('_', '-').split('-').first;
}

int voiceQualityRank(String raw) {
  final String label = raw.toLowerCase();
  if (label.contains('premium')) return 3;
  if (label.contains('enhanced')) return 2;
  return 1;
}

RankedVoice rankedVoiceFromMap(Map<dynamic, dynamic> raw) {
  final String locale = '${raw['locale'] ?? raw['language'] ?? ''}'.trim();
  final String name = '${raw['name'] ?? locale}'.trim();
  final String id = '${raw['identifier'] ?? raw['name'] ?? locale}'.trim();
  final bool network = raw['network_required'] == '1' ||
      raw['network_required'] == true ||
      raw['notInstalled'] == true;
  return RankedVoice(
    id: id.isEmpty ? name : id,
    name: name.isEmpty ? id : name,
    locale: locale,
    qualityRank: voiceQualityRank('${raw['quality'] ?? raw['features'] ?? ''}'),
    network: network,
  );
}

/// Offline, higher-quality voices first. Latin falls back to English.
RankedVoice? chooseDeviceVoice({
  required List<RankedVoice> voices,
  required String contentLanguage,
  String? preferredId,
}) {
  final List<String> wanted = contentLanguage == 'la'
      ? const <String>['la']
      : contentLanguage == 'la+en'
          ? const <String>['la', 'en']
          : const <String>['es', 'fr', 'pt', 'it'].contains(contentLanguage)
              ? <String>[contentLanguage]
              : const <String>['en'];
  if (preferredId != null) {
    for (final RankedVoice voice in voices) {
      if (voice.id == preferredId &&
          !voice.network &&
          (wanted.contains('en') || wanted.any(voice.language.startsWith))) {
        return voice;
      }
    }
  }
  RankedVoice? best(bool Function(RankedVoice voice) match) {
    final List<RankedVoice> pool =
        voices.where((RankedVoice v) => !v.network && match(v)).toList();
    if (pool.isEmpty) return null;
    pool.sort((RankedVoice a, RankedVoice b) => b.qualityRank.compareTo(a.qualityRank));
    return pool.first;
  }

  return best((RankedVoice v) => wanted.any(v.language.startsWith)) ??
      best((RankedVoice v) => v.language == 'en');
}

/// iOS treats about 0.5 as ordinary speech. Android treats about 1.0 that way.
/// The original iOS rate of 0.45 is kept when [factor] is 1.
double narrationRate({required bool android, required double factor}) {
  final double base = android ? 0.92 : 0.45;
  return (base * factor).clamp(0.2, 1.3).toDouble();
}
