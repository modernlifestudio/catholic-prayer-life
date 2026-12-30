import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/day_clock.dart';
import '../core/lent_journey.dart';
import '../core/ui_copy.dart';
import 'app_storage.dart';
import 'journeys.dart';
import 'spiritual_days.dart';

enum LentPractice { fasting, almsgiving }

/// 1.7.1: fasting and almsgiving within the existing Lent journey.
/// Each recorded day also counts for the prayer chain.
class LentPractices {
  const LentPractices._();

  static const String storageKey = 'lent_practices_v1';
  static const String fridayReminderKey = 'cpl_rem_lent_friday_on';
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static JourneyDefinition get journey => LentJourney.lent;

  /// Ash Wednesday to Easter Sunday, inclusive, using the journey's dates.
  static bool inSeason(DateTime day) =>
      !journey.isBeforeStart(day) && !journey.isAfterEnd(day);

  static JourneyDay content(DateTime day) =>
      journey.restContent(day) ?? journey.days[journey.calendarIndex(day)];

  static bool canRecord(LentPractice practice, DateTime day) {
    if (!inSeason(day)) return false;
    // Sundays are days of rest from Lenten fasting.
    if (practice == LentPractice.fasting && journey.isRestDay(day)) {
      return false;
    }
    return true;
  }

  static bool get fridayReminderOn => AppStorage.getFlag(fridayReminderKey);

  static List<DateTime> fridays() => <DateTime>[
    for (
      DateTime d = journey.availableFrom!;
      d.isBefore(journey.availableUntil!);
      d = DateTime(d.year, d.month, d.day + 1)
    )
      if (d.weekday == DateTime.friday) d,
  ];

  /// The Solemnity of Saint Joseph, 19 March 2027, is exempt from Friday
  /// abstinence, as the existing Lent journey explains.
  static bool abstinenceRequired(DateTime day) =>
      !(day.month == 3 && day.day == 19);

  static Map<String, Set<String>> _load() {
    final Map<String, Set<String>> out = <String, Set<String>>{
      for (final LentPractice p in LentPractice.values) p.name: <String>{},
    };
    final String? raw = AppStorage.getStr(storageKey);
    if (raw == null) return out;
    try {
      final Object? o = jsonDecode(raw);
      if (o is Map) {
        for (final LentPractice p in LentPractice.values) {
          final Object? list = o[p.name];
          if (list is List) out[p.name]!.addAll(list.whereType<String>());
        }
      }
    } on FormatException {
      // Treat unreadable data as empty.
    }
    return out;
  }

  static bool done(LentPractice practice, DateTime day) =>
      _load()[practice.name]!.contains(SpiritualDays.dayKey(day));

  static int count(LentPractice practice) => _load()[practice.name]!.length;

  /// Marks today's practice. Removing a mark never removes a day from the
  /// prayer chain, as with ending a journey.
  static bool set(LentPractice practice, bool on, {DateTime? now}) {
    final DateTime at = now ?? DayClock.instance.now();
    if (!canRecord(practice, at)) return false;
    final Map<String, Set<String>> data = _load();
    final Set<String> days = data[practice.name]!;
    final String key = SpiritualDays.dayKey(at);
    final bool changed = on ? days.add(key) : days.remove(key);
    if (on) SpiritualDays.record(at);
    if (changed) {
      AppStorage.setStr(
        storageKey,
        jsonEncode(<String, List<String>>{
          for (final MapEntry<String, Set<String>> e in data.entries)
            e.key: e.value.toList()..sort(),
        }),
      );
      changes.value++;
    }
    return changed;
  }

  static String t(String key, [List<Object> args = const <Object>[]]) {
    final List<String>? values = texts[key];
    if (values == null) return key;
    const List<String> languages = <String>['en', 'es', 'fr', 'pt', 'it'];
    final int i = languages.indexOf(UiCopy.code);
    String s = values[i < 0 ? 0 : i];
    for (int n = 0; n < args.length; n++) {
      s = s.replaceAll('{$n}', args[n].toString());
    }
    return s;
  }

