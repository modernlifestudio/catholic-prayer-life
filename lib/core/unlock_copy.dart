import 'ui_copy.dart';

/// 1.2.1 unlock wording: the Prayer Life Complete sheet, the locked-prayer
/// page and the need/chapter sheet lead line, in every app language.
///
/// All of it lives here on purpose so the wording can be swapped in one
/// place. English is the approved text (5 Dec 2026). Placeholders:
///  * {0} a count worked out in the app (never typed in);
///  * {1} the App Store's local price, or a need's name.
class UnlockCopy {
  const UnlockCopy._();

  static const Map<String, Map<String, String>>
  _copy = <String, Map<String, String>>{
    'en': <String, String>{
      'headline':
          'Pray for every need: healing, grief, anxiety, family, Advent and more. Unlock all {0} prayers.',
      'bullets':
          'Every prayer in the book, not just the essentials\n\n'
          'Pray for everyone you love: unlimited intentions and candles\n\n'
          'Save favourites, keep a prayer journal\n\n'
          'Scripture by need, novenas, longer prayer times with music\n\n'
          'The lifetime purchase can be shared with your family.',
      'buttonOnce': 'Unlock all {0} prayers · {1} once',
      'button': 'Unlock all {0} prayers',
      'lockNeedMany':
          'The other {0} prayers in “{1}” are in Prayer Life Complete',
      'lockNeedOne': 'The other prayer in “{1}” is in Prayer Life Complete',
      'lockFallback': 'This prayer is part of Prayer Life Complete',
      'lockBody':
          'The first prayer in every chapter is free, along with today\'s prayer and the essential Catholic prayers. Unlock the rest with a lifetime purchase or a monthly subscription.',
      'needLeadMany':
          'The first prayer in every chapter is free. {0} prayers here, and the rest of the book, are in Prayer Life Complete.',
      'needLeadOne':
          'The first prayer in every chapter is free. The prayer here, and the rest of the book, are in Prayer Life Complete.',
    },
    'es': <String, String>{
      'headline':
          'Reza por cada necesidad: sanación, duelo, ansiedad, familia, Adviento y mucho más. Desbloquea las {0} oraciones.',
      'bullets':
          'Todas las oraciones del libro, no solo las esenciales\n\n'
          'Reza por todos los que quieres: intenciones y velas ilimitadas\n\n'
          'Guarda tus favoritas y lleva un diario de oración\n\n'
          'La Escritura para cada necesidad, novenas y ratos de oración más largos con música\n\n'
          'La compra de por vida se puede compartir con tu familia.',
      'buttonOnce': 'Desbloquear las {0} oraciones · {1}, una sola vez',
      'button': 'Desbloquear las {0} oraciones',
      'lockNeedMany':
          'Las otras {0} oraciones de «{1}» están en Prayer Life Complete',
      'lockNeedOne': 'La otra oración de «{1}» está en Prayer Life Complete',
      'lockFallback': 'Esta oración forma parte de Prayer Life Complete',
      'lockBody':
          'La primera oración de cada capítulo es gratuita, igual que la oración del día y las oraciones católicas esenciales. Desbloquea el resto con una compra de por vida o una suscripción mensual.',
      'needLeadMany':
          'La primera oración de cada capítulo es gratuita. {0} oraciones de aquí, y el resto del libro, están en Prayer Life Complete.',
      'needLeadOne':
          'La primera oración de cada capítulo es gratuita. La oración de aquí, y el resto del libro, están en Prayer Life Complete.',
    },
    'fr': <String, String>{
      'headline':
          'Priez pour chaque besoin : guérison, deuil, anxiété, famille, Avent et bien plus. Débloquez les {0} prières.',
      'bullets':
          'Toutes les prières du livre, pas seulement les essentielles\n\n'
          'Priez pour tous ceux que vous aimez : intentions et bougies illimitées\n\n'
          'Gardez vos favoris, tenez un journal de prière\n\n'
          'L’Écriture pour chaque besoin, des neuvaines, des temps de prière plus longs en musique\n\n'
          'L’achat à vie peut être partagé avec votre famille.',
      'buttonOnce': 'Débloquer les {0} prières · {1}, une seule fois',
      'button': 'Débloquer les {0} prières',
      'lockNeedMany':
          'Les {0} autres prières de « {1} » sont dans Prayer Life Complete',
      'lockNeedOne': 'L’autre prière de « {1} » est dans Prayer Life Complete',
      'lockFallback': 'Cette prière fait partie de Prayer Life Complete',
      'lockBody':
          'La première prière de chaque chapitre est gratuite, tout comme la prière du jour et les prières catholiques essentielles. Débloquez le reste avec un achat à vie ou un abonnement mensuel.',
      'needLeadMany':
          'La première prière de chaque chapitre est gratuite. {0} prières d’ici, et le reste du livre, sont dans Prayer Life Complete.',
      'needLeadOne':
          'La première prière de chaque chapitre est gratuite. La prière d’ici, et le reste du livre, sont dans Prayer Life Complete.',
    },
    'pt': <String, String>{
      'headline':
          'Reze por cada necessidade: cura, luto, ansiedade, família, Advento e muito mais. Desbloqueie todas as {0} orações.',
      'bullets':
          'Todas as orações do livro, não só as essenciais\n\n'
          'Reze por todos que você ama: intenções e velas ilimitadas\n\n'
          'Guarde suas favoritas e mantenha um diário de oração\n\n'
          'A Escritura para cada necessidade, novenas e momentos de oração mais longos com música\n\n'
          'A compra vitalícia pode ser partilhada com a sua família.',
      'buttonOnce': 'Desbloquear as {0} orações · {1}, uma única vez',
      'button': 'Desbloquear as {0} orações',
      'lockNeedMany':
          'As outras {0} orações de “{1}” estão no Prayer Life Complete',
      'lockNeedOne': 'A outra oração de “{1}” está no Prayer Life Complete',
      'lockFallback': 'Esta oração faz parte do Prayer Life Complete',
      'lockBody':
          'A primeira oração de cada capítulo é gratuita, assim como a oração do dia e as orações católicas essenciais. Desbloqueie o resto com uma compra vitalícia ou uma subscrição mensal.',
      'needLeadMany':
          'A primeira oração de cada capítulo é gratuita. {0} orações daqui, e o resto do livro, estão no Prayer Life Complete.',
      'needLeadOne':
          'A primeira oração de cada capítulo é gratuita. A oração daqui, e o resto do livro, estão no Prayer Life Complete.',
    },
    'it': <String, String>{
      'headline':
          'Prega per ogni bisogno: guarigione, lutto, ansia, famiglia, Avvento e molto altro. Sblocca tutte le {0} preghiere.',
      'bullets':
          'Tutte le preghiere del libro, non solo quelle essenziali\n\n'
          'Prega per tutti quelli che ami: intenzioni e candele illimitate\n\n'
          'Salva i preferiti, tieni un diario di preghiera\n\n'
          'La Scrittura per ogni bisogno, novene, momenti di preghiera più lunghi con musica\n\n'
          'L’acquisto a vita può essere condiviso con la tua famiglia.',
      'buttonOnce': 'Sblocca le {0} preghiere · {1}, una volta sola',
      'button': 'Sblocca le {0} preghiere',
      'lockNeedMany':
          'Le altre {0} preghiere di «{1}» sono in Prayer Life Complete',
      'lockNeedOne': 'L’altra preghiera di «{1}» è in Prayer Life Complete',
      'lockFallback': 'Questa preghiera fa parte di Prayer Life Complete',
      'lockBody':
          'La prima preghiera di ogni capitolo è gratuita, come la preghiera del giorno e le preghiere cattoliche essenziali. Sblocca il resto con un acquisto a vita o un abbonamento mensile.',
      'needLeadMany':
          'La prima preghiera di ogni capitolo è gratuita. {0} preghiere di qui, e il resto del libro, sono in Prayer Life Complete.',
      'needLeadOne':
          'La prima preghiera di ogni capitolo è gratuita. La preghiera di qui, e il resto del libro, sono in Prayer Life Complete.',
    },
  };

