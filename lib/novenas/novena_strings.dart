import '../core/ui_copy.dart';
import '../data/journeys.dart';

class NovenaStrings {
  const NovenaStrings._();

  static String t(String key) => JourneyText.resolve(all[key], language: UiCopy.code);

  static const Map<String, LocalizedJourneyText> all = <String, LocalizedJourneyText>{
    'catalogue': <String, String>{'en': "All novenas", 'es': "Todas las novenas", 'fr': "Toutes les neuvaines", 'pt': "Todas as novenas", 'it': "Tutte le novene"},
    'subtitle': <String, String>{'en': "34 novenas, each nine days of prayer", 'es': "34 novenas, cada una de nueve días de oración", 'fr': "34 neuvaines de neuf jours de prière", 'pt': "34 novenas, cada uma com nove dias de oração", 'it': "34 novene, ciascuna di nove giorni di preghiera"},
    'intention': <String, String>{'en': "By intention", 'es': "Por intención", 'fr': "Par intention", 'pt': "Por intenção", 'it': "Per intenzione"},
    'feast': <String, String>{'en': "By feast", 'es': "Por fiesta", 'fr': "Par fête", 'pt': "Por festa", 'it': "Per festa"},
    'all': <String, String>{'en': "All", 'es': "Todas", 'fr': "Toutes", 'pt': "Todas", 'it': "Tutte"},
    'feastDay': <String, String>{'en': "Feast", 'es': "Fiesta", 'fr': "Fête", 'pt': "Festa", 'it': "Festa"},
    'start': <String, String>{'en': "Suggested start", 'es': "Comienzo sugerido", 'fr': "Début conseillé", 'pt': "Início sugerido", 'it': "Inizio consigliato"},
    'anytime': <String, String>{'en': "Can be prayed at any time", 'es': "Puede rezarse en cualquier momento", 'fr': "Peut être priée à tout moment", 'pt': "Pode ser rezada em qualquer altura", 'it': "Si può pregare in qualsiasi momento"},
    'general': <String, String>{'en': "Remind me before every feast novena", 'es': "Recordarme antes de cada novena de fiesta", 'fr': "Me rappeler chaque neuvaine avant les fêtes", 'pt': "Lembrar-me antes de cada novena de festa", 'it': "Ricordami ogni novena prima delle feste"},
    'remind': <String, String>{'en': "Remind me to start", 'es': "Recordarme que empiece", 'fr': "Me rappeler de commencer", 'pt': "Lembrar-me de começar", 'it': "Ricordami di iniziare"},
    'remindHelp': <String, String>{'en': "Nine days before the feast, at 9:00.", 'es': "Nueve días antes de la fiesta, a las 9:00.", 'fr': "Neuf jours avant la fête, à 9 h 00.", 'pt': "Nove dias antes da festa, às 9:00.", 'it': "Nove giorni prima della festa, alle 9:00."},
    'denied': <String, String>{'en': "Notifications are not allowed. You can allow them in your device settings.", 'es': "No se permiten notificaciones. Puedes activarlas en los ajustes del dispositivo.", 'fr': "Les notifications ne sont pas autorisées. Vous pouvez les activer dans les réglages de votre appareil.", 'pt': "As notificações não estão permitidas. Pode ativá-las nas definições do dispositivo.", 'it': "Le notifiche non sono consentite. Puoi attivarle nelle impostazioni del dispositivo."},
    'disabled': <String, String>{'en': "All reminders are turned off. Turn them on in reminder settings.", 'es': "Todos los recordatorios están desactivados. Actívalos en los ajustes de recordatorios.", 'fr': "Tous les rappels sont désactivés. Activez-les dans les réglages des rappels.", 'pt': "Todos os lembretes estão desativados. Ative-os nas definições dos lembretes.", 'it': "Tutti i promemoria sono disattivati. Attivali nelle impostazioni dei promemoria."},
    'body': <String, String>{'en': "Today is the suggested day to start this novena. The feast is in nine days.", 'es': "Hoy es el día sugerido para comenzar esta novena. La fiesta es dentro de nueve días.", 'fr': "C’est aujourd’hui le jour conseillé pour commencer cette neuvaine. La fête est dans neuf jours.", 'pt': "Hoje é o dia sugerido para começar esta novena. A festa é daqui a nove dias.", 'it': "Oggi è il giorno consigliato per iniziare questa novena. La festa è tra nove giorni."},
    'multi': <String, String>{'en': "Novena reminders", 'es': "Recordatorios de novenas", 'fr': "Rappels de neuvaines", 'pt': "Lembretes de novenas", 'it': "Promemoria delle novene"},
    'multiBody': <String, String>{'en': "Today is the suggested day to start: {0}", 'es': "Hoy es el día sugerido para comenzar: {0}", 'fr': "C’est aujourd’hui le jour conseillé pour commencer : {0}", 'pt': "Hoje é o dia sugerido para começar: {0}", 'it': "Oggi è il giorno consigliato per iniziare: {0}"},
    'intro': <String, String>{'en': "Pray for nine days. You can begin on the suggested date or on any other day. If you miss a day, continue where you left off.", 'es': "Reza durante nueve días. Puedes comenzar en la fecha sugerida o cualquier otro día. Si dejas pasar un día, continúa donde lo dejaste.", 'fr': "Priez pendant neuf jours. Vous pouvez commencer à la date conseillée ou un autre jour. Si vous manquez un jour, reprenez là où vous vous êtes arrêté.", 'pt': "Reze durante nove dias. Pode começar na data sugerida ou noutro dia. Se perder um dia, continue onde ficou.", 'it': "Prega per nove giorni. Puoi iniziare nella data consigliata o in qualsiasi altro giorno. Se salti un giorno, riprendi da dove ti eri fermato."},
    'christmas': <String, String>{'en': "The traditional St Andrew Christmas devotion is repeated from 30 November until Christmas Eve. This novena offers nine prayers for the days before Christmas.", 'es': "La devoción navideña tradicional de san Andrés se repite desde el 30 de noviembre hasta Nochebuena. Esta novena ofrece nueve oraciones para los días anteriores a Navidad.", 'fr': "La dévotion traditionnelle de saint André pour Noël se répète du 30 novembre à la veille de Noël. Cette neuvaine propose neuf prières pour les jours qui précèdent Noël.", 'pt': "A devoção natalícia tradicional de Santo André repete-se de 30 de novembro até à véspera de Natal. Esta novena oferece nove orações para os dias anteriores ao Natal.", 'it': "La tradizionale devozione natalizia di sant’Andrea si ripete dal 30 novembre alla vigilia di Natale. Questa novena offre nove preghiere per i giorni prima del Natale."},
    'memory': <String, String>{'en': "This novena is not tied to a particular feast. You can begin today.", 'es': "Esta novena no está vinculada a una fiesta concreta. Puedes comenzar hoy.", 'fr': "Cette neuvaine n’est liée à aucune fête particulière. Vous pouvez commencer aujourd’hui.", 'pt': "Esta novena não está ligada a uma festa específica. Pode começar hoje.", 'it': "Questa novena non è legata a una festa particolare. Puoi iniziare oggi."},
    'mercy': <String, String>{'en': "Mercy and trust", 'es': "Misericordia y confianza", 'fr': "Miséricorde et confiance", 'pt': "Misericórdia e confiança", 'it': "Misericordia e fiducia"},
    'help': <String, String>{'en': "Difficult situations", 'es': "Situaciones difíciles", 'fr': "Situations difficiles", 'pt': "Situações difíceis", 'it': "Situazioni difficili"},
    'mary': <String, String>{'en': "With Mary", 'es': "Con María", 'fr': "Avec Marie", 'pt': "Com Maria", 'it': "Con Maria"},
    'family': <String, String>{'en': "Family and children", 'es': "Familia e hijos", 'fr': "Famille et enfants", 'pt': "Família e filhos", 'it': "Famiglia e figli"},
    'healing': <String, String>{'en': "Healing", 'es': "Sanación", 'fr': "Guérison", 'pt': "Cura", 'it': "Guarigione"},
    'guidance': <String, String>{'en': "Guidance and courage", 'es': "Guía y valentía", 'fr': "Discernement et courage", 'pt': "Orientação e coragem", 'it': "Discernimento e coraggio"},
    'peace': <String, String>{'en': "Peace and creation", 'es': "Paz y creación", 'fr': "Paix et création", 'pt': "Paz e criação", 'it': "Pace e creato"},
    'protection': <String, String>{'en': "Protection", 'es': "Protección", 'fr': "Protection", 'pt': "Proteção", 'it': "Protezione"},
    'departed': <String, String>{'en': "The departed", 'es': "Los difuntos", 'fr': "Les défunts", 'pt': "Os defuntos", 'it': "I defunti"},
    'church': <String, String>{'en': "Faith and the Church", 'es': "Fe e Iglesia", 'fr': "Foi et Église", 'pt': "Fé e Igreja", 'it': "Fede e Chiesa"},
    'poor': <String, String>{'en': "The poor", 'es': "Los pobres", 'fr': "Les pauvres", 'pt': "Os pobres", 'it': "I poveri"},
    'work': <String, String>{'en': "Work", 'es': "Trabajo", 'fr': "Travail", 'pt': "Trabalho", 'it': "Lavoro"},
    'young': <String, String>{'en': "Young people", 'es': "Jóvenes", 'fr': "Jeunes", 'pt': "Jovens", 'it': "Giovani"},
  };
}
