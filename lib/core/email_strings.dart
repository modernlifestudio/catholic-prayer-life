import 'ui_copy.dart';

class EmailStrings {
  const EmailStrings._();

  static String t(String key) {
    if (key == 'publisher') {
      return '${publishers[UiCopy.code] ?? publishers['en']!}${t('privacy')}';
    }
    return emailStrings[UiCopy.code]?[key] ?? emailStrings['en']![key] ?? key;
  }

  static const Map<String, String> publishers = <String, String>{
    'en':
        'Catholic Prayer Life (the App) is published by Modern Life (we, us, our). This policy explains how the App handles your information. ',
    'es':
        'Catholic Prayer Life (la App) está publicada por Modern Life (nosotros). Esta política explica cómo trata la App tu información. ',
    'fr':
        'Catholic Prayer Life (l’App) est publiée par Modern Life (nous). Cette politique explique comment l’App traite vos informations. ',
    'pt':
        'O Catholic Prayer Life (a App) é publicado pela Modern Life (nós). Esta política explica como a App trata a sua informação. ',
    'it':
        'Catholic Prayer Life (l’App) è pubblicata da Modern Life (noi). Questa informativa spiega come l’App tratta le tue informazioni. ',
  };
}

const Map<String, Map<String, String>>
emailStrings = <String, Map<String, String>>{
  'en': <String, String>{
    'title': 'Email updates',
    'message': 'Get the Sunday prayer email and new prayers from Modern Life.',
    'email': 'Email address',
    'subscribe': 'Subscribe',
    'notNow': 'Not now',
    'invalid': 'Enter a valid email address.',
    'subscribed': 'You’re signed up for email updates.',
    'done': 'Done',
    'privacy':
        'The only personal information collected through the App is your email address, and only if you choose to subscribe to email updates. We do not sell your personal information.',
    'privacyDetail':
        'Optional email updates: when you subscribe, your email address is sent to Substack and used by Modern Life to send you the Sunday prayer email, new prayers and updates. The App itself only stores whether you subscribed. You can unsubscribe using the link in any email, or contact us to ask for your email address to be accessed or deleted.',
    'rights':
        'You can delete at any time everything the App stores by removing items within the App or deleting the App from your device. If you have a privacy question or request, including access to or deletion of an email address used for email updates, contact us using the details below.',
    'offer': "Email updates (optional)",
    'consent':
        "Subscribe opens Substack to finish signing up. Unsubscribe at any time.",
    'sending': "Opening…",
    'success':
        "Finish signing up on Substack and check your inbox to confirm. You can unsubscribe from any email.",
    'error': "We couldn’t open Substack. Check your connection and try again.",
    'thirdParty':
        "If you choose to subscribe to email updates, your email address is sent to Substack as described above.",
    'children':
        "We do not knowingly collect personal information from children under 13 (or the applicable age in your country). If you believe a child has subscribed, contact us and we will delete their email address.",
    'international':
        "The App works the same way worldwide. If you choose to subscribe to email updates, Substack may process your email address in other countries.",
  },
  'es': <String, String>{
    'title': 'Novedades por correo',
    'message':
        'Recibe el correo con la oración del domingo y nuevas oraciones de Modern Life.',
    'email': 'Correo electrónico',
    'subscribe': 'Suscribirse',
    'notNow': 'Ahora no',
    'invalid': 'Introduce un correo electrónico válido.',
    'subscribed': 'Ya estás suscrito a las novedades por correo.',
    'done': 'Listo',
    'privacy':
        'La única información personal que se recoge a través de la App es tu correo electrónico, y solo si decides suscribirte a las novedades por correo. No vendemos tu información personal.',
    'privacyDetail':
        'Novedades opcionales por correo: cuando te suscribes, tu correo electrónico se envía a Substack y Modern Life lo utiliza para enviarte la oración del domingo, nuevas oraciones y novedades. La App solo guarda si te has suscrito. Puedes darte de baja con el enlace de cualquier correo o contactarnos para solicitar acceso a tu correo electrónico o su eliminación.',
    'rights':
        'Puedes borrar en cualquier momento todo lo que guarda la App eliminando elementos dentro de la App o borrando la App de tu dispositivo. Si tienes una pregunta o una solicitud sobre privacidad, incluido el acceso a tu correo electrónico o su eliminación, contáctanos con los datos que aparecen más abajo.',
    'offer': "Novedades por correo (opcional)",
    'consent':
        "Suscribirse abre Substack para completar la suscripción. Puedes darte de baja en cualquier momento.",
    'sending': "Abriendo…",
    'success':
        "Completa la suscripción en Substack y revisa tu correo para confirmarla. Puedes darte de baja desde cualquier correo.",
    'error':
        "No pudimos abrir Substack. Comprueba tu conexión e inténtalo de nuevo.",
    'thirdParty':
        "Si decides suscribirte a las novedades por correo, tu correo electrónico se envía a Substack como se describe arriba.",
    'children':
        "No recogemos a sabiendas información personal de menores de 13 años (o de la edad que corresponda en tu país). Si crees que un menor se ha suscrito, contáctanos y borraremos su correo electrónico.",
    'international':
        "La App funciona igual en todo el mundo. Si decides suscribirte a las novedades por correo, Substack puede tratar tu correo electrónico en otros países.",
  },
  'fr': <String, String>{
    'title': 'Nouveautés par e-mail',
    'message':
        'Recevez la prière du dimanche par e-mail et les nouvelles prières de Modern Life.',
    'email': 'Adresse e-mail',
    'subscribe': 'S’abonner',
    'notNow': 'Pas maintenant',
    'invalid': 'Saisissez une adresse e-mail valide.',
    'subscribed': 'Vous êtes inscrit aux e-mails de Modern Life.',
    'done': 'Terminé',
    'privacy':
        'La seule information personnelle collectée par l’intermédiaire de l’App est votre adresse e-mail, et uniquement si vous choisissez de vous abonner aux e-mails. Nous ne vendons pas vos informations personnelles.',
    'privacyDetail':
        'E-mails facultatifs : lorsque vous vous abonnez, votre adresse e-mail est envoyée à Substack et utilisée par Modern Life pour vous envoyer la prière du dimanche, de nouvelles prières et des nouveautés. L’App conserve uniquement le fait que vous êtes abonné. Vous pouvez vous désabonner grâce au lien présent dans chaque e-mail ou nous contacter pour accéder à votre adresse e-mail ou la faire supprimer.',
    'rights':
        'Vous pouvez supprimer à tout moment tout ce que l’App stocke en retirant des éléments dans l’App ou en supprimant l’App de votre appareil. Pour toute question ou demande relative à la confidentialité, notamment pour accéder à votre adresse e-mail ou la supprimer, contactez-nous avec les coordonnées ci-dessous.',
    'offer': "Nouveautés par e-mail (facultatif)",
    'consent':
        "S’abonner ouvre Substack pour terminer l’inscription. Désabonnez-vous à tout moment.",
    'sending': "Ouverture…",
    'success':
        "Terminez votre inscription sur Substack et consultez votre boîte de réception pour la confirmer. Vous pouvez vous désabonner depuis chaque e-mail.",
    'error':
        "Impossible d’ouvrir Substack. Vérifiez votre connexion et réessayez.",
    'thirdParty':
        "Si vous choisissez de vous abonner aux e-mails, votre adresse e-mail est envoyée à Substack comme décrit ci-dessus.",
    'children':
        "Nous ne collectons pas sciemment d’informations personnelles auprès d’enfants de moins de 13 ans (ou de l’âge applicable dans votre pays). Si vous pensez qu’un enfant s’est abonné, contactez-nous et nous supprimerons son adresse e-mail.",
    'international':
        "L’App fonctionne de la même manière partout dans le monde. Si vous choisissez de vous abonner aux e-mails, Substack peut traiter votre adresse e-mail dans d’autres pays.",
  },
  'pt': <String, String>{
    'title': 'Novidades por e-mail',
    'message':
        'Receba por e-mail a oração de domingo e novas orações da Modern Life.',
    'email': 'Endereço de e-mail',
    'subscribe': 'Subscrever',
    'notNow': 'Agora não',
    'invalid': 'Introduza um endereço de e-mail válido.',
    'subscribed': 'Está subscrito às novidades por e-mail.',
    'done': 'Concluído',
    'privacy':
        'A única informação pessoal recolhida através da App é o seu endereço de e-mail, e apenas se escolher subscrever as novidades por e-mail. Não vendemos a sua informação pessoal.',
    'privacyDetail':
        'Novidades opcionais por e-mail: quando faz a subscrição, o seu endereço de e-mail é enviado para o Substack e utilizado pela Modern Life para lhe enviar a oração de domingo, novas orações e novidades. A App guarda apenas se fez a subscrição. Pode cancelar a subscrição através da ligação em qualquer e-mail ou contactar-nos para aceder ao seu endereço de e-mail ou pedir a sua eliminação.',
    'rights':
        'Pode apagar a qualquer momento tudo o que a App guarda, removendo itens na App ou apagando a App do dispositivo. Se tiver uma pergunta ou um pedido sobre privacidade, incluindo o acesso ao seu endereço de e-mail ou a sua eliminação, contacte-nos através dos dados abaixo.',
    'offer': "Novidades por e-mail (opcional)",
    'consent':
        "Subscrever abre o Substack para concluir a subscrição. Pode cancelá-la a qualquer momento.",
    'sending': "A abrir…",
    'success':
        "Conclua a subscrição no Substack e verifique o seu e-mail para a confirmar. Pode cancelar a subscrição através de qualquer e-mail.",
    'error':
        "Não foi possível abrir o Substack. Verifique a ligação e tente novamente.",
    'thirdParty':
        "Se escolher subscrever as novidades por e-mail, o seu endereço é enviado para o Substack conforme descrito acima.",
    'children':
        "Não recolhemos conscientemente informações pessoais de crianças com menos de 13 anos (ou da idade aplicável no seu país). Se considerar que uma criança fez uma subscrição, contacte-nos e eliminaremos o seu endereço de e-mail.",
    'international':
        "A App funciona da mesma forma em todo o mundo. Se escolher subscrever as novidades por e-mail, o Substack pode tratar o seu endereço de e-mail noutros países.",
  },
  'it': <String, String>{
    'title': 'Aggiornamenti via e-mail',
    'message':
        'Ricevi via e-mail la preghiera della domenica e nuove preghiere da Modern Life.',
    'email': 'Indirizzo e-mail',
    'subscribe': 'Iscriviti',
    'notNow': 'Non ora',
    'invalid': 'Inserisci un indirizzo e-mail valido.',
    'subscribed': 'Sei iscritto agli aggiornamenti via e-mail.',
    'done': 'Fine',
    'privacy':
        'L’unica informazione personale raccolta tramite l’App è il tuo indirizzo e-mail, e solo se scegli di iscriverti agli aggiornamenti via e-mail. Non vendiamo le tue informazioni personali.',
    'privacyDetail':
        'Aggiornamenti facoltativi via e-mail: quando ti iscrivi, il tuo indirizzo e-mail viene inviato a Substack e utilizzato da Modern Life per inviarti la preghiera della domenica, nuove preghiere e aggiornamenti. L’App memorizza soltanto se ti sei iscritto. Puoi annullare l’iscrizione tramite il link presente in ogni e-mail oppure contattarci per accedere al tuo indirizzo e-mail o chiederne la cancellazione.',
    'rights':
        'Puoi cancellare in qualsiasi momento tutto ciò che l’App memorizza eliminando gli elementi nell’App o cancellando l’App dal dispositivo. Per qualsiasi domanda o richiesta sulla privacy, compreso l’accesso al tuo indirizzo e-mail o la sua cancellazione, contattaci usando i recapiti qui sotto.',
    'offer': "Aggiornamenti via e-mail (facoltativo)",
    'consent':
        "Iscriviti apre Substack per completare l’iscrizione. Puoi annullarla in qualsiasi momento.",
    'sending': "Apertura…",
    'success':
        "Completa l’iscrizione su Substack e controlla la posta per confermarla. Puoi annullare l’iscrizione da qualsiasi e-mail.",
    'error': "Impossibile aprire Substack. Controlla la connessione e riprova.",
    'thirdParty':
        "Se scegli di iscriverti agli aggiornamenti via e-mail, il tuo indirizzo viene inviato a Substack come descritto sopra.",
    'children':
        "Non raccogliamo consapevolmente informazioni personali di minori di 13 anni (o dell’età prevista nel tuo Paese). Se ritieni che un minore si sia iscritto, contattaci ed elimineremo il suo indirizzo e-mail.",
    'international':
        "L’App funziona allo stesso modo in tutto il mondo. Se scegli di iscriverti agli aggiornamenti via e-mail, Substack può trattare il tuo indirizzo in altri Paesi.",
  },
};
