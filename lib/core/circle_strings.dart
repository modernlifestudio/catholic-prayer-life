import '../data/journeys.dart';
import 'ui_copy.dart';

/// Novena Circles text. English is British; other languages fall back to it
/// where a translation is missing.
class CircleStrings {
  const CircleStrings._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    String s = JourneyText.resolve(all[key], language: UiCopy.code);
    for (int i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }

  static const Map<String, LocalizedJourneyText> all =
      <String, LocalizedJourneyText>{
    'title': <String, String>{'en': 'Novena Circles', 'es': 'Círculos de novena', 'fr': 'Cercles de neuvaine', 'pt': 'Círculos de novena', 'it': 'Cerchi di novena'},
    'rowSub': <String, String>{'en': 'Pray a novena together with family', 'es': 'Reza una novena junto a tu familia', 'fr': 'Priez une neuvaine en famille', 'pt': 'Reze uma novena com a família', 'it': 'Prega una novena insieme alla famiglia'},
    'intro': <String, String>{'en': 'Invite family and friends to pray the same novena with you. Everyone sees which day the circle is on and who has prayed today. Joining is free.', 'es': 'Invita a tu familia y amigos a rezar la misma novena contigo. Todos ven en qué día va el círculo y quién ha rezado hoy. Unirse es gratis.', 'fr': 'Invitez votre famille et vos amis à prier la même neuvaine avec vous. Chacun voit où en est le cercle et qui a prié aujourd’hui. Rejoindre est gratuit.', 'pt': 'Convide a família e os amigos para rezar a mesma novena consigo. Todos veem em que dia está o círculo e quem rezou hoje. Participar é gratuito.', 'it': 'Invita familiari e amici a pregare la stessa novena con te. Tutti vedono a che giorno è il cerchio e chi ha pregato oggi. Partecipare è gratuito.'},
    'start': <String, String>{'en': 'Start a circle', 'es': 'Crear un círculo', 'fr': 'Créer un cercle', 'pt': 'Criar um círculo', 'it': 'Crea un cerchio'},
    'startLocked': <String, String>{'en': 'Starting a circle is part of Prayer Life Complete. Joining is free.', 'es': 'Crear un círculo forma parte de Prayer Life Complete. Unirse es gratis.', 'fr': 'Créer un cercle fait partie de Prayer Life Complete. Rejoindre est gratuit.', 'pt': 'Criar um círculo faz parte do Prayer Life Complete. Participar é gratuito.', 'it': 'Creare un cerchio fa parte di Prayer Life Complete. Partecipare è gratuito.'},
    'join': <String, String>{'en': 'Join a circle', 'es': 'Unirse a un círculo', 'fr': 'Rejoindre un cercle', 'pt': 'Entrar num círculo', 'it': 'Unisciti a un cerchio'},
    'yourCircles': <String, String>{'en': 'Your circles', 'es': 'Tus círculos', 'fr': 'Vos cercles', 'pt': 'Os seus círculos', 'it': 'I tuoi cerchi'},
    'none': <String, String>{'en': 'You are not in a circle yet.', 'es': 'Todavía no estás en ningún círculo.', 'fr': 'Vous ne faites encore partie d’aucun cercle.', 'pt': 'Ainda não está em nenhum círculo.', 'it': 'Non fai ancora parte di un cerchio.'},
    'name': <String, String>{'en': 'Your first name or initial', 'es': 'Tu nombre o inicial', 'fr': 'Votre prénom ou initiale', 'pt': 'O seu primeiro nome ou inicial', 'it': 'Il tuo nome o iniziale'},
    'nameHelp': <String, String>{'en': 'Only this is shown to the other members.', 'es': 'Solo esto se muestra a los demás miembros.', 'fr': 'Seul ceci est visible par les autres membres.', 'pt': 'Só isto é mostrado aos outros membros.', 'it': 'Solo questo viene mostrato agli altri membri.'},
    'badName': <String, String>{'en': 'Please enter a first name or initial.', 'es': 'Escribe un nombre o una inicial.', 'fr': 'Veuillez saisir un prénom ou une initiale.', 'pt': 'Introduza um primeiro nome ou inicial.', 'it': 'Inserisci un nome o un’iniziale.'},
    'novena': <String, String>{'en': 'Novena', 'es': 'Novena', 'fr': 'Neuvaine', 'pt': 'Novena', 'it': 'Novena'},
    'code': <String, String>{'en': 'Circle code or invite link', 'es': 'Código del círculo o enlace de invitación', 'fr': 'Code du cercle ou lien d’invitation', 'pt': 'Código do círculo ou link de convite', 'it': 'Codice del cerchio o link di invito'},
    'badCode': <String, String>{'en': 'That code does not look right. Please check it.', 'es': 'Ese código no parece correcto. Compruébalo.', 'fr': 'Ce code ne semble pas correct. Vérifiez-le.', 'pt': 'Esse código não parece correto. Verifique-o.', 'it': 'Quel codice non sembra corretto. Controllalo.'},
    'joinButton': <String, String>{'en': 'Join', 'es': 'Unirse', 'fr': 'Rejoindre', 'pt': 'Entrar', 'it': 'Unisciti'},
    'createButton': <String, String>{'en': 'Create circle', 'es': 'Crear círculo', 'fr': 'Créer le cercle', 'pt': 'Criar círculo', 'it': 'Crea cerchio'},
    'day': <String, String>{'en': 'Day {0} of {1}', 'es': 'Día {0} de {1}', 'fr': 'Jour {0} sur {1}', 'pt': 'Dia {0} de {1}', 'it': 'Giorno {0} di {1}'},
    'finished': <String, String>{'en': 'This novena has finished', 'es': 'Esta novena ha terminado', 'fr': 'Cette neuvaine est terminée', 'pt': 'Esta novena terminou', 'it': 'Questa novena è terminata'},
    'prayedToday': <String, String>{'en': 'Prayed today', 'es': 'Han rezado hoy', 'fr': 'Ont prié aujourd’hui', 'pt': 'Rezaram hoje', 'it': 'Hanno pregato oggi'},
    'nobody': <String, String>{'en': 'Nobody yet today', 'es': 'Nadie todavía hoy', 'fr': 'Personne pour l’instant aujourd’hui', 'pt': 'Ainda ninguém hoje', 'it': 'Ancora nessuno oggi'},
    'members': <String, String>{'en': 'Members', 'es': 'Miembros', 'fr': 'Membres', 'pt': 'Membros', 'it': 'Membri'},
    'host': <String, String>{'en': 'host', 'es': 'anfitrión', 'fr': 'hôte', 'pt': 'anfitrião', 'it': 'ospite'},
    'you': <String, String>{'en': 'you', 'es': 'tú', 'fr': 'vous', 'pt': 'você', 'it': 'tu'},
    'iPrayed': <String, String>{'en': 'I have prayed today', 'es': 'He rezado hoy', 'fr': 'J’ai prié aujourd’hui', 'pt': 'Rezei hoje', 'it': 'Ho pregato oggi'},
    'undoPrayed': <String, String>{'en': 'Marked as prayed today', 'es': 'Marcado como rezado hoy', 'fr': 'Marqué comme prié aujourd’hui', 'pt': 'Marcado como rezado hoje', 'it': 'Segnato come pregato oggi'},
    'openNovena': <String, String>{'en': 'Open the novena', 'es': 'Abrir la novena', 'fr': 'Ouvrir la neuvaine', 'pt': 'Abrir a novena', 'it': 'Apri la novena'},
    'invite': <String, String>{'en': 'Invite family', 'es': 'Invitar a la familia', 'fr': 'Inviter la famille', 'pt': 'Convidar a família', 'it': 'Invita la famiglia'},
    'shareText': <String, String>{'en': 'Will you pray this novena with me? Join my Novena Circle in Catholic Prayer Life: {0}\nCircle code: {1}', 'es': '¿Rezas esta novena conmigo? Únete a mi círculo de novena en Catholic Prayer Life: {0}\nCódigo del círculo: {1}', 'fr': 'Voulez-vous prier cette neuvaine avec moi ? Rejoignez mon cercle de neuvaine dans Catholic Prayer Life : {0}\nCode du cercle : {1}', 'pt': 'Reza esta novena comigo? Entre no meu círculo de novena no Catholic Prayer Life: {0}\nCódigo do círculo: {1}', 'it': 'Preghi questa novena con me? Unisciti al mio cerchio di novena in Catholic Prayer Life: {0}\nCodice del cerchio: {1}'},
    'circleCode': <String, String>{'en': 'Circle code', 'es': 'Código del círculo', 'fr': 'Code du cercle', 'pt': 'Código do círculo', 'it': 'Codice del cerchio'},
    'reminder': <String, String>{'en': 'Daily reminder', 'es': 'Recordatorio diario', 'fr': 'Rappel quotidien', 'pt': 'Lembrete diário', 'it': 'Promemoria giornaliero'},
    'leave': <String, String>{'en': 'Leave circle', 'es': 'Salir del círculo', 'fr': 'Quitter le cercle', 'pt': 'Sair do círculo', 'it': 'Lascia il cerchio'},
    'close': <String, String>{'en': 'Close circle', 'es': 'Cerrar el círculo', 'fr': 'Fermer le cercle', 'pt': 'Encerrar o círculo', 'it': 'Chiudi il cerchio'},
    'leaveAsk': <String, String>{'en': 'Leave this circle? Your name and prayed days will be deleted from it.', 'es': '¿Salir de este círculo? Tu nombre y tus días rezados se borrarán de él.', 'fr': 'Quitter ce cercle ? Votre nom et vos jours de prière en seront supprimés.', 'pt': 'Sair deste círculo? O seu nome e os dias rezados serão apagados dele.', 'it': 'Lasciare questo cerchio? Il tuo nome e i giorni pregati verranno eliminati.'},
    'closeAsk': <String, String>{'en': 'Close this circle for everyone? Your name and prayed days will be deleted from it.', 'es': '¿Cerrar este círculo para todos? Tu nombre y tus días rezados se borrarán de él.', 'fr': 'Fermer ce cercle pour tout le monde ? Votre nom et vos jours de prière en seront supprimés.', 'pt': 'Encerrar este círculo para todos? O seu nome e os dias rezados serão apagados dele.', 'it': 'Chiudere questo cerchio per tutti? Il tuo nome e i giorni pregati verranno eliminati.'},
    'cancel': <String, String>{'en': 'Cancel', 'es': 'Cancelar', 'fr': 'Annuler', 'pt': 'Cancelar', 'it': 'Annulla'},
    'refresh': <String, String>{'en': 'Refresh', 'es': 'Actualizar', 'fr': 'Actualiser', 'pt': 'Atualizar', 'it': 'Aggiorna'},
    'offline': <String, String>{'en': 'Could not reach the circle. Check your connection and try again.', 'es': 'No se pudo conectar con el círculo. Comprueba tu conexión e inténtalo de nuevo.', 'fr': 'Impossible de joindre le cercle. Vérifiez votre connexion et réessayez.', 'pt': 'Não foi possível contactar o círculo. Verifique a ligação e tente novamente.', 'it': 'Impossibile raggiungere il cerchio. Controlla la connessione e riprova.'},
    'gone': <String, String>{'en': 'This circle has closed or could not be found.', 'es': 'Este círculo se ha cerrado o no se encuentra.', 'fr': 'Ce cercle est fermé ou introuvable.', 'pt': 'Este círculo foi encerrado ou não foi encontrado.', 'it': 'Questo cerchio è stato chiuso o non è stato trovato.'},
    'full': <String, String>{'en': 'This circle is full.', 'es': 'Este círculo está completo.', 'fr': 'Ce cercle est complet.', 'pt': 'Este círculo está cheio.', 'it': 'Questo cerchio è pieno.'},
    'error': <String, String>{'en': 'Something went wrong. Please try again.', 'es': 'Algo ha salido mal. Inténtalo de nuevo.', 'fr': 'Une erreur s’est produite. Veuillez réessayer.', 'pt': 'Ocorreu um erro. Tente novamente.', 'it': 'Qualcosa è andato storto. Riprova.'},
    'privacy': <String, String>{'en': 'A circle stores only the first name or initial each member enters, an anonymous ID for their device, and which days they marked as prayed. Circles are deleted about 30 days after the novena ends.', 'es': 'Un círculo solo guarda el nombre o inicial que escribe cada miembro, un ID anónimo de su dispositivo y los días que marcó como rezados. Los círculos se borran unos 30 días después de terminar la novena.', 'fr': 'Un cercle conserve seulement le prénom ou l’initiale saisi par chaque membre, un identifiant anonyme de son appareil et les jours marqués comme priés. Les cercles sont supprimés environ 30 jours après la fin de la neuvaine.', 'pt': 'Um círculo guarda apenas o primeiro nome ou inicial que cada membro escreve, um ID anónimo do seu dispositivo e os dias marcados como rezados. Os círculos são apagados cerca de 30 dias depois de a novena terminar.', 'it': 'Un cerchio conserva solo il nome o l’iniziale inserito da ogni membro, un ID anonimo del suo dispositivo e i giorni segnati come pregati. I cerchi vengono eliminati circa 30 giorni dopo la fine della novena.'},
    'notifTitle': <String, String>{'en': 'Novena Circle', 'es': 'Círculo de novena', 'fr': 'Cercle de neuvaine', 'pt': 'Círculo de novena', 'it': 'Cerchio di novena'},
    'notifBody': <String, String>{'en': 'Time to pray today’s novena with your circle.', 'es': 'Es hora de rezar la novena de hoy con tu círculo.', 'fr': 'C’est l’heure de prier la neuvaine du jour avec votre cercle.', 'pt': 'Está na hora de rezar a novena de hoje com o seu círculo.', 'it': 'È ora di pregare la novena di oggi con il tuo cerchio.'},
  };
}
