import 'ui_copy.dart';

/// 1.2.1: the "Sync with iCloud" setting, in every app language.
class ICloudCopy {
  const ICloudCopy._();

  static const Map<String, Map<String, String>>
  _copy = <String, Map<String, String>>{
    'en': <String, String>{
      'row': 'Sync with iCloud',
      'sub':
          'Keeps your saved prayers, intentions, days prayed, prayer practice, your own prayer routines, reminders, settings, candles, notes and journal in your own iCloud, for a new iPhone or a reinstall.',
      'tooLarge':
          'Some of what you have written is too large for iCloud and is kept on this iPhone only.',
    },
    'es': <String, String>{
      'row': 'Sincronizar con iCloud',
      'sub':
          'Guarda tus oraciones favoritas, intenciones, días de oración, práctica de oraciones, tus propias rutinas de oración, recordatorios, ajustes, velas, notas y diario en tu propio iCloud, para un iPhone nuevo o si reinstalas la app.',
      'tooLarge':
          'Parte de lo que has escrito ocupa demasiado para iCloud y se guarda solo en este iPhone.',
    },
    'fr': <String, String>{
      'row': 'Synchroniser avec iCloud',
      'sub':
          'Conserve vos prières favorites, intentions, jours de prière, prières apprises, vos propres moments de prière, rappels, réglages, bougies, notes et journal dans votre propre iCloud, pour un nouvel iPhone ou une réinstallation.',
      'tooLarge':
          'Une partie de vos écrits est trop volumineuse pour iCloud et reste uniquement sur cet iPhone.',
    },
    'pt': <String, String>{
      'row': 'Sincronizar com o iCloud',
      'sub':
          'Guarda as suas orações favoritas, intenções, dias de oração, prática de orações, as suas próprias rotinas de oração, lembretes, definições, velas, notas e diário no seu próprio iCloud, para um novo iPhone ou uma reinstalação.',
      'tooLarge':
          'Parte do que você escreveu é grande demais para o iCloud e fica guardada só neste iPhone.',
    },
    'it': <String, String>{
      'row': 'Sincronizza con iCloud',
      'sub':
          'Conserva le tue preghiere preferite, intenzioni, giorni di preghiera, pratica delle preghiere, tue routine di preghiera, promemoria, impostazioni, candele, note e diario nel tuo iCloud, per un nuovo iPhone o una reinstallazione.',
      'tooLarge':
          'Una parte di ciò che hai scritto è troppo grande per iCloud e resta solo su questo iPhone.',
    },
  };

  static List<String> get languages => _copy.keys.toList();
  static Iterable<String> get keys => _copy['en']!.keys;

  static String raw(String key, [String? code]) =>
      _copy[code ?? UiCopy.code]?[key] ?? _copy['en']![key]!;

  static String get row => raw('row');
  static String get sub => raw('sub');
  static String get tooLarge => raw('tooLarge');
}
