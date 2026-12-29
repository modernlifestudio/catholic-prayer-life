import '../data/journeys.dart';
import 'ui_copy.dart';

class JourneyStrings {
  const JourneyStrings._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    final String s = JourneyText.resolve(all[key], language: UiCopy.code);
    return s.replaceAllMapped(RegExp(r"\{([0-9]+)\}"), (Match match) {
      final int i = int.parse(match.group(1)!);
      return i < args.length ? args[i].toString() : match.group(0)!;
    });
  }

  static const Map<String, LocalizedJourneyText>
  all = <String, LocalizedJourneyText>{
    "journeys": <String, String>{
      "en": "Journeys",
      "es": "Itinerarios de oración",
      "fr": "Parcours de prière",
      "pt": "Caminhos de oração",
      "it": "Percorsi di preghiera",
    },
    "continue": <String, String>{
      "en": "Continue your journey",
      "es": "Continúa tu itinerario",
      "fr": "Poursuivez votre parcours",
      "pt": "Continue o seu caminho",
      "it": "Continua il tuo percorso",
    },
    "dayOf": <String, String>{
      "en": "Day {0} of {1}",
      "es": "Día {0} de {1}",
      "fr": "Jour {0} sur {1}",
      "pt": "Dia {0} de {1}",
      "it": "Giorno {0} di {1}",
    },
    "free": <String, String>{
      "en": "Free",
      "es": "Gratis",
      "fr": "Gratuit",
      "pt": "Gratuito",
      "it": "Gratuito",
    },
    "completed": <String, String>{
      "en": "Completed",
      "es": "Completado",
      "fr": "Terminé",
      "pt": "Concluído",
      "it": "Completato",
    },
    "start": <String, String>{
      "en": "Begin",
      "es": "Comenzar",
      "fr": "Commencer",
      "pt": "Começar",
      "it": "Inizia",
    },
    "own": <String, String>{
      "en": "My own intention",
      "es": "Mi propia intención",
      "fr": "Mon intention personnelle",
      "pt": "A minha própria intenção",
      "it": "La mia intenzione",
    },
    "ownHint": <String, String>{
      "en": "Write your intention",
      "es": "Escribe tu intención",
      "fr": "Écrivez votre intention",
      "pt": "Escreva a sua intenção",
      "it": "Scrivi la tua intenzione",
    },
    "private": <String, String>{
      "en": "Your intention stays on this phone.",
      "es": "Tu intención queda en este teléfono.",
      "fr": "Votre intention reste sur ce téléphone.",
      "pt": "A sua intenção fica neste telemóvel.",
      "it": "La tua intenzione rimane su questo telefono.",
    },
    "yourIntention": <String, String>{
      "en": "Your intention",
      "es": "Tu intención",
      "fr": "Votre intention",
      "pt": "A sua intenção",
      "it": "La tua intenzione",
    },
    "prayed": <String, String>{
      "en": "I have prayed",
      "es": "He rezado",
      "fr": "J’ai prié",
      "pt": "Já rezei",
      "it": "Ho pregato",
    },
    "prayedToday": <String, String>{
      "en": "Today’s prayer is complete. Come back tomorrow for the next day.",
      "es":
          "La oración de hoy está completa. Vuelve mañana para el siguiente día.",
      "fr":
          "La prière d’aujourd’hui est terminée. Revenez demain pour le jour suivant.",
      "pt": "A oração de hoje está completa. Volte amanhã para o dia seguinte.",
      "it":
          "La preghiera di oggi è completa. Torna domani per il giorno successivo.",
    },
    "doneToday": <String, String>{
      "en": "Prayed today",
      "es": "Rezado hoy",
      "fr": "Prié aujourd’hui",
      "pt": "Já rezou hoje",
      "it": "Preghiera fatta oggi",
    },
    "tomorrow": <String, String>{
      "en": "Tomorrow: {0}",
      "es": "Mañana: {0}",
      "fr": "Demain : {0}",
      "pt": "Amanhã: {0}",
      "it": "Domani: {0}",
    },
    "next": <String, String>{
      "en": "Next: {0}",
      "es": "Siguiente: {0}",
      "fr": "Ensuite : {0}",
      "pt": "A seguir: {0}",
      "it": "Prossimo: {0}",
    },
    "reminder": <String, String>{
      "en": "Daily reminder at {0}",
      "es": "Recordatorio diario a las {0}",
      "fr": "Rappel quotidien à {0}",
      "pt": "Lembrete diário às {0}",
      "it": "Promemoria quotidiano alle {0}",
    },
    "denied": <String, String>{
      "en":
          "Notifications are not allowed. You can allow them in your phone’s settings.",
      "es":
          "Las notificaciones no están permitidas. Puedes permitirlas en los ajustes del teléfono.",
      "fr":
          "Les notifications ne sont pas autorisées. Vous pouvez les autoriser dans les réglages de votre téléphone.",
      "pt":
          "As notificações não estão permitidas. Pode permiti-las nas definições do telemóvel.",
      "it":
          "Le notifiche non sono consentite. Puoi consentirle nelle impostazioni del telefono.",
    },
    "paused": <String, String>{
      "en": "All notifications are turned off in your reminder settings.",
      "es":
          "Todas las notificaciones están desactivadas en tus ajustes de recordatorios.",
      "fr":
          "Toutes les notifications sont désactivées dans vos réglages de rappels.",
      "pt":
          "Todas as notificações estão desativadas nas definições de lembretes.",
      "it":
          "Tutte le notifiche sono disattivate nelle impostazioni dei promemoria.",
    },
    "settings": <String, String>{
      "en": "Reminder settings",
      "es": "Ajustes de recordatorios",
      "fr": "Réglages des rappels",
      "pt": "Definições de lembretes",
      "it": "Impostazioni promemoria",
    },
    "again": <String, String>{
      "en": "Begin again",
      "es": "Comenzar de nuevo",
      "fr": "Recommencer",
      "pt": "Começar de novo",
      "it": "Inizia di nuovo",
    },
    "end": <String, String>{
      "en": "End this journey",
      "es": "Terminar este itinerario",
      "fr": "Mettre fin à ce parcours",
      "pt": "Terminar este caminho",
      "it": "Termina questo percorso",
    },
    "endQuestion": <String, String>{
      "en": "End this journey?",
      "es": "¿Terminar este itinerario?",
      "fr": "Mettre fin à ce parcours ?",
      "pt": "Terminar este caminho?",
      "it": "Terminare questo percorso?",
    },
    "endBody": <String, String>{
      "en":
          "This journey and its reminders will be removed. The days you prayed still count.",
      "es":
          "Se eliminarán este itinerario y sus recordatorios. Los días en que rezaste siguen contando.",
      "fr":
          "Ce parcours et ses rappels seront supprimés. Les jours où vous avez prié restent comptés.",
      "pt":
          "Este caminho e os seus lembretes serão removidos. Os dias em que rezou continuam a contar.",
      "it":
          "Questo percorso e i suoi promemoria saranno rimossi. I giorni in cui hai pregato restano validi.",
    },
    "cancel": <String, String>{
      "en": "Cancel",
      "es": "Cancelar",
      "fr": "Annuler",
      "pt": "Cancelar",
      "it": "Annulla",
    },
    "endConfirm": <String, String>{
      "en": "End journey",
      "es": "Terminar itinerario",
      "fr": "Mettre fin",
      "pt": "Terminar caminho",
      "it": "Termina percorso",
    },
    "done": <String, String>{
      "en": "Done",
      "es": "Hecho",
      "fr": "Terminé",
      "pt": "Concluído",
      "it": "Fatto",
    },
    "back": <String, String>{
      "en": "Back",
      "es": "Atrás",
      "fr": "Retour",
      "pt": "Voltar",
      "it": "Indietro",
    },
    "about": <String, String>{
      "en": "About this journey",
      "es": "Sobre este itinerario",
      "fr": "À propos de ce parcours",
      "pt": "Sobre este caminho",
      "it": "Su questo percorso",
    },
    "begins": <String, String>{
      "en": "Begins on {0}",
      "es": "Comienza el {0}",
      "fr": "Commence le {0}",
      "pt": "Começa a {0}",
      "it": "Inizia il {0}",
    },
    "rest": <String, String>{
      "en":
          "Today is a day of rest on this journey. Your next prayer will be waiting.",
      "es":
          "Hoy es un día de descanso en este itinerario. Tu próxima oración te esperará.",
      "fr":
          "Aujourd’hui est un jour de repos sur ce parcours. Votre prochaine prière vous attendra.",
      "pt":
          "Hoje é um dia de descanso neste caminho. A sua próxima oração ficará à sua espera.",
      "it":
          "Oggi è un giorno di riposo in questo percorso. La prossima preghiera ti aspetterà.",
    },
    "customPrayer": <String, String>{
      "en": "Lord, I bring before you this intention: {0}",
      "es": "Señor, pongo ante ti esta intención: {0}",
      "fr": "Seigneur, je dépose devant toi cette intention : {0}",
      "pt": "Senhor, coloco diante de ti esta intenção: {0}",
      "it": "Signore, porto davanti a te questa intenzione: {0}",
    },
    "notificationBody": <String, String>{
      "en": "Day {0} of {1}. Take a quiet moment to pray.",
      "es": "Día {0} de {1}. Dedica un momento de calma a rezar.",
      "fr": "Jour {0} sur {1}. Prenez un moment de calme pour prier.",
      "pt": "Dia {0} de {1}. Reserve um momento tranquilo para rezar.",
      "it": "Giorno {0} di {1}. Dedica un momento di quiete alla preghiera.",
    },
    "lockedTitle": <String, String>{
      "en": "Continue with Complete",
      "es": "Continúa con Complete",
      "fr": "Continuez avec Complete",
      "pt": "Continue com o Complete",
      "it": "Continua con Complete",
    },
    "lockedBody": <String, String>{
      "en":
          "Your {0} free days are complete. Unlock Prayer Life Complete to continue this journey. Your progress is saved.",
      "es":
          "Has terminado tus {0} días gratuitos. Desbloquea Prayer Life Complete para continuar este itinerario. Tu progreso está guardado.",
      "fr":
          "Vos {0} jours gratuits sont terminés. Débloquez Prayer Life Complete pour poursuivre ce parcours. Votre progression est enregistrée.",
      "pt":
          "Terminou os seus {0} dias gratuitos. Desbloqueie o Prayer Life Complete para continuar este caminho. O seu progresso está guardado.",
      "it":
          "Hai completato i tuoi {0} giorni gratuiti. Sblocca Prayer Life Complete per continuare questo percorso. I tuoi progressi sono salvati.",
    },
    "unlock": <String, String>{
      "en": "Unlock Complete",
      "es": "Desbloquear Complete",
      "fr": "Débloquer Complete",
      "pt": "Desbloquear o Complete",
      "it": "Sblocca Complete",
    },
    "ended": <String, String>{
      "en": "This season’s journey has ended.",
      "es": "El itinerario de este tiempo litúrgico ha terminado.",
      "fr": "Le parcours de ce temps liturgique est terminé.",
      "pt": "O caminho deste tempo litúrgico terminou.",
      "it": "Il percorso di questo tempo liturgico è terminato.",
    },
    "freeDays": <String, String>{
      "en": "First {0} days free",
      "es": "Primeros {0} días gratis",
      "fr": "{0} premiers jours gratuits",
      "pt": "Primeiros {0} dias grátis",
      "it": "Primi {0} giorni gratuiti",
    },
    "offerTitle": <String, String>{
      "en": "A fresh start this Lent",
      "es": "Un nuevo comienzo esta Cuaresma",
      "fr": "Un nouveau départ pour ce Carême",
      "pt": "Um novo começo nesta Quaresma",
      "it": "Un nuovo inizio questa Quaresima",
    },
    "offerBody": <String, String>{
      "en":
          "Lent begins on Ash Wednesday, {0}. Prepare a little time each day to pray with the Church. Your first {1} days are free.",
      "es":
          "La Cuaresma comienza el Miércoles de Ceniza, {0}. Reserva un poco de tiempo cada día para rezar con la Iglesia. Tus primeros {1} días son gratis.",
      "fr":
          "Le Carême commence le mercredi des Cendres, {0}. Réservez un peu de temps chaque jour pour prier avec l’Église. Vos {1} premiers jours sont gratuits.",
      "pt":
          "A Quaresma começa na Quarta-feira de Cinzas, {0}. Reserve um pouco de tempo por dia para rezar com a Igreja. Os seus primeiros {1} dias são grátis.",
      "it":
          "La Quaresima comincia il Mercoledì delle Ceneri, {0}. Dedica un po’ di tempo ogni giorno per pregare con la Chiesa. I tuoi primi {1} giorni sono gratuiti.",
    },
    "offerOpen": <String, String>{
      "en": "Walk to Easter with the Church",
      "es": "Camina hacia la Pascua con la Iglesia",
      "fr": "Marchez vers Pâques avec l’Église",
      "pt": "Caminhe para a Páscoa com a Igreja",
      "it": "Cammina verso la Pasqua con la Chiesa",
    },
    "offerOpenBody": <String, String>{
      "en": "Join the Lent journey today with a short reflection and prayer.",
      "es":
          "Únete hoy al itinerario de Cuaresma con una breve reflexión y oración.",
      "fr":
          "Rejoignez aujourd’hui le parcours de Carême avec une courte réflexion et une prière.",
      "pt":
          "Junte-se hoje ao caminho da Quaresma com uma breve reflexão e oração.",
      "it":
          "Unisciti oggi al percorso di Quaresima con una breve riflessione e una preghiera.",
    },
    "sunday": <String, String>{
      "en": "Sunday",
      "es": "Domingo",
      "fr": "Dimanche",
      "pt": "Domingo",
      "it": "Domenica",
    },
    "sourceFailed": <String, String>{
      "en": "Could not open the source.",
      "es": "No se pudo abrir la fuente.",
      "fr": "Impossible d’ouvrir la source.",
      "pt": "Não foi possível abrir a fonte.",
      "it": "Impossibile aprire la fonte.",
    },
  };
}

