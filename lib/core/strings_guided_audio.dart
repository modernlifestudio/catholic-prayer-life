import 'ui_copy.dart';

/// Strings for guided audio (Rosary, Night Prayer and prayers for sleep).
class SGA {
  const SGA._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    final String s = table[UiCopy.code]?[key] ?? table['en']![key]!;
    return s.replaceAllMapped(RegExp(r'\{(\d+)\}'), (Match m) {
      final int i = int.parse(m.group(1)!);
      return i < args.length ? args[i].toString() : m.group(0)!;
    });
  }

  static const Map<String, Map<String, String>>
  table = <String, Map<String, String>>{
    'en': <String, String>{
      'title': 'Guided audio',
      'sub': 'Listen to the Rosary, Night Prayer and prayers for sleep',
      'lock':
          'Listen to the guided Rosary, Night Prayer and prayers for sleep with Prayer Life Complete.',
      'intro':
          'Listen and pray along, with the screen locked if you wish. The recordings are in English.',
      'rosary': 'Guided Rosary',
      'rosarySub': 'The mysteries of the day, prayed aloud',
      'night': 'Night Prayer',
      'nightSub': 'Compline prayers to end the day',
      'sleep': 'Prayers for sleep',
      'sleepSub': 'Slow night prayers with a sleep timer',
      'play': 'Play',
      'pause': 'Pause',
      'previous': 'Previous prayer',
      'next': 'Next prayer',
      'mysteries': 'Mysteries',
      'timer': 'Sleep timer',
      'timerOff': 'Off',
      'timerMinutes': '{0} min',
      'timerLeft': 'Stops in {0}',
      'timerEnded': 'The sleep timer has ended.',
      'partOf': '{0} of {1}',
      'done': 'Amen.',
      'again': 'Play again',
      'unavailable': 'The recording could not be played.',
    },
    'es': <String, String>{
      'title': 'Audio guiado',
      'sub':
          'Escucha el Rosario, la oración de la noche y oraciones para dormir',
      'lock':
          'Escucha el Rosario guiado, la oración de la noche y oraciones para dormir con Prayer Life Complete.',
      'intro':
          'Escucha y reza, con la pantalla bloqueada si lo deseas. Las grabaciones están en inglés.',
      'rosary': 'Rosario guiado',
      'rosarySub': 'Los misterios del día, rezados en voz alta',
      'night': 'Oración de la noche',
      'nightSub': 'Oraciones de Completas para terminar el día',
      'sleep': 'Oraciones para dormir',
      'sleepSub': 'Oraciones nocturnas pausadas con temporizador',
      'play': 'Reproducir',
      'pause': 'Pausa',
      'previous': 'Oración anterior',
      'next': 'Oración siguiente',
      'mysteries': 'Misterios',
      'timer': 'Temporizador',
      'timerOff': 'Desactivado',
      'timerMinutes': '{0} min',
      'timerLeft': 'Se detiene en {0}',
      'timerEnded': 'El temporizador ha terminado.',
      'partOf': '{0} de {1}',
      'done': 'Amén.',
      'again': 'Reproducir de nuevo',
      'unavailable': 'No se pudo reproducir la grabación.',
    },
    'fr': <String, String>{
      'title': 'Audio guidé',
      'sub':
          'Écoutez le Rosaire, la prière de la nuit et des prières pour le sommeil',
      'lock':
          'Écoutez le Rosaire guidé, la prière de la nuit et des prières pour le sommeil avec Prayer Life Complete.',
      'intro':
          'Écoutez et priez, écran verrouillé si vous le souhaitez. Les enregistrements sont en anglais.',
      'rosary': 'Rosaire guidé',
      'rosarySub': 'Les mystères du jour, priés à voix haute',
      'night': 'Prière de la nuit',
      'nightSub': 'Prières de Complies pour finir la journée',
      'sleep': 'Prières pour le sommeil',
      'sleepSub': 'Prières lentes du soir avec minuteur',
      'play': 'Lecture',
      'pause': 'Pause',
      'previous': 'Prière précédente',
      'next': 'Prière suivante',
      'mysteries': 'Mystères',
      'timer': 'Minuteur',
      'timerOff': 'Désactivé',
      'timerMinutes': '{0} min',
      'timerLeft': 'Arrêt dans {0}',
      'timerEnded': 'Le minuteur est terminé.',
      'partOf': '{0} sur {1}',
      'done': 'Amen.',
      'again': 'Réécouter',
      'unavailable': 'L’enregistrement n’a pas pu être lu.',
    },
    'pt': <String, String>{
      'title': 'Áudio guiado',
      'sub': 'Ouça o Terço, a oração da noite e orações para dormir',
      'lock':
          'Ouça o Terço guiado, a oração da noite e orações para dormir com o Prayer Life Complete.',
      'intro':
          'Ouça e reze, com o ecrã bloqueado se desejar. As gravações estão em inglês.',
      'rosary': 'Terço guiado',
      'rosarySub': 'Os mistérios do dia, rezados em voz alta',
      'night': 'Oração da noite',
      'nightSub': 'Orações de Completas para terminar o dia',
      'sleep': 'Orações para dormir',
      'sleepSub': 'Orações noturnas lentas com temporizador',
      'play': 'Reproduzir',
      'pause': 'Pausa',
      'previous': 'Oração anterior',
      'next': 'Oração seguinte',
      'mysteries': 'Mistérios',
      'timer': 'Temporizador',
      'timerOff': 'Desligado',
      'timerMinutes': '{0} min',
      'timerLeft': 'Para em {0}',
      'timerEnded': 'O temporizador terminou.',
      'partOf': '{0} de {1}',
      'done': 'Amém.',
      'again': 'Reproduzir de novo',
      'unavailable': 'Não foi possível reproduzir a gravação.',
    },
    'it': <String, String>{
      'title': 'Audio guidato',
      'sub':
          'Ascolta il Rosario, la preghiera della notte e preghiere per dormire',
      'lock':
          'Ascolta il Rosario guidato, la preghiera della notte e preghiere per dormire con Prayer Life Complete.',
      'intro':
          'Ascolta e prega, con lo schermo bloccato se vuoi. Le registrazioni sono in inglese.',
      'rosary': 'Rosario guidato',
      'rosarySub': 'I misteri del giorno, pregati ad alta voce',
      'night': 'Preghiera della notte',
      'nightSub': 'Preghiere di Compieta per concludere la giornata',
      'sleep': 'Preghiere per dormire',
      'sleepSub': 'Preghiere lente della sera con timer',
      'play': 'Riproduci',
      'pause': 'Pausa',
      'previous': 'Preghiera precedente',
      'next': 'Preghiera successiva',
      'mysteries': 'Misteri',
      'timer': 'Timer',
      'timerOff': 'Disattivato',
      'timerMinutes': '{0} min',
      'timerLeft': 'Si ferma tra {0}',
      'timerEnded': 'Il timer è terminato.',
      'partOf': '{0} di {1}',
      'done': 'Amen.',
      'again': 'Riproduci di nuovo',
      'unavailable': 'Non è stato possibile riprodurre la registrazione.',
    },
  };
}
