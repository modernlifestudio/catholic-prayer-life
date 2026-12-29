import 'ui_copy.dart';

/// Strings added for 1.2.4: the welcome language picker, the quiet "More"
/// link and tappable date on Today, saints, and the iCloud backup note.
/// Every key ships in all five app languages.
class S124 {
  const S124._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    String s = strings124[UiCopy.code]?[key] ?? strings124['en']![key] ?? key;
    for (int i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }

  /// The app languages by their own names, so anyone recognises theirs.
  static const Map<String, String> languageNames = <String, String>{
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
    'pt': 'Português',
    'it': 'Italiano',
  };
}

const Map<String, Map<String, String>>
strings124 = <String, Map<String, String>>{
  'en': <String, String>{
    'obLanguage': 'Language',
    'obLanguageHint': 'Choose the language for the app',
    'todayMore': 'More',
    'todayMoreHint': 'Find more prayers by topic or in your own words',
    'todayDateHint': 'Open the Catholic calendar',
    'devotionsSaints': 'Saints',
    'saintSource': 'Not from the book · {0}',
    'icloudBackupTitle': 'If you delete the app or change iPhone',
    'icloudBackupNote':
        'With Sync with iCloud on, your saved prayers, intentions, days prayed, prayer practice, your own prayer routines, reminders, settings, candles, notes and journal are kept in your own iCloud. Reinstall the app, or sign in to a new iPhone with the same Apple Account, and they come back. With iCloud off, or on a different Apple Account, they stay on this iPhone only and are lost if the app is deleted. Prayer Life Complete comes back with Restore Purchases.',
  },
  'es': <String, String>{
    'obLanguage': 'Idioma',
    'obLanguageHint': 'Elige el idioma de la app',
    'todayMore': 'Más',
    'todayMoreHint': 'Busca más oraciones por tema o con tus propias palabras',
    'todayDateHint': 'Abrir el calendario católico',
    'devotionsSaints': 'Santos',
    'saintSource': 'No procede del libro · {0}',
    'icloudBackupTitle': 'Si borras la app o cambias de iPhone',
    'icloudBackupNote':
        'Con Sincronizar con iCloud activado, tus oraciones favoritas, intenciones, días de oración, práctica de oraciones, tus propias rutinas de oración, recordatorios, ajustes, velas, notas y diario se guardan en tu propio iCloud. Si reinstalas la app o inicias sesión en un iPhone nuevo con la misma cuenta de Apple, vuelven a aparecer. Con iCloud desactivado, o con otra cuenta de Apple, se quedan solo en este iPhone y se pierden si borras la app. Prayer Life Complete se recupera con Restaurar compras.',
  },
  'fr': <String, String>{
    'obLanguage': 'Langue',
    'obLanguageHint': 'Choisissez la langue de l’app',
    'todayMore': 'Plus',
    'todayMoreHint':
        'Trouvez d’autres prières par thème ou avec vos propres mots',
    'todayDateHint': 'Ouvrir le calendrier catholique',
    'devotionsSaints': 'Saints',
    'saintSource': 'Ne vient pas du livre · {0}',
    'icloudBackupTitle': 'Si vous supprimez l’app ou changez d’iPhone',
    'icloudBackupNote':
        'Avec Synchroniser avec iCloud activé, vos prières favorites, intentions, jours de prière, prières apprises, vos propres moments de prière, rappels, réglages, bougies, notes et journal sont conservés dans votre propre iCloud. Réinstallez l’app, ou connectez un nouvel iPhone avec le même compte Apple, et ils reviennent. Avec iCloud désactivé, ou avec un autre compte Apple, ils restent uniquement sur cet iPhone et sont perdus si l’app est supprimée. Prayer Life Complete se récupère avec Restaurer les achats.',
  },
  'pt': <String, String>{
    'obLanguage': 'Idioma',
    'obLanguageHint': 'Escolha o idioma do app',
    'todayMore': 'Mais',
    'todayMoreHint':
        'Encontre mais orações por tema ou com suas próprias palavras',
    'todayDateHint': 'Abrir o calendário católico',
    'devotionsSaints': 'Santos',
    'saintSource': 'Não vem do livro · {0}',
    'icloudBackupTitle': 'Se você apagar o app ou trocar de iPhone',
    'icloudBackupNote':
        'Com Sincronizar com o iCloud ativado, as suas orações favoritas, intenções, dias de oração, prática de orações, as suas próprias rotinas de oração, lembretes, definições, velas, notas e diário ficam guardados no seu próprio iCloud. Reinstale o app, ou entre num novo iPhone com a mesma conta Apple, e eles voltam. Com o iCloud desativado, ou com outra conta Apple, ficam só neste iPhone e se perdem se o app for apagado. O Prayer Life Complete volta com Restaurar compras.',
  },
  'it': <String, String>{
    'obLanguage': 'Lingua',
    'obLanguageHint': 'Scegli la lingua dell’app',
    'todayMore': 'Altro',
    'todayMoreHint': 'Trova altre preghiere per tema o con parole tue',
    'todayDateHint': 'Apri il calendario cattolico',
    'devotionsSaints': 'Santi',
    'saintSource': 'Non è del libro · {0}',
    'icloudBackupTitle': 'Se elimini l’app o cambi iPhone',
    'icloudBackupNote':
        'Con Sincronizza con iCloud attivo, le tue preghiere preferite, intenzioni, giorni di preghiera, pratica delle preghiere, tue routine di preghiera, promemoria, impostazioni, candele, note e diario restano nel tuo iCloud. Reinstalla l’app, o accedi a un nuovo iPhone con lo stesso account Apple, e tornano. Con iCloud disattivato, o con un altro account Apple, restano solo su questo iPhone e si perdono se elimini l’app. Prayer Life Complete si recupera con Ripristina acquisti.',
  },
};