  /// English, Spanish, French, Portuguese, Italian.
  static const Map<String, List<String>> texts = <String, List<String>>{
    'day': <String>[
      "Lent · Day {0} of {1}",
      "Cuaresma · Día {0} de {1}",
      "Carême · Jour {0} sur {1}",
      "Quaresma · Dia {0} de {1}",
      "Quaresima · Giorno {0} di {1}",
    ],
    'sunday': <String>[
      "Lent · Sunday rest",
      "Cuaresma · Descanso del domingo",
      "Carême · Repos du dimanche",
      "Quaresma · Descanso de domingo",
      "Quaresima · Riposo della domenica",
    ],
    'read': <String>[
      "Read today’s reflection",
      "Leer la reflexión de hoy",
      "Lire la réflexion du jour",
      "Ler a reflexão de hoje",
      "Leggi la riflessione di oggi",
    ],
    'tracker': <String>[
      "Fasting and almsgiving",
      "Ayuno y limosna",
      "Jeûne et aumône",
      "Jejum e esmola",
      "Digiuno ed elemosina",
    ],
    'fasting': <String>[
      "Fasting or self-denial",
      "Ayuno o renuncia",
      "Jeûne ou renoncement",
      "Jejum ou renúncia",
      "Digiuno o rinuncia",
    ],
    'fastingSub': <String>[
      "Fasting, abstinence from meat, or a small sacrifice",
      "Ayuno, abstinencia de carne o un pequeño sacrificio",
      "Jeûne, abstinence de viande ou petit sacrifice",
      "Jejum, abstinência de carne ou um pequeno sacrifício",
      "Digiuno, astinenza dalla carne o un piccolo sacrificio",
    ],
    'almsgiving': <String>[
      "Almsgiving",
      "Limosna",
      "Aumône",
      "Esmola",
      "Elemosina",
    ],
    'almsgivingSub': <String>[
      "Giving money, food or time to someone in need",
      "Dar dinero, comida o tiempo a quien lo necesita",
      "Donner de l’argent, de la nourriture ou du temps à une personne dans le besoin",
      "Dar dinheiro, comida ou tempo a quem precisa",
      "Dare denaro, cibo o tempo a chi è nel bisogno",
    ],
    'rest': <String>[
      "Sunday is a day of rest from fasting.",
      "El domingo es un día de descanso del ayuno.",
      "Le dimanche est un jour de repos du jeûne.",
      "O domingo é um dia de descanso do jejum.",
      "La domenica è un giorno di riposo dal digiuno.",
    ],
    'totals': <String>[
      "This Lent: {0} fasting · {1} almsgiving",
      "Esta Cuaresma: {0} de ayuno · {1} de limosna",
      "Ce Carême : {0} de jeûne · {1} d’aumône",
      "Nesta Quaresma: {0} de jejum · {1} de esmola",
      "Questa Quaresima: {0} di digiuno · {1} di elemosina",
    ],
    'chain': <String>[
      "Each day you mark counts towards your prayer chain.",
      "Cada día que marques cuenta para tu cadena de oración.",
      "Chaque jour coché compte pour votre chaîne de prière.",
      "Cada dia que marcar conta para a sua corrente de oração.",
      "Ogni giorno che segni conta per la tua catena di preghiera.",
    ],
    'viewChain': <String>[
      "View prayer chain",
      "Ver la cadena de oración",
      "Voir la chaîne de prière",
      "Ver a corrente de oração",
      "Vedi la catena di preghiera",
    ],
    'reminder': <String>[
      "Lent Friday reminders",
      "Recordatorios de los viernes de Cuaresma",
      "Rappels des vendredis de Carême",
      "Lembretes das sextas-feiras da Quaresma",
      "Promemoria dei venerdì di Quaresima",
    ],
    'reminderSub': <String>[
      "Abstinence in the morning, Stations of the Cross in the afternoon",
      "Abstinencia por la mañana, Vía Crucis por la tarde",
      "Abstinence le matin, chemin de croix l’après-midi",
      "Abstinência de manhã, Via-Sacra à tarde",
      "Astinenza al mattino, Via Crucis nel pomeriggio",
    ],
    'denied': <String>[
      "Notifications are not allowed on this device.",
      "Las notificaciones no están permitidas en este dispositivo.",
      "Les notifications ne sont pas autorisées sur cet appareil.",
      "As notificações não estão autorizadas neste dispositivo.",
      "Le notificazioni non sono consentite su questo dispositivo.",
    ],
    'paused': <String>[
      "All notifications are disabled.",
      "Todas las notificaciones están desactivadas.",
      "Toutes les notifications sont désactivées.",
      "Todas as notificações estão desativadas.",
      "Tutte le notifiche sono disattivate.",
    ],
    'abstinenceTitle': <String>[
      "Friday abstinence",
      "Abstinencia del viernes",
      "Abstinence du vendredi",
      "Abstinência de sexta-feira",
      "Astinenza del venerdì",
    ],
    'abstinenceBody': <String>[
      "Today is a Friday of Lent. Remember to abstain from meat and offer the day to God.",
      "Hoy es viernes de Cuaresma. Recuerda abstenerte de carne y ofrecer el día a Dios.",
      "C’est un vendredi de Carême. Pensez à vous abstenir de viande et à offrir cette journée à Dieu.",
      "Hoje é sexta-feira da Quaresma. Lembre-se de se abster de carne e de oferecer o dia a Deus.",
      "Oggi è venerdì di Quaresima. Ricordati di astenerti dalla carne e di offrire la giornata a Dio.",
    ],
    'stationsTitle': <String>[
      "Stations of the Cross",
      "Vía Crucis",
      "Chemin de croix",
      "Via-Sacra",
      "Via Crucis",
    ],
    'stationsBody': <String>[
      "Take a few moments this Friday to walk with Jesus on the way to the Cross.",
      "Tómate unos momentos este viernes para caminar con Jesús en el camino de la Cruz.",
      "Prenez quelques instants ce vendredi pour marcher avec Jésus sur le chemin de la Croix.",
      "Dedique alguns momentos nesta sexta-feira a caminhar com Jesus no caminho da Cruz.",
      "Dedica qualche momento questo venerdì a camminare con Gesù sulla via della Croce.",
    ],
    'source': <String>[
      "Catechism of the Catholic Church 1434–1438",
      "Catecismo de la Iglesia Católica 1434–1438",
      "Catéchisme de l’Église catholique 1434–1438",
      "Catecismo da Igreja Católica 1434–1438",
      "Catechismo della Chiesa Cattolica 1434–1438",
    ],
  };
}
