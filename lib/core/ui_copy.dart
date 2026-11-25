
import 'package:flutter/foundation.dart';

import '../data/app_storage.dart';
import 'app_strings_l10n.dart';

/// Labels added for this update. Prayer wording is never taken from here.
class UiCopy {
  const UiCopy._();

  static const List<String> supported = <String>['en', 'es', 'fr', 'pt', 'it'];

  /// Test hook: the device language used when no language is chosen.
  @visibleForTesting
  static String? debugSystemCode;

  /// The chosen language, or the device language when "System language" is
  /// chosen and the app supports it, otherwise English.
  static String get code {
    final String? chosen = AppStorage.uiLanguage;
    if (chosen != null && supported.contains(chosen)) return chosen;
    final String system = debugSystemCode ??
        PlatformDispatcher.instance.locale.languageCode.toLowerCase();
    return supported.contains(system) ? system : 'en';
  }

  static String t(String key) =>
      _text[code]?[key] ?? appStringsL10n[code]?[key] ?? _text['en']![key] ?? key;

  /// App-wide strings: [english] is the source text, shown when there is
  /// no translation for the current language.
  static String tr(String key, String english) {
    final String c = code;
    if (c == 'en') return english;
    return appStringsL10n[c]?[key] ?? _text[c]?[key] ?? english;
  }

  static List<String> trList(String key, List<String> english) {
    final String c = code;
    if (c == 'en') return english;
    final String? joined = appStringsL10n[c]?[key];
    if (joined == null) return english;
    return joined.split('\n\n');
  }

  static String weekday(int weekday, String english) {
    final String? names = appStringsL10n[code]?['weekdays'];
    if (code == 'en' || names == null) return english;
    return names.split(',')[weekday - 1];
  }

  static String month(int month, String english) {
    final String? names = appStringsL10n[code]?['months'];
    if (code == 'en' || names == null) return english;
    return names.split(',')[month - 1];
  }

  /// Name of the prayer's own language. This is a label, not a translation.
  static String languageName(String contentLanguage) {
    switch (contentLanguage) {
      case 'la':
        return t('langLa');
      case 'la+en':
        return t('langMixed');
      default:
        return t('langEn');
    }
  }

  static String originalLanguageLine(String contentLanguage) =>
      '${t('originalLanguage')}: ${languageName(contentLanguage)}';

  static List<String> get languages => _text.keys.toList();

  static Iterable<String> get keys => _text['en']!.keys;

