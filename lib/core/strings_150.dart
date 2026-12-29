import 'ui_copy.dart';

class S150 {
  const S150._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    String s = table[UiCopy.code]?[key] ?? table['en']![key]!;
    for (int i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }

  static const Map<String, Map<String, String>>
  table = <String, Map<String, String>>{
    'en': <String, String>{
      'reminder': 'Daily reminder',
      'reminderTime': 'Every day at {0}',
      'complete': 'Prayer Life Complete',
      'reminderLock':
          'Set a daily reminder for any intention with Prayer Life Complete.',
      'historyLock':
          'See your answered prayers with their dates in Prayer Life Complete.',
      'chooseTime': 'Choose a time',
      'removeReminder': 'Turn off reminder',
      'answered': 'Answered',
      'answeredDate': 'When was this prayer answered?',
      'changeAnswered': 'Change answered date',
      'denied':
          'Notifications are turned off. You can allow them in your device settings.',
      'masterOff':
          'All reminders are turned off. Turn them on in Settings to receive this one.',
      'paused':
          'Reminders are paused at the moment. You can change this in Settings.',
      'daysTitle': 'Days prayed recently',
      'daysOne': '1 day prayed',
      'daysMany': '{0} days prayed',
      'daysEmpty': 'Every prayer is welcome. Begin whenever you are ready.',
      'daysGrace':
          'An occasional day off is part of life. Your recent days prayed are still here.',
      'daysNote':
          'An occasional day off does not end this count. God is always waiting for you.',
      'daysReturn': 'Welcome back. A new prayer today is all that matters.',
      'prayedToday': 'You have prayed today.',
      'markPrayed': 'I prayed today',
      'examen': 'Nightly Examen',
      'examenSub': 'A guided moment with God and a bedtime prayer',
      'examenIntro':
          'Follow the way of Saint Ignatius: give thanks, ask for light, look back over your day, ask pardon and prepare for tomorrow. Then end with a bedtime prayer.',
      'begin': 'Begin',
      'next': 'Next',
      'previous': 'Previous',
      'finish': 'Finish',
      'close': 'Close',
      'step': 'Step {0} of {1}',
      'quoteOriginal': 'Catechism quotation, translated here',
      's1': 'Give thanks',
      'b1':
          'Settle into God’s presence. Remember the gifts of this day: people you met, small kindnesses, moments of beauty, and even the hard things that you did not face alone. Thank God for each one.',
      'q1': 'every event and need can become an offering of thanksgiving',
      's2': 'Ask for the Holy Spirit',
      'b2':
          'Ask the Holy Spirit to show you your day as God sees it, with truth and with mercy. Rest quietly for a moment and invite him to guide you.',
      'q2': 'The Holy Spirit is the living water',
      's3': 'Look back over your day',
      'b3':
          'Walk back through the day from morning until now. Notice what you felt and did, and where you grew closer to God or turned away. Take time with whatever stays with you.',
      'q3':
          'prepared for by an examination of conscience made in the light of the Word of God',
      's4': 'Ask for forgiveness',
      'b4':
          'Tell God honestly where you fell short today. Trust in his mercy, and ask for the grace to forgive anyone who has hurt you.',
      'q4': 'with hope in God’s mercy and trust in the help of his grace',
      's5': 'Look towards tomorrow',
      'b5':
          'Think of the day ahead. Choose one small way to respond to God tomorrow, and ask him for the grace to carry it out.',
      'q5': 'Be merciful, even as your Father is merciful',
      's6': 'Bedtime prayer',
      'b6':
          'Lord God, thank you for being with me today. I place in your hands everyone I prayed for, everyone who needs your help, and all that troubles me. Watch over me and those I love tonight, and let me wake ready to serve you. Amen.',
      'q6': 'Some are daily, such as morning and evening prayer',
      'yourIntentions': 'Your intentions',
      'done': 'Rest in God’s peace.',
      'bedtime': 'Bedtime reminder',
      'bedtimeBody': 'A quiet moment with God to close the day.',
      'catechism': 'Catechism of the Catholic Church',
      'quietNote':
          'Your quiet hours may skip or move this reminder. You can change them in Reminders.',
    },
    'es': <String, String>{
      'reminder': 'Recordatorio diario',
      'reminderTime': 'Todos los días a las {0}',
      'complete': 'Prayer Life Complete',
      'reminderLock':
          'Configura un recordatorio diario para cualquier intención con Prayer Life Complete.',
      'historyLock':
          'Consulta tus oraciones respondidas y sus fechas con Prayer Life Complete.',
      'chooseTime': 'Elegir una hora',
      'removeReminder': 'Desactivar el recordatorio',
      'answered': 'Respondida',
      'answeredDate': '¿Cuándo fue respondida esta oración?',
      'changeAnswered': 'Cambiar la fecha de la respuesta',
      'denied':
          'Las notificaciones están desactivadas. Puedes permitirlas en los ajustes del dispositivo.',
      'masterOff':
          'Todos los recordatorios están desactivados. Actívalos en Ajustes para recibir este.',
      'paused':
          'Los recordatorios están en pausa. Puedes cambiarlo en Ajustes.',
      'daysTitle': 'Días de oración recientes',
      'daysOne': '1 día de oración',
      'daysMany': '{0} días de oración',
      'daysEmpty': 'Toda oración es bienvenida. Empieza cuando quieras.',
      'daysGrace':
          'Un día de descanso forma parte de la vida. Tus días recientes de oración siguen aquí.',
      'daysNote':
          'Un día de descanso no interrumpe este recuento. Dios siempre te espera.',
      'daysReturn':
          'Bienvenido de nuevo. Lo único que importa es una nueva oración hoy.',
      'prayedToday': 'Hoy has orado.',
      'markPrayed': 'Hoy he orado',
      'examen': 'Examen de la noche',
      'examenSub': 'Un momento guiado con Dios y una oración antes de dormir',
      'examenIntro':
          'Sigue el camino de san Ignacio: da gracias, pide luz, repasa tu día, pide perdón y prepárate para mañana. Termina con una oración antes de dormir.',
      'begin': 'Comenzar',
      'next': 'Siguiente',
      'previous': 'Anterior',
      'finish': 'Terminar',
      'close': 'Cerrar',
      'step': 'Paso {0} de {1}',
      'quoteOriginal': 'Cita del Catecismo, traducida aquí',
      's1': 'Da gracias',
      'b1':
          'Recógete en la presencia de Dios. Recuerda los dones de este día: las personas que encontraste, las pequeñas bondades, los momentos de belleza e incluso las dificultades que no afrontaste sin su ayuda. Da gracias a Dios por cada uno.',
      'q1':
          'todo acontecimiento y toda necesidad pueden convertirse en ofrenda de acción de gracias',
      's2': 'Pide luz al Espíritu Santo',
      'b2':
          'Pide al Espíritu Santo que te muestre tu día como Dios lo ve, con verdad y misericordia. Permanece un momento en silencio e invítale a guiarte.',
      'q2': 'El Espíritu Santo es el agua viva',
      's3': 'Repasa tu día',
      'b3':
          'Recorre el día desde la mañana hasta ahora. Fíjate en lo que sentiste e hiciste, y en los momentos en que te acercaste a Dios o te alejaste. Detente en aquello que permanece contigo.',
      'q3':
          'preparado por un examen de conciencia hecho a la luz de la Palabra de Dios',
      's4': 'Pide perdón',
      'b4':
          'Di a Dios con sinceridad en qué faltaste hoy. Confía en su misericordia y pide la gracia de perdonar a quien te haya hecho daño.',
      'q4':
          'con esperanza en la misericordia de Dios y confianza en la ayuda de su gracia',
      's5': 'Mira hacia el mañana',
      'b5':
          'Piensa en el día que viene. Elige una pequeña manera de responder a Dios mañana y pídele la gracia para llevarla a cabo.',
      'q5': 'Sed misericordiosos, como vuestro Padre es misericordioso',
      's6': 'Oración antes de dormir',
      'b6':
          'Señor Dios, gracias por estar conmigo hoy. Pongo en tus manos a todos por quienes he orado, a todos los que necesitan tu ayuda y todo lo que me inquieta. Cuida de mí y de mis seres queridos esta noche, y haz que despierte dispuesto a servirte. Amén.',
      'q6': 'Algunos son diarios, como la oración de la mañana y de la tarde',
      'yourIntentions': 'Tus intenciones',
      'done': 'Descansa en la paz de Dios.',
      'bedtime': 'Recordatorio antes de dormir',
      'bedtimeBody': 'Un momento de silencio con Dios para terminar el día.',
      'catechism': 'Catecismo de la Iglesia Católica',
      'quietNote':
          'Tus horas de silencio pueden omitir o mover este recordatorio. Puedes cambiarlas en Recordatorios.',
    },
    'fr': <String, String>{
      'reminder': 'Rappel quotidien',
      'reminderTime': 'Tous les jours à {0}',
      'complete': 'Prayer Life Complete',
      'reminderLock':
          'Définissez un rappel quotidien pour chaque intention avec Prayer Life Complete.',
      'historyLock':
          'Consultez vos prières exaucées et leurs dates avec Prayer Life Complete.',
      'chooseTime': 'Choisir une heure',
      'removeReminder': 'Désactiver le rappel',
      'answered': 'Exaucée',
      'answeredDate': 'Quand cette prière a-t-elle été exaucée ?',
      'changeAnswered': 'Modifier la date de la réponse',
      'denied':
          'Les notifications sont désactivées. Vous pouvez les autoriser dans les réglages de votre appareil.',
      'masterOff':
          'Tous les rappels sont désactivés. Activez-les dans les réglages pour recevoir celui-ci.',
      'paused':
          'Les rappels sont en pause. Vous pouvez modifier cela dans les réglages.',
      'daysTitle': 'Jours de prière récents',
      'daysOne': '1 jour de prière',
      'daysMany': '{0} jours de prière',
      'daysEmpty':
          'Toute prière est bienvenue. Commencez quand vous le souhaitez.',
      'daysGrace':
          'Une journée de repos fait partie de la vie. Vos jours de prière récents sont toujours là.',
      'daysNote':
          'Une journée de repos n’interrompt pas ce décompte. Dieu vous attend toujours.',
      'daysReturn':
          'Bon retour. Une nouvelle prière aujourd’hui, c’est tout ce qui compte.',
      'prayedToday': 'Vous avez prié aujourd’hui.',
      'markPrayed': 'J’ai prié aujourd’hui',
      'examen': 'Examen du soir',
      'examenSub': 'Un moment guidé avec Dieu et une prière du soir',
      'examenIntro':
          'Suivez la manière de saint Ignace : rendez grâce, demandez la lumière, relisez votre journée, demandez pardon et préparez demain. Terminez par une prière avant de dormir.',
      'begin': 'Commencer',
      'next': 'Suivant',
      'previous': 'Précédent',
      'finish': 'Terminer',
      'close': 'Fermer',
      'step': 'Étape {0} sur {1}',
      'quoteOriginal': 'Citation du Catéchisme, traduite ici',
      's1': 'Rendez grâce',
      'b1':
          'Recueillez-vous en présence de Dieu. Rappelez-vous les dons de cette journée : les personnes rencontrées, les petites attentions, les moments de beauté et même les difficultés que vous n’avez pas traversées sans son aide. Remerciez Dieu pour chacun.',
      'q1':
          'tout événement et tout besoin peuvent devenir une offrande d’action de grâce',
      's2': 'Demandez la lumière de l’Esprit Saint',
      'b2':
          'Demandez à l’Esprit Saint de vous montrer votre journée comme Dieu la voit, avec vérité et miséricorde. Demeurez un instant en silence et invitez-le à vous guider.',
      'q2': 'L’Esprit Saint est l’eau vive',
      's3': 'Relisez votre journée',
      'b3':
          'Parcourez à nouveau la journée depuis ce matin jusqu’à maintenant. Remarquez ce que vous avez ressenti et fait, et les moments où vous vous êtes rapproché de Dieu ou éloigné de lui. Arrêtez-vous sur ce qui vous reste.',
      'q3':
          'préparé par un examen de conscience fait à la lumière de la Parole de Dieu',
      's4': 'Demandez pardon',
      'b4':
          'Dites à Dieu avec sincérité là où vous avez manqué aujourd’hui. Ayez confiance en sa miséricorde et demandez la grâce de pardonner à ceux qui vous ont blessé.',
      'q4':
          'avec l’espérance en la miséricorde de Dieu et la confiance dans l’aide de sa grâce',
      's5': 'Regardez vers demain',
      'b5':
          'Pensez à la journée qui vient. Choisissez une petite manière de répondre à Dieu demain et demandez-lui la grâce de la mettre en œuvre.',
      'q5': 'Soyez miséricordieux, comme votre Père est miséricordieux',
      's6': 'Prière avant de dormir',
      'b6':
          'Seigneur Dieu, merci d’avoir été avec moi aujourd’hui. Je remets entre vos mains tous ceux pour qui j’ai prié, tous ceux qui ont besoin de votre aide et tout ce qui m’inquiète. Veillez cette nuit sur moi et sur ceux que j’aime, et donnez-moi de me réveiller prêt à vous servir. Amen.',
      'q6': 'Certains sont quotidiens, comme la prière du matin et du soir',
      'yourIntentions': 'Vos intentions',
      'done': 'Reposez-vous dans la paix de Dieu.',
      'bedtime': 'Rappel avant de dormir',
      'bedtimeBody': 'Un moment de silence avec Dieu pour terminer la journée.',
      'catechism': 'Catéchisme de l’Église catholique',
      'quietNote':
          'Vos heures de silence peuvent ignorer ou déplacer ce rappel. Vous pouvez les modifier dans les rappels.',
    },
    'pt': <String, String>{
      'reminder': 'Lembrete diário',
      'reminderTime': 'Todos os dias às {0}',
      'complete': 'Prayer Life Complete',
      'reminderLock':
          'Defina um lembrete diário para qualquer intenção com o Prayer Life Complete.',
      'historyLock':
          'Consulte as suas orações atendidas e as respetivas datas com o Prayer Life Complete.',
      'chooseTime': 'Escolher uma hora',
      'removeReminder': 'Desativar o lembrete',
      'answered': 'Atendida',
      'answeredDate': 'Quando foi atendida esta oração?',
      'changeAnswered': 'Alterar a data da resposta',
      'denied':
          'As notificações estão desativadas. Pode permiti-las nas definições do dispositivo.',
      'masterOff':
          'Todos os lembretes estão desativados. Ative-os nas Definições para receber este.',
      'paused':
          'Os lembretes estão em pausa. Pode alterar isto nas Definições.',
      'daysTitle': 'Dias de oração recentes',
      'daysOne': '1 dia de oração',
      'daysMany': '{0} dias de oração',
      'daysEmpty': 'Toda a oração é bem-vinda. Comece quando quiser.',
      'daysGrace':
          'Um dia de descanso faz parte da vida. Os seus dias recentes de oração continuam aqui.',
      'daysNote':
          'Um dia de descanso não interrompe esta contagem. Deus espera sempre por si.',
      'daysReturn': 'Bem-vindo de volta. O que importa é uma nova oração hoje.',
      'prayedToday': 'Já rezou hoje.',
      'markPrayed': 'Rezei hoje',
      'examen': 'Exame da noite',
      'examenSub': 'Um momento guiado com Deus e uma oração antes de dormir',
      'examenIntro':
          'Siga o caminho de Santo Inácio: dê graças, peça luz, reveja o seu dia, peça perdão e prepare o dia de amanhã. Termine com uma oração antes de dormir.',
      'begin': 'Começar',
      'next': 'Seguinte',
      'previous': 'Anterior',
      'finish': 'Terminar',
      'close': 'Fechar',
      'step': 'Passo {0} de {1}',
      'quoteOriginal': 'Citação do Catecismo, traduzida aqui',
      's1': 'Dê graças',
      'b1':
          'Recolha-se na presença de Deus. Lembre-se dos dons deste dia: as pessoas que encontrou, os pequenos gestos de bondade, os momentos de beleza e até as dificuldades que não enfrentou sem a ajuda dele. Agradeça a Deus por cada um.',
      'q1':
          'todo o acontecimento e toda a necessidade podem tornar-se uma oferenda de ação de graças',
      's2': 'Peça a luz do Espírito Santo',
      'b2':
          'Peça ao Espírito Santo que lhe mostre o seu dia como Deus o vê, com verdade e misericórdia. Fique um momento em silêncio e convide-o a guiá-lo.',
      'q2': 'O Espírito Santo é a água viva',
      's3': 'Reveja o seu dia',
      'b3':
          'Percorra novamente o dia desde a manhã até agora. Repare no que sentiu e fez, e nos momentos em que se aproximou de Deus ou se afastou dele. Detenha-se no que permanece consigo.',
      'q3':
          'preparado por um exame de consciência feito à luz da Palavra de Deus',
      's4': 'Peça perdão',
      'b4':
          'Diga a Deus com sinceridade onde falhou hoje. Confie na sua misericórdia e peça a graça de perdoar quem o magoou.',
      'q4':
          'com esperança na misericórdia de Deus e confiança na ajuda da sua graça',
      's5': 'Olhe para o dia de amanhã',
      'b5':
          'Pense no dia que vem. Escolha uma pequena maneira de responder a Deus amanhã e peça-lhe a graça para a pôr em prática.',
      'q5': 'Sede misericordiosos, como o vosso Pai é misericordioso',
      's6': 'Oração antes de dormir',
      'b6':
          'Senhor Deus, obrigado por ter estado comigo hoje. Coloco nas vossas mãos todos aqueles por quem rezei, todos os que precisam da vossa ajuda e tudo o que me preocupa. Vele por mim e por aqueles que amo esta noite, e faça-me acordar disposto a servi-lo. Amém.',
      'q6': 'Alguns são diários, como a oração da manhã e da noite',
      'yourIntentions': 'As suas intenções',
      'done': 'Descanse na paz de Deus.',
      'bedtime': 'Lembrete antes de dormir',
      'bedtimeBody': 'Um momento de silêncio com Deus para terminar o dia.',
      'catechism': 'Catecismo da Igreja Católica',
      'quietNote':
          'As suas horas de silêncio podem omitir ou alterar a hora deste lembrete. Pode alterá-las nos Lembretes.',
    },
    'it': <String, String>{
      'reminder': 'Promemoria quotidiano',
      'reminderTime': 'Ogni giorno alle {0}',
      'complete': 'Prayer Life Complete',
      'reminderLock':
          'Imposta un promemoria quotidiano per ogni intenzione con Prayer Life Complete.',
      'historyLock':
          'Consulta le preghiere esaudite e le relative date con Prayer Life Complete.',
      'chooseTime': 'Scegli un orario',
      'removeReminder': 'Disattiva il promemoria',
      'answered': 'Esaudita',
      'answeredDate': 'Quando è stata esaudita questa preghiera?',
      'changeAnswered': 'Cambia la data della risposta',
      'denied':
          'Le notifiche sono disattivate. Puoi consentirle nelle impostazioni del dispositivo.',
      'masterOff':
          'Tutti i promemoria sono disattivati. Attivali nelle Impostazioni per ricevere questo.',
      'paused':
          'I promemoria sono in pausa. Puoi modificarlo nelle Impostazioni.',
      'daysTitle': 'Giorni di preghiera recenti',
      'daysOne': '1 giorno di preghiera',
      'daysMany': '{0} giorni di preghiera',
      'daysEmpty': 'Ogni preghiera è benvenuta. Inizia quando vuoi.',
      'daysGrace':
          'Un giorno di riposo fa parte della vita. I tuoi giorni recenti di preghiera sono ancora qui.',
      'daysNote':
          'Un giorno di riposo non interrompe questo conteggio. Dio ti aspetta sempre.',
      'daysReturn': 'Bentornato. Ciò che conta è una nuova preghiera oggi.',
      'prayedToday': 'Oggi hai pregato.',
      'markPrayed': 'Oggi ho pregato',
      'examen': 'Esame della sera',
      'examenSub':
          'Un momento guidato con Dio e una preghiera prima di dormire',
      'examenIntro':
          'Segui il modo di sant’Ignazio: ringrazia, chiedi luce, rileggi la tua giornata, chiedi perdono e prepara il domani. Concludi con una preghiera prima di dormire.',
      'begin': 'Inizia',
      'next': 'Avanti',
      'previous': 'Indietro',
      'finish': 'Termina',
      'close': 'Chiudi',
      'step': 'Passo {0} di {1}',
      'quoteOriginal': 'Citazione del Catechismo, tradotta qui',
      's1': 'Rendi grazie',
      'b1':
          'Raccogliti alla presenza di Dio. Ricorda i doni di questa giornata: le persone incontrate, i piccoli gesti di bontà, i momenti di bellezza e anche le difficoltà che non hai affrontato senza il suo aiuto. Ringrazia Dio per ciascuno.',
      'q1':
          'ogni avvenimento e ogni bisogno possono diventare un’offerta di ringraziamento',
      's2': 'Chiedi la luce dello Spirito Santo',
      'b2':
          'Chiedi allo Spirito Santo di mostrarti la tua giornata come la vede Dio, con verità e misericordia. Resta un momento in silenzio e invitalo a guidarti.',
      'q2': 'Lo Spirito Santo è l’acqua viva',
      's3': 'Rileggi la tua giornata',
      'b3':
          'Ripercorri la giornata da questa mattina fino a ora. Nota ciò che hai sentito e fatto, e i momenti in cui ti sei avvicinato a Dio o te ne sei allontanato. Fermati su ciò che ti rimane.',
      'q3':
          'preparato da un esame di coscienza fatto alla luce della Parola di Dio',
      's4': 'Chiedi perdono',
      'b4':
          'Di’ a Dio con sincerità dove oggi sei venuto meno. Confida nella sua misericordia e chiedi la grazia di perdonare chi ti ha ferito.',
      'q4':
          'con la speranza nella misericordia di Dio e la fiducia nell’aiuto della sua grazia',
      's5': 'Guarda a domani',
      'b5':
          'Pensa al giorno che verrà. Scegli un piccolo modo di rispondere a Dio domani e chiedigli la grazia di metterlo in pratica.',
      'q5': 'Siate misericordiosi, come è misericordioso il Padre vostro',
      's6': 'Preghiera prima di dormire',
      'b6':
          'Signore Dio, grazie di essere stato con me oggi. Affido alle tue mani tutti coloro per cui ho pregato, tutti coloro che hanno bisogno del tuo aiuto e tutto ciò che mi preoccupa. Veglia questa notte su di me e su chi amo, e fa’ che mi svegli pronto a servirti. Amen.',
      'q6':
          'Alcuni sono quotidiani, come la preghiera del mattino e della sera',
      'yourIntentions': 'Le tue intenzioni',
      'done': 'Riposa nella pace di Dio.',
      'bedtime': 'Promemoria prima di dormire',
      'bedtimeBody':
          'Un momento di silenzio con Dio per concludere la giornata.',
      'catechism': 'Catechismo della Chiesa Cattolica',
      'quietNote':
          'Le tue ore di silenzio possono saltare o spostare questo promemoria. Puoi modificarle nei Promemoria.',
    },
  };
}
