import 'ui_copy.dart';

/// 1.2.5: strings for the first-open 7-day free trial, the day-5 reminder,
/// the trial-ended unlock screen and the Settings trial line. Every key ships
/// in all five app languages. {0} is a price from the App Store or a count
/// worked out in the app; prices are never typed in.
class STrial {
  const STrial._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    String s =
        stringsTrial[UiCopy.code]?[key] ?? stringsTrial['en']![key] ?? key;
    for (int i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }

  /// The same text in a given language (used when a notification is
  /// scheduled, so it follows the app language).
  static String inLanguage(String code, String key) =>
      stringsTrial[code]?[key] ?? stringsTrial['en']![key] ?? key;
}

const Map<String, Map<String, String>>
stringsTrial = <String, Map<String, String>>{
  'en': <String, String>{
    'welcome': 'Welcome to Catholic Prayer Life',
    'title': 'Try everything free for 7 days',
    'b_prayers': 'All {0} prayers in the book',
    'b_novenas': '{0} novenas, all nine days',
    'b_novenasPlain': 'Novenas, all nine days',
    'b_saints': 'Lives and prayers of {0} saints',
    'b_saintsPlain': 'Lives and prayers of the saints',
    'b_pwm': 'All 30 days of Pray with Me',
    'b_intentions': 'Unlimited intentions and candles',
    'b_keep': 'Favourites, notes and a prayer journal',
    'planTitle': '7 days free, everything unlocked',
    'planLine': 'Nothing to pay today',
    'planAfter':
        'Then keep the free version, or unlock everything once for {0}.',
    'planAfterNoPrice':
        'Then keep the free version, or unlock everything with a lifetime purchase or a monthly subscription.',
    'cta': 'Start 7-Day Free Trial',
    'ctaBusy': 'Contacting the App Store…',
    'free': 'Continue with Free',
    'smallLocks':
        'After 7 days the free version stays. These lock again: the rest of the prayers, novenas and saints’ pages, Pray with Me days 4 to 30, favourites, notes, the journal and extra intentions.',
    'smallFree':
        'The trial is free and nothing is charged. After that, you can choose the lifetime purchase for {0} or an optional monthly subscription.',
    'smallFreeNoPrice':
        'The trial is free and nothing is charged. After that, you can choose an optional lifetime purchase or monthly subscription.',
    'terms': 'Terms',
    'privacy': 'Privacy',
    'remindTitle': 'A reminder before it ends?',
    'remindBody':
        'We can send one notification on day 5, two days before your free trial ends. Nothing is charged.',
    'remindYes': 'Remind me',
    'remindNo': 'No thanks',
    'notifTitle': 'Catholic Prayer Life',
    'notifBody': 'Your free trial of Catholic Prayer Life ends in 2 days.',
    'endTitle': 'Your 7-day free trial has ended',
    'endBody':
        'Catholic Prayer Life is back to the free version. Unlock everything with one purchase, yours for good.',
    'endBuy': 'Unlock everything · {0} once',
    'endBuyNoPrice': 'Unlock everything',
    'endSmall':
        'Optional lifetime purchase for {0}, charged to your Apple Account. This purchase does not renew. Your free trial cost nothing.',
    'endFree': 'Continue with Free',
    'left': 'Free trial: {0} days left',
    'left1': 'Free trial: 1 day left',
    'trialLabel': 'Free trial',
  },
  'es': <String, String>{
    'welcome': 'Te damos la bienvenida a Catholic Prayer Life',
    'title': 'Prueba todo gratis durante 7 días',
    'b_prayers': 'Las {0} oraciones del libro',
    'b_novenas': '{0} novenas, los nueve días',
    'b_novenasPlain': 'Novenas, los nueve días',
    'b_saints': 'Vida y oraciones de {0} santos',
    'b_saintsPlain': 'Vida y oraciones de los santos',
    'b_pwm': 'Los 30 días de Reza conmigo',
    'b_intentions': 'Intenciones y velas ilimitadas',
    'b_keep': 'Favoritas, notas y diario de oración',
    'planTitle': '7 días gratis, todo desbloqueado',
    'planLine': 'Hoy no pagas nada',
    'planAfter':
        'Después, sigue con la versión gratuita o desbloquea todo una sola vez por {0}.',
    'planAfterNoPrice':
        'Después, sigue con la versión gratuita o desbloquea todo con una compra de por vida o una suscripción mensual.',
    'cta': 'Empezar prueba gratuita de 7 días',
    'ctaBusy': 'Conectando con la App Store…',
    'free': 'Continuar con la versión gratuita',
    'smallLocks':
        'Pasados los 7 días, la versión gratuita sigue contigo. Se vuelven a bloquear: el resto de las oraciones, las novenas y las páginas de santos, los días 4 a 30 de Reza conmigo, las favoritas, las notas, el diario y las intenciones adicionales.',
    'smallFree':
        'La prueba es gratuita y no se cobra nada. Después, puedes elegir la compra de por vida por {0} o una suscripción mensual opcional.',
    'smallFreeNoPrice':
        'La prueba es gratuita y no se cobra nada. Después, puedes elegir una compra de por vida o una suscripción mensual, ambas opcionales.',
    'terms': 'Términos',
    'privacy': 'Privacidad',
    'remindTitle': '¿Un aviso antes de que termine?',
    'remindBody':
        'Podemos enviarte una notificación el día 5, dos días antes de que termine tu prueba gratuita. No se cobra nada.',
    'remindYes': 'Avisarme',
    'remindNo': 'No, gracias',
    'notifTitle': 'Catholic Prayer Life',
    'notifBody':
        'Tu prueba gratuita de Catholic Prayer Life termina en 2 días.',
    'endTitle': 'Tu prueba gratuita de 7 días ha terminado',
    'endBody':
        'Catholic Prayer Life vuelve a la versión gratuita. Desbloquea todo con una sola compra, tuyo para siempre.',
    'endBuy': 'Desbloquear todo · {0}, una sola vez',
    'endBuyNoPrice': 'Desbloquear todo',
    'endSmall':
        'Compra opcional de por vida por {0}, cargada a tu cuenta de Apple. Esta compra no se renueva. Tu prueba gratuita no costó nada.',
    'endFree': 'Continuar con la versión gratuita',
    'left': 'Prueba gratuita: quedan {0} días',
    'left1': 'Prueba gratuita: queda 1 día',
    'trialLabel': 'Prueba gratuita',
  },
  'fr': <String, String>{
    'welcome': 'Bienvenue dans Catholic Prayer Life',
    'title': 'Essayez tout gratuitement pendant 7 jours',
    'b_prayers': 'Les {0} prières du livre',
    'b_novenas': '{0} neuvaines, les neuf jours',
    'b_novenasPlain': 'Neuvaines, les neuf jours',
    'b_saints': 'Vie et prières de {0} saints',
    'b_saintsPlain': 'Vie et prières des saints',
    'b_pwm': 'Les 30 jours de Prier avec moi',
    'b_intentions': 'Intentions et bougies illimitées',
    'b_keep': 'Favoris, notes et journal de prière',
    'planTitle': '7 jours gratuits, tout est débloqué',
    'planLine': 'Rien à payer aujourd’hui',
    'planAfter':
        'Ensuite, gardez la version gratuite ou débloquez tout une seule fois pour {0}.',
    'planAfterNoPrice':
        'Ensuite, gardez la version gratuite ou débloquez tout avec un achat à vie ou un abonnement mensuel.',
    'cta': 'Commencer l’essai gratuit de 7 jours',
    'ctaBusy': 'Connexion à l’App Store…',
    'free': 'Continuer avec la version gratuite',
    'smallLocks':
        'Après 7 jours, la version gratuite reste. Ces éléments sont de nouveau verrouillés : le reste des prières, les neuvaines et les pages des saints, les jours 4 à 30 de Prier avec moi, les favoris, les notes, le journal et les intentions supplémentaires.',
    'smallFree':
        'L’essai est gratuit et rien n’est débité. Ensuite, vous pouvez choisir l’achat à vie pour {0} ou un abonnement mensuel facultatif.',
    'smallFreeNoPrice':
        'L’essai est gratuit et rien n’est débité. Ensuite, vous pouvez choisir un achat à vie ou un abonnement mensuel, tous deux facultatifs.',
    'terms': 'Conditions',
    'privacy': 'Confidentialité',
    'remindTitle': 'Un rappel avant la fin ?',
    'remindBody':
        'Nous pouvons vous envoyer une notification le jour 5, deux jours avant la fin de votre essai gratuit. Rien n’est débité.',
    'remindYes': 'Me le rappeler',
    'remindNo': 'Non merci',
    'notifTitle': 'Catholic Prayer Life',
    'notifBody':
        'Votre essai gratuit de Catholic Prayer Life se termine dans 2 jours.',
    'endTitle': 'Votre essai gratuit de 7 jours est terminé',
    'endBody':
        'Catholic Prayer Life revient à la version gratuite. Débloquez tout avec un seul achat, à vous pour toujours.',
    'endBuy': 'Tout débloquer · {0}, une seule fois',
    'endBuyNoPrice': 'Tout débloquer',
    'endSmall':
        'Achat à vie facultatif pour {0}, débité sur votre compte Apple. Cet achat ne se renouvelle pas. Votre essai gratuit n’a rien coûté.',
    'endFree': 'Continuer avec la version gratuite',
    'left': 'Essai gratuit : {0} jours restants',
    'left1': 'Essai gratuit : 1 jour restant',
    'trialLabel': 'Essai gratuit',
  },
  'pt': <String, String>{
    'welcome': 'Bem-vindo ao Catholic Prayer Life',
    'title': 'Experimente tudo grátis por 7 dias',
    'b_prayers': 'As {0} orações do livro',
    'b_novenas': '{0} novenas, os nove dias',
    'b_novenasPlain': 'Novenas, os nove dias',
    'b_saints': 'Vida e orações de {0} santos',
    'b_saintsPlain': 'Vida e orações dos santos',
    'b_pwm': 'Os 30 dias de Reze comigo',
    'b_intentions': 'Intenções e velas ilimitadas',
    'b_keep': 'Favoritas, notas e diário de oração',
    'planTitle': '7 dias grátis, tudo desbloqueado',
    'planLine': 'Nada a pagar hoje',
    'planAfter':
        'Depois, continue com a versão gratuita ou desbloqueie tudo uma única vez por {0}.',
    'planAfterNoPrice':
        'Depois, continue com a versão gratuita ou desbloqueie tudo com uma compra vitalícia ou uma subscrição mensal.',
    'cta': 'Começar teste grátis de 7 dias',
    'ctaBusy': 'Conectando à App Store…',
    'free': 'Continuar com a versão gratuita',
    'smallLocks':
        'Depois de 7 dias, a versão gratuita continua. Voltam a ficar bloqueados: o resto das orações, as novenas e as páginas dos santos, os dias 4 a 30 do Reze comigo, as favoritas, as notas, o diário e as intenções adicionais.',
    'smallFree':
        'O período experimental é gratuito e nada é cobrado. Depois, pode escolher a compra vitalícia por {0} ou uma subscrição mensal opcional.',
    'smallFreeNoPrice':
        'O período experimental é gratuito e nada é cobrado. Depois, pode escolher uma compra vitalícia ou uma subscrição mensal, ambas opcionais.',
    'terms': 'Termos',
    'privacy': 'Privacidade',
    'remindTitle': 'Um lembrete antes de terminar?',
    'remindBody':
        'Podemos enviar uma notificação no dia 5, dois dias antes de o seu teste grátis terminar. Nada é cobrado.',
    'remindYes': 'Lembrar-me',
    'remindNo': 'Não, obrigado',
    'notifTitle': 'Catholic Prayer Life',
    'notifBody': 'Seu teste grátis do Catholic Prayer Life termina em 2 dias.',
    'endTitle': 'Seu teste grátis de 7 dias terminou',
    'endBody':
        'O Catholic Prayer Life voltou à versão gratuita. Desbloqueie tudo com uma única compra, sua para sempre.',
    'endBuy': 'Desbloquear tudo · {0}, uma única vez',
    'endBuyNoPrice': 'Desbloquear tudo',
    'endSmall':
        'Compra vitalícia opcional por {0}, cobrada na sua conta Apple. Esta compra não se renova. O seu período experimental não custou nada.',
    'endFree': 'Continuar com a versão gratuita',
    'left': 'Teste grátis: faltam {0} dias',
    'left1': 'Teste grátis: falta 1 dia',
    'trialLabel': 'Teste grátis',
  },
  'it': <String, String>{
    'welcome': 'Benvenuto in Catholic Prayer Life',
    'title': 'Prova tutto gratis per 7 giorni',
    'b_prayers': 'Tutte le {0} preghiere del libro',
    'b_novenas': '{0} novene, tutti i nove giorni',
    'b_novenasPlain': 'Novene, tutti i nove giorni',
    'b_saints': 'Vita e preghiere di {0} santi',
    'b_saintsPlain': 'Vita e preghiere dei santi',
    'b_pwm': 'Tutti i 30 giorni di Prega con me',
    'b_intentions': 'Intenzioni e candele illimitate',
    'b_keep': 'Preferiti, note e diario di preghiera',
    'planTitle': '7 giorni gratis, tutto sbloccato',
    'planLine': 'Oggi non paghi nulla',
    'planAfter':
        'Poi continua con la versione gratuita oppure sblocca tutto una volta sola per {0}.',
    'planAfterNoPrice':
        'Poi continua con la versione gratuita oppure sblocca tutto con un acquisto a vita o un abbonamento mensile.',
    'cta': 'Inizia la prova gratuita di 7 giorni',
    'ctaBusy': 'Connessione all’App Store…',
    'free': 'Continua con la versione gratuita',
    'smallLocks':
        'Dopo 7 giorni resta la versione gratuita. Si bloccano di nuovo: il resto delle preghiere, le novene e le pagine dei santi, i giorni da 4 a 30 di Prega con me, i preferiti, le note, il diario e le intenzioni aggiuntive.',
    'smallFree':
        'La prova è gratuita e non viene addebitato nulla. In seguito puoi scegliere l’acquisto a vita a {0} o un abbonamento mensile facoltativo.',
    'smallFreeNoPrice':
        'La prova è gratuita e non viene addebitato nulla. In seguito puoi scegliere un acquisto a vita o un abbonamento mensile, entrambi facoltativi.',
    'terms': 'Termini',
    'privacy': 'Privacy',
    'remindTitle': 'Un promemoria prima della fine?',
    'remindBody':
        'Possiamo inviarti una notifica il giorno 5, due giorni prima della fine della prova gratuita. Non viene addebitato nulla.',
    'remindYes': 'Ricordamelo',
    'remindNo': 'No, grazie',
    'notifTitle': 'Catholic Prayer Life',
    'notifBody':
        'La tua prova gratuita di Catholic Prayer Life termina tra 2 giorni.',
    'endTitle': 'La tua prova gratuita di 7 giorni è terminata',
    'endBody':
        'Catholic Prayer Life è tornata alla versione gratuita. Sblocca tutto con un solo acquisto, tuo per sempre.',
    'endBuy': 'Sblocca tutto · {0}, una volta sola',
    'endBuyNoPrice': 'Sblocca tutto',
    'endSmall':
        'Acquisto a vita facoltativo a {0}, addebitato sul tuo account Apple. Questo acquisto non si rinnova. La prova gratuita non è costata nulla.',
    'endFree': 'Continua con la versione gratuita',
    'left': 'Prova gratuita: restano {0} giorni',
    'left1': 'Prova gratuita: resta 1 giorno',
    'trialLabel': 'Prova gratuita',
  },
};