  static List<String> get languages => _copy.keys.toList();

  static Iterable<String> get keys => _copy['en']!.keys;

  /// Raw text for [key] in [code] (tests and the screenshot hook).
  static String raw(String key, [String? code]) =>
      _copy[code ?? UiCopy.code]?[key] ?? _copy['en']![key]!;

  static String _t(String key) => raw(key);

  static String headline(int count) =>
      _t('headline').replaceAll('{0}', '$count');

  static List<String> get bullets => _t('bullets').split('\n\n');

  static String buttonOnce(int count, String price) =>
      _t('buttonOnce').replaceAll('{0}', '$count').replaceAll('{1}', price);

  static String button(int count) => _t('button').replaceAll('{0}', '$count');

  /// The locked page title. [needName] is the need as shown (already in
  /// the app language); [locked] counts only the locked prayers in it.
  /// Null [needName] or no locked prayers gives the general line.
  static String lockTitle({String? needName, int locked = 0}) {
    if (needName == null || needName.isEmpty || locked <= 0) {
      return _t('lockFallback');
    }
    return _t(
      locked == 1 ? 'lockNeedOne' : 'lockNeedMany',
    ).replaceAll('{0}', '$locked').replaceAll('{1}', needName);
  }

  static String get lockFallback => _t('lockFallback');

  static String get lockBody => _t('lockBody');

  /// Lead line on the unlock sheet opened from a need or a chapter.
  static String needLead(int locked) => _t(
    locked == 1 ? 'needLeadOne' : 'needLeadMany',
  ).replaceAll('{0}', '$locked');
}