  static const Map<String, Map<String, String>> _text = <String, Map<String, String>>{
    'en': <String, String>{
      'lightCandle': 'Light a candle',
      'close': 'Close',
      'candleLabel': 'A candle is lit. Close returns to the app.',
      'news': 'News',
      'newsIntro': 'These are plans for later. None of them is in this version.',
      'newsMore': 'More prayers and categories coming soon',
      'newsGroups': 'Pray in groups with friends and family',
      'newsChapel': 'Find my local chapel',
      'newsMission': 'Donate to a mission',
      'newsLocal': 'Donate to a local cause',
      'notYet': 'Not in this version',
      'review': 'Review on the App Store',
      'share': 'Share this app',
      'shareBody': 'Catholic Prayer Life\nhttps://apps.apple.com/app/id6820480958',
      'suggest': 'Suggest a feature',
      'suggestHint': 'What would help your prayer?',
      'suggestOpen': 'Open a draft in Mail',
      'suggestNote': 'This opens a draft to hello@modernlife.studio. Nothing is sent until you send it.',
      'suggestEmpty': 'Write a few words first.',
      'suggestNoMail': 'No mail app opened. Copy the note and send it to hello@modernlife.studio yourself.',
      'suggestCopied': 'Copied',
      'copy': 'Copy',
      'community': 'Community prayers',
      'communityOff': 'Community prayers are not available.',
      'communityWhy': 'This version has no moderated server. Nothing you write is uploaded. Private intentions stay on this device.',
      'appearance': 'Appearance',
      'appearanceSystem': 'System',
      'appearanceLight': 'Light',
      'appearanceDark': 'Dark',
      'language': 'Language',
      'languageSystem': 'System language',
      'voice': 'Speaking pace',
      'slower': 'Slower',
      'natural': 'Natural',
      'faster': 'A little faster',
      'banner': 'This prayer is shown in its original language. The app controls are translated. The prayer is not.',
      'excerpt': 'The book prints this as an excerpt. Missing words were not filled in.',
      'groupPlans': 'Plans',
      'originalLanguage': 'Original language',
      'langEn': 'English',
      'langLa': 'Latin',
      'langMixed': 'Latin and English',
    },
    'es': <String, String>{
      'lightCandle': 'Encender una vela',
      'close': 'Cerrar',
      'candleLabel': 'Hay una vela encendida. Cerrar vuelve a la app.',
      'news': 'Novedades',
      'newsIntro': 'Son planes para más adelante. Ninguno está en esta versión.',
      'newsMore': 'Pronto habrá más oraciones y categorías',
      'newsGroups': 'Rezar en grupo con amigos y familiares',
      'newsChapel': 'Encontrar mi capilla cercana',
      'newsMission': 'Donar a una misión',
      'newsLocal': 'Donar a una causa local',
      'notYet': 'No está en esta versión',
      'review': 'Valorar en el App Store',
      'share': 'Compartir esta app',
      'shareBody': 'Catholic Prayer Life\nhttps://apps.apple.com/app/id6820480958',
      'suggest': 'Sugerir una función',
      'suggestHint': '¿Qué ayudaría a tu oración?',
      'suggestOpen': 'Abrir un borrador en Mail',
      'suggestNote': 'Esto abre un borrador para hello@modernlife.studio. No se envía nada hasta que tú lo envíes.',
      'suggestEmpty': 'Escribe unas palabras primero.',
      'suggestNoMail': 'No se abrió ninguna app de correo. Copia la nota y envíala tú a hello@modernlife.studio.',
      'suggestCopied': 'Copiado',
      'copy': 'Copiar',
      'community': 'Oraciones de la comunidad',
      'communityOff': 'Las oraciones de la comunidad no están disponibles.',
      'communityWhy': 'Esta versión no tiene un servidor moderado. Nada de lo que escribas se envía. Las intenciones privadas se quedan en este dispositivo.',
      'appearance': 'Apariencia',
      'appearanceSystem': 'Sistema',
      'appearanceLight': 'Claro',
      'appearanceDark': 'Oscuro',
      'language': 'Idioma',
      'languageSystem': 'Idioma del sistema',
      'voice': 'Ritmo de la lectura',
      'slower': 'Más lento',
      'natural': 'Natural',
      'faster': 'Un poco más rápido',
      'banner': 'Esta oración se muestra en su idioma original. Los controles de la app están traducidos. La oración no.',
      'excerpt': 'El libro la imprime como extracto. No se han completado las palabras que faltan.',
      'groupPlans': 'Planes',
      'originalLanguage': 'Idioma original',
      'langEn': 'inglés',
      'langLa': 'latín',
      'langMixed': 'latín e inglés',
    },
    'fr': <String, String>{
      'lightCandle': 'Allumer un cierge',
      'close': 'Fermer',
      'candleLabel': 'Un cierge est allumé. Fermer revient à l’app.',
      'news': 'Nouvelles',
      'newsIntro': 'Ce sont des projets pour plus tard. Aucun ne fait partie de cette version.',
      'newsMore': 'D’autres prières et catégories arrivent bientôt',
      'newsGroups': 'Prier en groupe avec ses proches',
      'newsChapel': 'Trouver ma chapelle',
      'newsMission': 'Donner à une mission',
      'newsLocal': 'Donner à une cause locale',
      'notYet': 'Pas dans cette version',
      'review': 'Noter sur l’App Store',
      'share': 'Partager cette app',
      'shareBody': 'Catholic Prayer Life\nhttps://apps.apple.com/app/id6820480958',
      'suggest': 'Proposer une idée',
      'suggestHint': 'Qu’est-ce qui aiderait votre prière ?',
      'suggestOpen': 'Ouvrir un brouillon dans Mail',
      'suggestNote': 'Ceci ouvre un brouillon pour hello@modernlife.studio. Rien n’est envoyé tant que vous ne l’envoyez pas.',
      'suggestEmpty': 'Écrivez d’abord quelques mots.',
      'suggestNoMail': 'Aucune messagerie ne s’est ouverte. Copiez la note et envoyez-la vous-même à hello@modernlife.studio.',
      'suggestCopied': 'Copié',
      'copy': 'Copier',
      'community': 'Prières de la communauté',
      'communityOff': 'Les prières de la communauté ne sont pas disponibles.',
      'communityWhy': 'Cette version n’a pas de serveur modéré. Rien de ce que vous écrivez n’est envoyé. Les intentions privées restent sur cet appareil.',
      'appearance': 'Apparence',
      'appearanceSystem': 'Système',
      'appearanceLight': 'Clair',
      'appearanceDark': 'Sombre',
      'language': 'Langue',
      'languageSystem': 'Langue du système',
      'voice': 'Débit de la lecture',
      'slower': 'Plus lent',
      'natural': 'Naturel',
      'faster': 'Un peu plus vite',
      'banner': 'Cette prière est affichée dans sa langue d’origine. Les commandes de l’app sont traduites. La prière ne l’est pas.',
      'excerpt': 'Le livre l’imprime comme un extrait. Les mots manquants n’ont pas été complétés.',
      'groupPlans': 'Projets',
      'originalLanguage': 'Langue d’origine',
      'langEn': 'anglais',
      'langLa': 'latin',
      'langMixed': 'latin et anglais',
    },
    'pt': <String, String>{
      'lightCandle': 'Acender uma vela',
      'close': 'Fechar',
      'candleLabel': 'Uma vela está acesa. Fechar volta ao app.',
      'news': 'Novidades',
      'newsIntro': 'Estes são planos para depois. Nenhum faz parte desta versão.',
      'newsMore': 'Mais orações e categorias em breve',
      'newsGroups': 'Rezar em grupo com amigos e familiares',
      'newsChapel': 'Encontrar a capela perto de mim',
      'newsMission': 'Doar a uma missão',
      'newsLocal': 'Doar a uma causa local',
      'notYet': 'Não está nesta versão',
      'review': 'Avaliar na App Store',
      'share': 'Compartilhar este app',
      'shareBody': 'Catholic Prayer Life\nhttps://apps.apple.com/app/id6820480958',
      'suggest': 'Sugerir um recurso',
      'suggestHint': 'O que ajudaria a sua oração?',
      'suggestOpen': 'Abrir um rascunho no Mail',
      'suggestNote': 'Isto abre um rascunho para hello@modernlife.studio. Nada é enviado até você enviar.',
      'suggestEmpty': 'Escreva algumas palavras primeiro.',
      'suggestNoMail': 'Nenhum app de e-mail abriu. Copie a nota e envie a hello@modernlife.studio.',
      'suggestCopied': 'Copiado',
      'copy': 'Copiar',
      'community': 'Orações da comunidade',
      'communityOff': 'As orações da comunidade não estão disponíveis.',
      'communityWhy': 'Esta versão não tem um servidor moderado. Nada do que você escrever é enviado. As intenções particulares ficam neste aparelho.',
      'appearance': 'Aparência',
      'appearanceSystem': 'Sistema',
      'appearanceLight': 'Claro',
      'appearanceDark': 'Escuro',
      'language': 'Idioma',
      'languageSystem': 'Idioma do sistema',
      'voice': 'Ritmo da leitura',
      'slower': 'Mais devagar',
      'natural': 'Natural',
      'faster': 'Um pouco mais rápido',
      'banner': 'Esta oração aparece no idioma original. Os controles do app estão traduzidos. A oração não.',
      'excerpt': 'O livro imprime este texto como um trecho. As palavras que faltam não foram completadas.',
      'groupPlans': 'Planos',
      'originalLanguage': 'Idioma original',
      'langEn': 'inglês',
      'langLa': 'latim',
      'langMixed': 'latim e inglês',
    },
    'it': <String, String>{
      'lightCandle': 'Accendere una candela',
      'close': 'Chiudi',
      'candleLabel': 'Una candela è accesa. Chiudi torna all’app.',
      'news': 'Novità',
      'newsIntro': 'Sono progetti per dopo. Nessuno fa parte di questa versione.',
      'newsMore': 'Altre preghiere e categorie in arrivo',
      'newsGroups': 'Pregare in gruppo con amici e familiari',
      'newsChapel': 'Trovare la cappella vicina',
      'newsMission': 'Donare a una missione',
      'newsLocal': 'Donare a una causa locale',
      'notYet': 'Non è in questa versione',
      'review': 'Valuta sull’App Store',
      'share': 'Condividi questa app',
      'shareBody': 'Catholic Prayer Life\nhttps://apps.apple.com/app/id6820480958',
      'suggest': 'Suggerisci una funzione',
      'suggestHint': 'Che cosa aiuterebbe la tua preghiera?',
      'suggestOpen': 'Apri una bozza in Mail',
      'suggestNote': 'Questo apre una bozza per hello@modernlife.studio. Non viene inviato nulla finché non lo invii tu.',
      'suggestEmpty': 'Scrivi prima qualche parola.',
      'suggestNoMail': 'Nessuna app di posta si è aperta. Copia la nota e inviala a hello@modernlife.studio.',
      'suggestCopied': 'Copiato',
      'copy': 'Copia',
      'community': 'Preghiere della comunità',
      'communityOff': 'Le preghiere della comunità non sono disponibili.',
      'communityWhy': 'Questa versione non ha un server moderato. Nulla di ciò che scrivi viene inviato. Le intenzioni private restano su questo dispositivo.',
      'appearance': 'Aspetto',
      'appearanceSystem': 'Sistema',
      'appearanceLight': 'Chiaro',
      'appearanceDark': 'Scuro',
      'language': 'Lingua',
      'languageSystem': 'Lingua di sistema',
      'voice': 'Ritmo della lettura',
      'slower': 'Più lento',
      'natural': 'Naturale',
      'faster': 'Un poco più veloce',
      'banner': 'Questa preghiera è mostrata nella lingua originale. I comandi dell’app sono tradotti. La preghiera no.',
      'excerpt': 'Il libro la stampa come un brano. Le parole mancanti non sono state completate.',
      'groupPlans': 'Progetti',
      'originalLanguage': 'Lingua originale',
      'langEn': 'inglese',
      'langLa': 'latino',
      'langMixed': 'latino e inglese',
    },
  };
}