class JourneyContent {
  const JourneyContent._();

  static const JourneyDefinition novena = JourneyDefinition(
    id: 'novena',
    title: <String, String>{
      "en": "Nine-day novena",
      "es": "Novena de nueve días",
      "fr": "Neuvaine de neuf jours",
      "pt": "Novena de nove dias",
      "it": "Novena di nove giorni",
    },
    summary: <String, String>{
      "en": "Nine days of prayer for one intention",
      "es": "Nueve días de oración por una intención",
      "fr": "Neuf jours de prière pour une intention",
      "pt": "Nove dias de oração por uma intenção",
      "it": "Nove giorni di preghiera per un’intenzione",
    },
    intro: <String, String>{
      "en":
          "A novena is nine days of prayer. The Church’s tradition looks back to the days between the Ascension and Pentecost, when Mary and the disciples prayed together and waited for the Holy Spirit. Bring one intention, and offer a short prayer each day. If you miss a day, simply continue where you left off.",
      "es":
          "Una novena son nueve días de oración. La tradición de la Iglesia recuerda los días entre la Ascensión y Pentecostés, cuando María y los discípulos oraban juntos esperando al Espíritu Santo. Trae una intención y ofrece una breve oración cada día. Si dejas pasar un día, continúa donde lo dejaste.",
      "fr":
          "Une neuvaine consiste à prier pendant neuf jours. La tradition de l’Église se souvient des jours entre l’Ascension et la Pentecôte, où Marie et les disciples priaient ensemble en attendant l’Esprit Saint. Présentez une intention et offrez une courte prière chaque jour. Si vous manquez un jour, reprenez simplement là où vous en étiez.",
      "pt":
          "Uma novena são nove dias de oração. A tradição da Igreja recorda os dias entre a Ascensão e o Pentecostes, em que Maria e os discípulos rezavam juntos à espera do Espírito Santo. Traga uma intenção e ofereça uma breve oração em cada dia. Se perder um dia, continue onde ficou.",
      "it":
          "Una novena consiste in nove giorni di preghiera. La tradizione della Chiesa ricorda i giorni tra l’Ascensione e la Pentecoste, quando Maria e i discepoli pregavano insieme in attesa dello Spirito Santo. Porta una sola intenzione e offri una breve preghiera ogni giorno. Se salti un giorno, riprendi semplicemente da dove eri rimasto.",
    },
    completion: <String, String>{
      "en":
          "You have completed your novena. Keep your intention in God’s hands, and carry this habit of prayer into the days ahead.",
      "es":
          "Has completado tu novena. Deja tu intención en las manos de Dios y lleva esta costumbre de rezar a los días que vienen.",
      "fr":
          "Votre neuvaine est terminée. Laissez votre intention entre les mains de Dieu et gardez cette habitude de prière dans les jours à venir.",
      "pt":
          "Concluiu a sua novena. Deixe a sua intenção nas mãos de Deus e leve este hábito de oração para os próximos dias.",
      "it":
          "Hai concluso la tua novena. Lascia la tua intenzione nelle mani di Dio e porta questa abitudine alla preghiera nei prossimi giorni.",
    },
    optionPrompt: <String, String>{
      "en": "What would you like to pray for?",
      "es": "¿Cuál es tu intención de oración?",
      "fr": "Pour quelle intention voulez-vous prier ?",
      "pt": "Por que intenção deseja rezar?",
      "it": "Per quale intenzione vuoi pregare?",
    },
    source: JourneySource(
      reference: <String, String>{
        "en": "Catechism of the Catholic Church 965",
        "es": "Catecismo de la Iglesia Católica 965",
        "fr": "Catéchisme de l’Église catholique 965",
        "pt": "Catecismo da Igreja Católica 965",
        "it": "Catechismo della Chiesa Cattolica 965",
      },
      url: "https://www.vatican.va/archive/ENG0015/__P2C.HTM",
    ),
    reminderBase: 9900,
    reminderCapacity: 20,
    allowCustomOption: true,
    options: <JourneyOption>[
      JourneyOption(
        id: "family",
        label: <String, String>{
          "en": "Family",
          "es": "Familia",
          "fr": "Famille",
          "pt": "Família",
          "it": "Famiglia",
        },
        prayer: <String, String>{
          "en":
              "Bless my family. Fill our home with patience, forgiveness and love.",
          "es":
              "Bendice a mi familia. Llena nuestro hogar de paciencia, perdón y amor.",
          "fr":
              "Bénis ma famille. Remplis notre foyer de patience, de pardon et d’amour.",
          "pt":
              "Abençoa a minha família. Enche a nossa casa de paciência, perdão e amor.",
          "it":
              "Benedici la mia famiglia. Riempi la nostra casa di pazienza, perdono e amore.",
        },
      ),
      JourneyOption(
        id: "health",
        label: <String, String>{
          "en": "Health",
          "es": "Salud",
          "fr": "Santé",
          "pt": "Saúde",
          "it": "Salute",
        },
        prayer: <String, String>{
          "en":
              "Bring healing and strength to those who are ill, and comfort to everyone caring for them.",
          "es":
              "Da sanación y fuerza a quienes están enfermos, y consuelo a quienes los cuidan.",
          "fr":
              "Apporte guérison et force aux personnes malades, et réconfort à tous ceux qui prennent soin d’elles.",
          "pt":
              "Dá cura e força a quem está doente e consolo a todos os que cuidam dessas pessoas.",
          "it":
              "Dona guarigione e forza a chi è malato e conforto a tutti coloro che se ne prendono cura.",
        },
      ),
      JourneyOption(
        id: "guidance",
        label: <String, String>{
          "en": "Guidance",
          "es": "Guía",
          "fr": "Discernement",
          "pt": "Orientação",
          "it": "Guida",
        },
        prayer: <String, String>{
          "en":
              "Show me the next step, and give me the courage to follow your will.",
          "es":
              "Muéstrame el próximo paso y dame el valor para seguir tu voluntad.",
          "fr":
              "Montre-moi le prochain pas et donne-moi le courage de suivre ta volonté.",
          "pt":
              "Mostra-me o próximo passo e dá-me coragem para seguir a tua vontade.",
          "it":
              "Mostrami il prossimo passo e dammi il coraggio di seguire la tua volontà.",
        },
      ),
      JourneyOption(
        id: "died",
        label: <String, String>{
          "en": "A loved one who has died",
          "es": "Un ser querido que ha fallecido",
          "fr": "Un proche disparu",
          "pt": "Um ente querido que faleceu",
          "it": "Una persona cara defunta",
        },
        prayer: <String, String>{
          "en":
              "Receive into your mercy the loved one for whom I pray, grant them eternal rest, and comfort those who mourn.",
          "es":
              "Recibe en tu misericordia al ser querido por quien rezo, concédele el descanso eterno y consuela a quienes lloran su muerte.",
          "fr":
              "Accueille dans ta miséricorde le proche pour qui je prie, donne-lui le repos éternel et console ceux qui sont dans le deuil.",
          "pt":
              "Recebe na tua misericórdia o ente querido por quem rezo, concede-lhe o descanso eterno e consola os que estão de luto.",
          "it":
              "Accogli nella tua misericordia la persona cara per cui prego, donale il riposo eterno e consola chi è nel dolore.",
        },
      ),
      JourneyOption(
        id: "work",
        label: <String, String>{
          "en": "Work",
          "es": "Trabajo",
          "fr": "Travail",
          "pt": "Trabalho",
          "it": "Lavoro",
        },
        prayer: <String, String>{
          "en":
              "Bless my work and the people I work with. Help me to serve with honesty and kindness.",
          "es":
              "Bendice mi trabajo y a las personas con las que trabajo. Ayúdame a servir con honradez y bondad.",
          "fr":
              "Bénis mon travail et les personnes avec qui je travaille. Aide-moi à servir avec honnêteté et bonté.",
          "pt":
              "Abençoa o meu trabalho e as pessoas com quem trabalho. Ajuda-me a servir com honestidade e bondade.",
          "it":
              "Benedici il mio lavoro e le persone con cui lavoro. Aiutami a servire con onestà e gentilezza.",
        },
      ),
    ],
    days: <JourneyDay>[
      JourneyDay(
        title: <String, String>{
          "en": "Coming to God",
          "es": "Acercarse a Dios",
          "fr": "Venir à Dieu",
          "pt": "Ir ao encontro de Deus",
          "it": "Andare incontro a Dio",
        },
        prayer: <String, String>{
          "en":
              "Father, you were already calling me before I came to you. Here I am, as I am today. Quiet my heart, and help me to place before you what I am carrying.",
          "es":
              "Padre, ya me llamabas antes de que yo viniera a ti. Aquí estoy, tal como soy hoy. Aquieta mi corazón y ayúdame a poner ante ti lo que llevo dentro.",
          "fr":
              "Père, tu m’appelais déjà avant que je vienne à toi. Me voici devant toi, comme je suis aujourd’hui. Apaise mon cœur et aide-moi à déposer devant toi ce que je porte.",
          "pt":
              "Pai, já me chamavas antes de eu vir até ti. Aqui estou, tal como sou hoje. Acalma o meu coração e ajuda-me a colocar diante de ti aquilo que trago comigo.",
          "it":
              "Padre, mi chiamavi già prima che io venissi a te. Eccomi, come sono oggi. Rendi quieto il mio cuore e aiutami a deporre davanti a te ciò che porto con me.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 2567",
            "es": "Catecismo de la Iglesia Católica 2567",
            "fr": "Catéchisme de l’Église catholique 2567",
            "pt": "Catecismo da Igreja Católica 2567",
            "it": "Catechismo della Chiesa Cattolica 2567",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P90.HTM",
        ),
      ),
      JourneyDay(
        title: <String, String>{
          "en": "With Mary and the disciples",
          "es": "Con María y los discípulos",
          "fr": "Avec Marie et les disciples",
          "pt": "Com Maria e os discípulos",
          "it": "Con Maria e i discepoli",
        },
        prayer: <String, String>{
          "en":
              "Holy Spirit, Mary and the first disciples waited for you in prayer. I join my prayer to theirs. Come into my heart, and teach me to pray when I cannot find the words.",
          "es":
              "Espíritu Santo, María y los primeros discípulos te esperaron en oración. Uno mi oración a la suya. Ven a mi corazón y enséñame a rezar cuando no encuentre las palabras.",
          "fr":
              "Esprit Saint, Marie et les premiers disciples t’ont attendu dans la prière. J’unis ma prière à la leur. Viens dans mon cœur et apprends-moi à prier quand les mots me manquent.",
          "pt":
              "Espírito Santo, Maria e os primeiros discípulos esperaram por ti em oração. Uno a minha oração à deles. Vem ao meu coração e ensina-me a rezar quando não encontro palavras.",
          "it":
              "Spirito Santo, Maria e i primi discepoli ti hanno atteso nella preghiera. Unisco la mia preghiera alla loro. Vieni nel mio cuore e insegnami a pregare quando non trovo le parole.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 965",
            "es": "Catecismo de la Iglesia Católica 965",
            "fr": "Catéchisme de l’Église catholique 965",
            "pt": "Catecismo da Igreja Católica 965",
            "it": "Catechismo della Chiesa Cattolica 965",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P2C.HTM",
        ),
      ),
      JourneyDay(
        title: <String, String>{
          "en": "Asking for mercy",
          "es": "Pedir misericordia",
          "fr": "Demander miséricorde",
          "pt": "Pedir misericórdia",
          "it": "Chiedere misericordia",
        },
        prayer: <String, String>{
          "en":
              "Merciful Lord, forgive me for the times I have turned away from you or from others. Free my heart from whatever weighs on it, and help me to forgive as I am forgiven.",
          "es":
              "Señor misericordioso, perdóname por las veces en que me aparté de ti o de los demás. Libera mi corazón de todo lo que me pesa y ayúdame a perdonar como tú me perdonas.",
          "fr":
              "Seigneur miséricordieux, pardonne-moi pour les fois où je me suis détourné de toi ou des autres. Libère mon cœur de tout ce qui pèse sur lui et aide-moi à pardonner, puisque je reçois ton pardon.",
          "pt":
              "Senhor misericordioso, perdoa-me pelas vezes em que me afastei de ti ou dos outros. Liberta o meu coração de tudo o que pesa sobre ele e ajuda-me a perdoar, pois recebo o teu perdão.",
          "it":
              "Signore misericordioso, perdonami per le volte in cui mi sono allontanato da te o dagli altri. Libera il mio cuore da ciò che lo appesantisce e aiutami a perdonare, sapendo di ricevere il tuo perdono.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 2629",
            "es": "Catecismo de la Iglesia Católica 2629",
            "fr": "Catéchisme de l’Église catholique 2629",
            "pt": "Catecismo da Igreja Católica 2629",
            "it": "Catechismo della Chiesa Cattolica 2629",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P97.HTM",
        ),
      ),
      JourneyDay(
        title: <String, String>{
          "en": "Listening",
          "es": "Escuchar",
          "fr": "Écouter",
          "pt": "Escutar",
          "it": "Ascoltare",
        },
        prayer: <String, String>{
          "en":
              "Jesus, I have spoken to you; now I want to listen. Open my heart to your word. Show me one small thing I can do today with love, for you and for those around me.",
          "es":
              "Jesús, te he hablado; ahora quiero escuchar. Abre mi corazón a tu palabra. Muéstrame algo pequeño que pueda hacer hoy con amor, por ti y por quienes me rodean.",
          "fr":
              "Jésus, je t’ai parlé ; maintenant je veux écouter. Ouvre mon cœur à ta parole. Montre-moi une petite chose que je peux faire aujourd’hui avec amour, pour toi et pour ceux qui m’entourent.",
          "pt":
              "Jesus, falei contigo; agora quero escutar. Abre o meu coração à tua palavra. Mostra-me uma pequena coisa que eu possa fazer hoje com amor, por ti e por quem me rodeia.",
          "it":
              "Gesù, ti ho parlato; ora voglio ascoltare. Apri il mio cuore alla tua parola. Mostrami una piccola cosa che posso fare oggi con amore, per te e per chi mi sta vicino.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 2653",
            "es": "Catecismo de la Iglesia Católica 2653",
            "fr": "Catéchisme de l’Église catholique 2653",
            "pt": "Catecismo da Igreja Católica 2653",
            "it": "Catechismo della Chiesa Cattolica 2653",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P9D.HTM",
        ),
      ),
      JourneyDay(
        title: <String, String>{
          "en": "Praying for others",
          "es": "Rezar por los demás",
          "fr": "Prier pour les autres",
          "pt": "Rezar pelos outros",
          "it": "Pregare per gli altri",
        },
        prayer: <String, String>{
          "en":
              "Lord Jesus, you never stop praying for us. Today I remember everyone who is waiting, suffering or feeling alone. With Mary and all the saints, I entrust them to your care.",
          "es":
              "Señor Jesús, nunca dejas de orar por nosotros. Hoy recuerdo a todos los que esperan, sufren o se sienten solos. Con María y todos los santos, los confío a tu cuidado.",
          "fr":
              "Seigneur Jésus, tu ne cesses jamais de prier pour nous. Aujourd’hui, je pense à tous ceux qui attendent, qui souffrent ou qui se sentent seuls. Avec Marie et tous les saints, je les confie à ton amour.",
          "pt":
              "Senhor Jesus, nunca deixas de interceder por nós. Hoje lembro-me de todos os que esperam, sofrem ou se sentem sós. Com Maria e todos os santos, confio-os ao teu cuidado.",
          "it":
              "Signore Gesù, non smetti mai di pregare per noi. Oggi ricordo tutti coloro che aspettano, soffrono o si sentono soli. Con Maria e tutti i santi, li affido alle tue cure.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 2634",
            "es": "Catecismo de la Iglesia Católica 2634",
            "fr": "Catéchisme de l’Église catholique 2634",
            "pt": "Catecismo da Igreja Católica 2634",
            "it": "Catechismo della Chiesa Cattolica 2634",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P98.HTM",
        ),
      ),
      JourneyDay(
        title: <String, String>{
          "en": "Persevering",
          "es": "Perseverar",
          "fr": "Persévérer",
          "pt": "Perseverar",
          "it": "Perseverare",
        },
        prayer: <String, String>{
          "en":
              "Faithful God, some days my prayer feels distracted or dry. Thank you for welcoming me back each time. Give me patience to keep returning to you, one day at a time.",
          "es":
              "Dios fiel, hay días en que mi oración se distrae o se siente árida. Gracias por recibirme cada vez que vuelvo. Dame paciencia para seguir volviendo a ti, día a día.",
          "fr":
              "Dieu fidèle, certains jours ma prière est distraite ou aride. Merci de m’accueillir chaque fois que je reviens. Donne-moi la patience de revenir vers toi, un jour après l’autre.",
          "pt":
              "Deus fiel, há dias em que a minha oração é distraída ou árida. Recebe a minha gratidão por me acolheres sempre que volto. Dá-me paciência para continuar a voltar a ti, um dia de cada vez.",
          "it":
              "Dio fedele, ci sono giorni in cui la mia preghiera è distratta o arida. Grazie perché mi accogli ogni volta che torno. Dammi la pazienza di continuare a tornare a te, un giorno alla volta.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 2729",
            "es": "Catecismo de la Iglesia Católica 2729",
            "fr": "Catéchisme de l’Église catholique 2729",
            "pt": "Catecismo da Igreja Católica 2729",
            "it": "Catechismo della Chiesa Cattolica 2729",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P9Q.HTM",
        ),
      ),
      JourneyDay(
        title: <String, String>{
          "en": "Trusting",
          "es": "Confiar",
          "fr": "Faire confiance",
          "pt": "Confiar",
          "it": "Fidarsi",
        },
        prayer: <String, String>{
          "en":
              "Father, I do not know how this will unfold, but I trust your love. Unite my prayer to the prayer of Jesus. Help me to say with him that I want your will, and give me peace while I wait.",
          "es":
              "Padre, no sé cómo se resolverá esto, pero confío en tu amor. Une mi oración a la de Jesús. Ayúdame a decir con él que quiero tu voluntad, y dame paz mientras espero.",
          "fr":
              "Père, je ne sais pas comment cela va se dérouler, mais j’ai confiance en ton amour. Unis ma prière à celle de Jésus. Aide-moi à dire avec lui que je veux ta volonté, et donne-moi la paix pendant que j’attends.",
          "pt":
              "Pai, não sei como isto vai decorrer, mas confio no teu amor. Une a minha oração à de Jesus. Ajuda-me a dizer com ele que quero a tua vontade e dá-me paz enquanto espero.",
          "it":
              "Padre, non so come andranno le cose, ma confido nel tuo amore. Unisci la mia preghiera a quella di Gesù. Aiutami a dire con lui che voglio la tua volontà e dammi pace mentre aspetto.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 2734",
            "es": "Catecismo de la Iglesia Católica 2734",
            "fr": "Catéchisme de l’Église catholique 2734",
            "pt": "Catecismo da Igreja Católica 2734",
            "it": "Catechismo della Chiesa Cattolica 2734",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P9R.HTM",
        ),
      ),
      JourneyDay(
        title: <String, String>{
          "en": "Hoping",
          "es": "Esperar",
          "fr": "Espérer",
          "pt": "Ter esperança",
          "it": "Sperare",
        },
        prayer: <String, String>{
          "en":
              "God of hope, even in sorrow you remain close. Fill me with hope in the risen Christ, for myself and for all whom I love. Let that hope reach someone through a kind word or deed today.",
          "es":
              "Dios de la esperanza, aun en la tristeza permaneces cerca. Lléname de esperanza en Cristo resucitado, para mí y para todos los que amo. Que esa esperanza llegue hoy a alguien mediante una palabra o una obra de bondad.",
          "fr":
              "Dieu de l’espérance, même dans la tristesse tu restes proche. Remplis-moi d’espérance dans le Christ ressuscité, pour moi et pour tous ceux que j’aime. Que cette espérance atteigne aujourd’hui quelqu’un par une parole ou un geste de bonté.",
          "pt":
              "Deus da esperança, mesmo na tristeza continuas perto. Enche-me de esperança em Cristo ressuscitado, para mim e para todos os que amo. Faz com que essa esperança chegue hoje a alguém através de uma palavra ou de um gesto de bondade.",
          "it":
              "Dio della speranza, anche nella tristezza rimani vicino. Riempimi di speranza in Cristo risorto, per me e per tutti coloro che amo. Fa’ che questa speranza raggiunga oggi qualcuno attraverso una parola o un gesto di bontà.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 2738",
            "es": "Catecismo de la Iglesia Católica 2738",
            "fr": "Catéchisme de l’Église catholique 2738",
            "pt": "Catecismo da Igreja Católica 2738",
            "it": "Catechismo della Chiesa Cattolica 2738",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P9R.HTM",
        ),
      ),
      JourneyDay(
        title: <String, String>{
          "en": "Giving thanks",
          "es": "Dar gracias",
          "fr": "Rendre grâce",
          "pt": "Dar graças",
          "it": "Rendere grazie",
        },
        prayer: <String, String>{
          "en":
              "Father, Son and Holy Spirit, thank you for these days of prayer and for every gift, seen and unseen. I leave my intention in your hands. Stay with me, and help me to keep praying each day. Amen.",
          "es":
              "Padre, Hijo y Espíritu Santo, gracias por estos días de oración y por cada don, visible e invisible. Dejo mi intención en tus manos. Quédate conmigo y ayúdame a seguir rezando cada día. Amén.",
          "fr":
              "Père, Fils et Saint-Esprit, merci pour ces jours de prière et pour chaque don, visible ou invisible. Je laisse mon intention entre tes mains. Reste avec moi et aide-moi à continuer de prier chaque jour. Amen.",
          "pt":
              "Pai, Filho e Espírito Santo, obrigado por estes dias de oração e por cada dom, visível e invisível. Deixo a minha intenção nas tuas mãos. Fica comigo e ajuda-me a continuar a rezar todos os dias. Ámen.",
          "it":
              "Padre, Figlio e Spirito Santo, grazie per questi giorni di preghiera e per ogni dono, visibile e invisibile. Lascio la mia intenzione nelle tue mani. Rimani con me e aiutami a continuare a pregare ogni giorno. Amen.",
        },
        source: JourneySource(
          reference: <String, String>{
            "en": "Catechism of the Catholic Church 2638",
            "es": "Catecismo de la Iglesia Católica 2638",
            "fr": "Catéchisme de l’Église catholique 2638",
            "pt": "Catecismo da Igreja Católica 2638",
            "it": "Catechismo della Chiesa Cattolica 2638",
          },
          url: "https://www.vatican.va/archive/ENG0015/__P99.HTM",
        ),
      ),
    ],
  );
}
