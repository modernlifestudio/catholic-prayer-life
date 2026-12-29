import 'ui_copy.dart';

class S170 {
  const S170._();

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
      'unlock': 'Unlock with Complete',
      'linkFailed': 'The link could not be opened.',
      'again': 'Pray again',
      'collections': 'Collections',
      'collectionsSub': 'Group your saved prayers',
      'collectionsLock':
          'Organise your saved prayers into named collections with Prayer Life Complete.',
      'collectionsIntro':
          'Group your saved prayers as you wish, for example morning, family or times of need.',
      'prayerCount': 'Prayers: {0}',
      'newCollection': 'New collection',
      'collectionHint': 'Collection name',
      'nameEmpty': 'Enter a name.',
      'nameLong': 'Use no more than 60 characters.',
      'nameDuplicate': 'You already have a collection with this name.',
      'rename': 'Rename',
      'deleteCollection': 'Delete collection',
      'deleteCollectionBody': 'Its prayers will stay in your saved prayers.',
      'delete': 'Delete',
      'options': 'Options',
      'collectionEmpty':
          'This collection is empty. Choose prayers from your saved prayers.',
      'moveUp': 'Move up',
      'moveDown': 'Move down',
      'removeFromCollection': 'Remove from collection',
      'prayCollection': 'Pray this collection',
      'choosePrayers': 'Choose saved prayers',
      'noSaved': 'No saved prayers yet. Tap the heart on a prayer to save it.',
      'done': 'Done',
      'addToCollection': 'Add to collection',
      'unavailablePrayer':
          'This prayer is no longer in the library. It is still kept on this device.',
      'chaplet': 'Divine Mercy Chaplet',
      'chapletSub': 'A guided Chaplet, bead by bead',
      'chapletLock':
          'Pray the Divine Mercy Chaplet bead by bead with Prayer Life Complete.',
      'chapletIntro':
          'St Faustina recorded this Chaplet in her Diary. Begin with the opening prayers, then pray five decades and finish with the threefold invocation. Tap Next to move on. You may place your intentions before God before you begin.',
      'chapletSource': 'Vatican News: Divine Mercy Chaplet',
      'largeBead': 'Large bead',
      'smallBead': 'Small bead {0} of 10',
      'decadeOf': 'Decade {0} of 5',
      'invocation': 'Three times {0} of 3',
      'optionalClosing': 'Optional closing prayer',
      'addOptionalClosing': 'Add the optional closing prayer',
      'startAgain': 'Start again',
      'resumed': 'Continuing where you left off.',
      'finish': 'Finish',
      'chapletDone': 'The Divine Mercy Chaplet is complete. Amen.',
      'holyHour': 'Holy Hour',
      'holySub': 'One hour of prayer in five parts',
      'holyLock': 'Pray a guided Holy Hour with Prayer Life Complete.',
      'holyIntro':
          'Spend an hour with Jesus, before the Blessed Sacrament if you can, or in a quiet place where you are. The parts move on by themselves; you can pause or go forward at any time.',
      'minutes': '{0} min',
      'beginHoly': 'Begin the Holy Hour',
      'resumeHoly': 'Continue: {0}',
      'pause': 'Pause',
      'resume': 'Resume',
      'holyTotal': 'Time remaining in the hour: {0}',
      'nextStage': 'Next part',
      'catechism': 'Catechism of the Catholic Church, {0}',
      'holy_adoration': 'Adoration',
      'holy_adorationBody':
          'The Church adores Christ in the Eucharist both during Mass and outside it. Settle yourself in his presence and give him your love.',
      'holy_scripture': 'Scripture',
      'holy_scriptureBody':
          'Let reading and prayer go together. As the Catechism puts it, “we speak to him when we pray; we listen to him when we read the divine oracles.”',
      'holyScriptureRef': 'Luke 24:29; John 15:4–5',
      'holyScriptureAsk':
          'Which word or phrase stays with you? Bring it before the Lord.',
      'holy_silence': 'Silence',
      'holy_silenceBody':
          'Contemplative prayer is a silence full of love. You need not find many words. When your mind wanders, gently turn back to Jesus.',
      'holy_intercession': 'Intercession',
      'holy_intercessionBody':
          'In intercession you join Jesus, who always prays to the Father for everyone. Bring others before him, even those who have hurt you.',
      'inter1': 'For the Church, the Pope, bishops, priests and all who serve.',
      'inter2':
          'For my family and friends, and for all who have asked for my prayers.',
      'inter3':
          'For the sick, the lonely and the dying, and for the faithful departed.',
      'inter4':
          'For peace, for leaders, and for those with whom I find it hard to be at peace.',
      'myIntentions': 'My intentions',
      'holy_closing': 'Closing prayers',
      'holy_closingBody':
          'Give thanks for this hour. The final Amen is our “yes” to all that we have asked. Close with these prayers, taking your time.',
      'endHoly': 'End this Holy Hour',
      'endHolyBody': 'Your progress in this hour will be cleared.',
      'end': 'End',
      'holyDone': 'Give thanks to God. Go in peace. Amen.',
      'yearTitle': 'Your year in prayer',
      'yearSub': 'A free, private summary',
      'yearPrivate':
          'Made on this device. Nothing here is sent anywhere unless you choose to share it.',
      'yearPrevious': 'Previous year',
      'yearNext': 'Next year',
      'yearEmpty': 'Your prayers for this year will appear here as you pray.',
      'yearDays': 'Days prayed',
      'yearLongest': 'Longest run of days',
      'yearPrayers': 'Prayers and programmes completed',
      'yearDaily': 'Daily prayers',
      'yearRosaries': 'Rosaries completed',
      'yearChaplets': 'Divine Mercy Chaplets completed',
      'yearHoly': 'Holy Hours completed',
      'yearHolyMinutes': 'Minutes in Holy Hours',
      'yearCandles': 'Candles lit for intentions',
      'yearNovenas': 'Novena days prayed',
      'yearFavourite': 'Prayer you returned to most',
      'yearAnswered': 'Answered intentions',
      'yearJournal': 'Journal entries',
      'yearMonths': 'Days prayed each month',
      'yearShare': 'Make a share card',
      'yearChoose': 'Choose what to share',
      'yearCard': 'My year in prayer: {0}',
      'yearPreview': 'Preview',
      'yearShareConfirm': 'Share card',
      'yearFull': 'The card is full. Remove one item to add another.',
      'yearShareFailed': 'The card could not be shared. Please try again.',
      'yearNote':
          'Days prayed include your earlier history. Detailed counts began with this version and include only recent history kept before then.',
    },
    'es': <String, String>{
      'unlock': 'Desbloquear con Complete',
      'linkFailed': 'No se pudo abrir el enlace.',
      'again': 'Rezar de nuevo',
      'collections': 'Colecciones',
      'collectionsSub': 'Agrupa tus oraciones guardadas',
      'collectionsLock':
          'Organiza tus oraciones guardadas en colecciones con nombre con Prayer Life Complete.',
      'collectionsIntro':
          'Agrupa tus oraciones guardadas como quieras, por ejemplo: mañana, familia o momentos de necesidad.',
      'prayerCount': 'Oraciones: {0}',
      'newCollection': 'Nueva colección',
      'collectionHint': 'Nombre de la colección',
      'nameEmpty': 'Escribe un nombre.',
      'nameLong': 'Usa un máximo de 60 caracteres.',
      'nameDuplicate': 'Ya tienes una colección con este nombre.',
      'rename': 'Cambiar nombre',
      'deleteCollection': 'Eliminar colección',
      'deleteCollectionBody':
          'Sus oraciones seguirán en tus oraciones guardadas.',
      'delete': 'Eliminar',
      'options': 'Opciones',
      'collectionEmpty':
          'Esta colección está vacía. Elige oraciones entre tus oraciones guardadas.',
      'moveUp': 'Subir',
      'moveDown': 'Bajar',
      'removeFromCollection': 'Quitar de la colección',
      'prayCollection': 'Rezar esta colección',
      'choosePrayers': 'Elegir oraciones guardadas',
      'noSaved':
          'Aún no hay oraciones guardadas. Toca el corazón de una oración para guardarla.',
      'done': 'Hecho',
      'addToCollection': 'Añadir a una colección',
      'unavailablePrayer':
          'Esta oración ya no está en la biblioteca. Sigue guardada en este dispositivo.',
      'chaplet': 'Coronilla de la Divina Misericordia',
      'chapletSub': 'Una coronilla guiada, cuenta a cuenta',
      'chapletLock':
          'Reza la Coronilla de la Divina Misericordia cuenta a cuenta con Prayer Life Complete.',
      'chapletIntro':
          'Santa Faustina anotó esta coronilla en su Diario. Comienza con las oraciones iniciales, reza cinco decenas y termina con la triple invocación. Toca Siguiente para avanzar. Puedes presentar tus intenciones a Dios antes de empezar.',
      'chapletSource': 'Vatican News: Coronilla de la Divina Misericordia',
      'largeBead': 'Cuenta grande',
      'smallBead': 'Cuenta pequeña {0} de 10',
      'decadeOf': 'Decena {0} de 5',
      'invocation': 'Tres veces: {0} de 3',
      'optionalClosing': 'Oración final opcional',
      'addOptionalClosing': 'Añadir la oración final opcional',
      'startAgain': 'Empezar de nuevo',
      'resumed': 'Continúas donde lo dejaste.',
      'finish': 'Terminar',
      'chapletDone':
          'La Coronilla de la Divina Misericordia ha terminado. Amén.',
      'holyHour': 'Hora Santa',
      'holySub': 'Una hora de oración en cinco partes',
      'holyLock': 'Reza una Hora Santa guiada con Prayer Life Complete.',
      'holyIntro':
          'Dedica una hora a Jesús, ante el Santísimo Sacramento si puedes o en un lugar tranquilo donde estés. Las partes avanzan solas; puedes pausar o avanzar en cualquier momento.',
      'minutes': '{0} min',
      'beginHoly': 'Comenzar la Hora Santa',
      'resumeHoly': 'Continuar: {0}',
      'pause': 'Pausa',
      'resume': 'Reanudar',
      'holyTotal': 'Tiempo restante de la hora: {0}',
      'nextStage': 'Siguiente parte',
      'catechism': 'Catecismo de la Iglesia Católica, {0}',
      'holy_adoration': 'Adoración',
      'holy_adorationBody':
          'La Iglesia adora a Cristo en la Eucaristía tanto durante la Misa como fuera de ella. Recógete en su presencia y entrégale tu amor.',
      'holy_scripture': 'Escritura',
      'holy_scriptureBody':
          'Une la lectura y la oración: al leer la Escritura escuchas a Dios, y al rezar le hablas.',
      'holyScriptureRef': 'Lucas 24:29; Juan 15:4–5',
      'holyScriptureAsk':
          '¿Qué palabra o frase permanece en ti? Preséntasela al Señor.',
      'holy_silence': 'Silencio',
      'holy_silenceBody':
          'La oración contemplativa es un silencio lleno de amor. No necesitas buscar muchas palabras. Cuando tu mente se distraiga, vuelve con suavidad a Jesús.',
      'holy_intercession': 'Intercesión',
      'holy_intercessionBody':
          'En la intercesión te unes a Jesús, que siempre intercede ante el Padre por todos. Preséntale a los demás, incluso a quienes te han hecho daño.',
      'inter1':
          'Por la Iglesia, el Papa, los obispos, los sacerdotes y todos los que sirven.',
      'inter2':
          'Por mi familia y mis amigos, y por todos los que me han pedido oración.',
      'inter3':
          'Por los enfermos, los que están solos, los moribundos y los fieles difuntos.',
      'inter4':
          'Por la paz, por los gobernantes y por aquellas personas con las que me cuesta estar en paz.',
      'myIntentions': 'Mis intenciones',
      'holy_closing': 'Oraciones finales',
      'holy_closingBody':
          'Da gracias por esta hora. El Amén final es nuestro «sí» a todo lo que hemos pedido. Termina con estas oraciones, sin prisa.',
      'endHoly': 'Terminar esta Hora Santa',
      'endHolyBody': 'Se borrará tu progreso en esta hora.',
      'end': 'Terminar',
      'holyDone': 'Da gracias a Dios. Ve en paz. Amén.',
      'yearTitle': 'Tu año en oración',
      'yearSub': 'Un resumen privado y gratuito',
      'yearPrivate':
          'Creado en este dispositivo. No se envía nada a ningún sitio a menos que decidas compartirlo.',
      'yearPrevious': 'Año anterior',
      'yearNext': 'Año siguiente',
      'yearEmpty':
          'Tus oraciones de este año aparecerán aquí a medida que reces.',
      'yearDays': 'Días de oración',
      'yearLongest': 'Mayor racha de días',
      'yearPrayers': 'Oraciones y programas completados',
      'yearDaily': 'Oraciones diarias',
      'yearRosaries': 'Rosarios completados',
      'yearChaplets': 'Coronillas de la Divina Misericordia completadas',
      'yearHoly': 'Horas Santas completadas',
      'yearHolyMinutes': 'Minutos en Horas Santas',
      'yearCandles': 'Velas encendidas por intenciones',
      'yearNovenas': 'Días de novena rezados',
      'yearFavourite': 'La oración a la que más volviste',
      'yearAnswered': 'Intenciones atendidas',
      'yearJournal': 'Entradas del diario',
      'yearMonths': 'Días de oración de cada mes',
      'yearShare': 'Crear una tarjeta para compartir',
      'yearChoose': 'Elige qué compartir',
      'yearCard': 'Mi año en oración: {0}',
      'yearPreview': 'Vista previa',
      'yearShareConfirm': 'Compartir tarjeta',
      'yearFull': 'La tarjeta está llena. Quita un elemento para añadir otro.',
      'yearShareFailed': 'No se pudo compartir la tarjeta. Inténtalo de nuevo.',
      'yearNote':
          'Los días de oración incluyen tu historial anterior. Los recuentos detallados comenzaron con esta versión e incluyen solo el historial reciente conservado hasta entonces.',
    },
    'fr': <String, String>{
      'unlock': 'Débloquer avec Complete',
      'linkFailed': 'Impossible d’ouvrir le lien.',
      'again': 'Prier à nouveau',
      'collections': 'Collections',
      'collectionsSub': 'Regroupez vos prières enregistrées',
      'collectionsLock':
          'Organisez vos prières enregistrées en collections nommées avec Prayer Life Complete.',
      'collectionsIntro':
          'Regroupez vos prières enregistrées comme vous le souhaitez : matin, famille ou moments difficiles, par exemple.',
      'prayerCount': 'Prières : {0}',
      'newCollection': 'Nouvelle collection',
      'collectionHint': 'Nom de la collection',
      'nameEmpty': 'Saisissez un nom.',
      'nameLong': 'Utilisez 60 caractères au maximum.',
      'nameDuplicate': 'Vous avez déjà une collection portant ce nom.',
      'rename': 'Renommer',
      'deleteCollection': 'Supprimer la collection',
      'deleteCollectionBody':
          'Ses prières resteront dans vos prières enregistrées.',
      'delete': 'Supprimer',
      'options': 'Options',
      'collectionEmpty':
          'Cette collection est vide. Choisissez des prières parmi vos prières enregistrées.',
      'moveUp': 'Monter',
      'moveDown': 'Descendre',
      'removeFromCollection': 'Retirer de la collection',
      'prayCollection': 'Prier cette collection',
      'choosePrayers': 'Choisir des prières enregistrées',
      'noSaved':
          'Aucune prière enregistrée pour le moment. Touchez le cœur d’une prière pour l’enregistrer.',
      'done': 'Terminé',
      'addToCollection': 'Ajouter à une collection',
      'unavailablePrayer':
          'Cette prière n’est plus dans la bibliothèque. Elle reste conservée sur cet appareil.',
      'chaplet': 'Chapelet de la Divine Miséricorde',
      'chapletSub': 'Un chapelet guidé, grain par grain',
      'chapletLock':
          'Priez le chapelet de la Divine Miséricorde grain par grain avec Prayer Life Complete.',
      'chapletIntro':
          'Sainte Faustine a consigné ce chapelet dans son Journal. Commencez par les prières d’ouverture, priez cinq dizaines et terminez par la triple invocation. Touchez Suivant pour avancer. Vous pouvez présenter vos intentions à Dieu avant de commencer.',
      'chapletSource': 'Vatican News : Chapelet de la Divine Miséricorde',
      'largeBead': 'Gros grain',
      'smallBead': 'Petit grain {0} sur 10',
      'decadeOf': 'Dizaine {0} sur 5',
      'invocation': 'Trois fois : {0} sur 3',
      'optionalClosing': 'Prière de conclusion facultative',
      'addOptionalClosing': 'Ajouter la prière de conclusion facultative',
      'startAgain': 'Recommencer',
      'resumed': 'Vous reprenez là où vous en étiez.',
      'finish': 'Terminer',
      'chapletDone': 'Le chapelet de la Divine Miséricorde est terminé. Amen.',
      'holyHour': 'Heure sainte',
      'holySub': 'Une heure de prière en cinq parties',
      'holyLock': 'Priez une heure sainte guidée avec Prayer Life Complete.',
      'holyIntro':
          'Passez une heure avec Jésus, devant le Saint-Sacrement si vous le pouvez, ou dans un endroit calme là où vous êtes. Les parties s’enchaînent d’elles-mêmes ; vous pouvez faire une pause ou avancer à tout moment.',
      'minutes': '{0} min',
      'beginHoly': 'Commencer l’heure sainte',
      'resumeHoly': 'Continuer : {0}',
      'pause': 'Pause',
      'resume': 'Reprendre',
      'holyTotal': 'Temps restant dans l’heure : {0}',
      'nextStage': 'Partie suivante',
      'catechism': 'Catéchisme de l’Église catholique, {0}',
      'holy_adoration': 'Adoration',
      'holy_adorationBody':
          'L’Église adore le Christ dans l’Eucharistie pendant la messe comme en dehors d’elle. Recueillez-vous en sa présence et offrez-lui votre amour.',
      'holy_scripture': 'Écriture',
      'holy_scriptureBody':
          'Unissez lecture et prière : en lisant l’Écriture vous écoutez Dieu, et en priant vous lui parlez.',
      'holyScriptureRef': 'Luc 24, 29 ; Jean 15, 4–5',
      'holyScriptureAsk':
          'Quel mot ou quelle phrase demeure en vous ? Présentez-le au Seigneur.',
      'holy_silence': 'Silence',
      'holy_silenceBody':
          'La prière contemplative est un silence plein d’amour. Vous n’avez pas besoin de chercher beaucoup de mots. Si votre esprit s’égare, revenez doucement à Jésus.',
      'holy_intercession': 'Intercession',
      'holy_intercessionBody':
          'Dans l’intercession, vous vous unissez à Jésus, qui intercède toujours auprès du Père pour tous. Présentez-lui les autres, même ceux qui vous ont fait du mal.',
      'inter1':
          'Pour l’Église, le pape, les évêques, les prêtres et tous ceux qui servent.',
      'inter2':
          'Pour ma famille et mes amis, et pour tous ceux qui ont demandé mes prières.',
      'inter3':
          'Pour les malades, les personnes seules, les mourants et les fidèles défunts.',
      'inter4':
          'Pour la paix, pour les dirigeants et pour ceux avec qui j’ai du mal à vivre en paix.',
      'myIntentions': 'Mes intentions',
      'holy_closing': 'Prières de conclusion',
      'holy_closingBody':
          'Rendez grâce pour cette heure. L’Amen final est notre « oui » à tout ce que nous avons demandé. Terminez par ces prières, sans hâte.',
      'endHoly': 'Arrêter cette heure sainte',
      'endHolyBody': 'Votre progression dans cette heure sera effacée.',
      'end': 'Arrêter',
      'holyDone': 'Rendez grâce à Dieu. Allez en paix. Amen.',
      'yearTitle': 'Votre année de prière',
      'yearSub': 'Un résumé privé et gratuit',
      'yearPrivate':
          'Établi sur cet appareil. Rien n’est envoyé où que ce soit, sauf si vous choisissez de partager.',
      'yearPrevious': 'Année précédente',
      'yearNext': 'Année suivante',
      'yearEmpty':
          'Vos prières de cette année apparaîtront ici au fil de votre prière.',
      'yearDays': 'Jours de prière',
      'yearLongest': 'Plus longue série de jours',
      'yearPrayers': 'Prières et programmes terminés',
      'yearDaily': 'Prières quotidiennes',
      'yearRosaries': 'Chapelets du Rosaire terminés',
      'yearChaplets': 'Chapelets de la Divine Miséricorde terminés',
      'yearHoly': 'Heures saintes terminées',
      'yearHolyMinutes': 'Minutes d’heures saintes',
      'yearCandles': 'Bougies allumées pour des intentions',
      'yearNovenas': 'Jours de neuvaine priés',
      'yearFavourite': 'La prière à laquelle vous êtes le plus revenu',
      'yearAnswered': 'Intentions exaucées',
      'yearJournal': 'Entrées du journal',
      'yearMonths': 'Jours de prière par mois',
      'yearShare': 'Créer une carte à partager',
      'yearChoose': 'Choisissez ce que vous partagez',
      'yearCard': 'Mon année de prière : {0}',
      'yearPreview': 'Aperçu',
      'yearShareConfirm': 'Partager la carte',
      'yearFull':
          'La carte est pleine. Retirez un élément pour en ajouter un autre.',
      'yearShareFailed': 'Impossible de partager la carte. Veuillez réessayer.',
      'yearNote':
          'Les jours de prière comprennent votre historique antérieur. Les comptes détaillés ont commencé avec cette version et ne reprennent que l’historique récent conservé auparavant.',
    },
    'pt': <String, String>{
      'unlock': 'Desbloquear com Complete',
      'linkFailed': 'Não foi possível abrir a ligação.',
      'again': 'Rezar novamente',
      'collections': 'Coleções',
      'collectionsSub': 'Agrupe as suas orações guardadas',
      'collectionsLock':
          'Organize as suas orações guardadas em coleções com nome com Prayer Life Complete.',
      'collectionsIntro':
          'Agrupe as suas orações guardadas como quiser, por exemplo: manhã, família ou momentos difíceis.',
      'prayerCount': 'Orações: {0}',
      'newCollection': 'Nova coleção',
      'collectionHint': 'Nome da coleção',
      'nameEmpty': 'Introduza um nome.',
      'nameLong': 'Utilize no máximo 60 caracteres.',
      'nameDuplicate': 'Já tem uma coleção com este nome.',
      'rename': 'Mudar o nome',
      'deleteCollection': 'Eliminar coleção',
      'deleteCollectionBody':
          'As suas orações continuarão nas orações guardadas.',
      'delete': 'Eliminar',
      'options': 'Opções',
      'collectionEmpty':
          'Esta coleção está vazia. Escolha orações entre as suas orações guardadas.',
      'moveUp': 'Mover para cima',
      'moveDown': 'Mover para baixo',
      'removeFromCollection': 'Remover da coleção',
      'prayCollection': 'Rezar esta coleção',
      'choosePrayers': 'Escolher orações guardadas',
      'noSaved':
          'Ainda não há orações guardadas. Toque no coração de uma oração para a guardar.',
      'done': 'Concluído',
      'addToCollection': 'Adicionar a uma coleção',
      'unavailablePrayer':
          'Esta oração já não está na biblioteca. Continua guardada neste dispositivo.',
      'chaplet': 'Terço da Divina Misericórdia',
      'chapletSub': 'Um terço guiado, conta a conta',
      'chapletLock':
          'Reze o Terço da Divina Misericórdia conta a conta com Prayer Life Complete.',
      'chapletIntro':
          'Santa Faustina registou este terço no seu Diário. Comece com as orações iniciais, reze cinco dezenas e termine com a tríplice invocação. Toque em Seguinte para avançar. Pode apresentar as suas intenções a Deus antes de começar.',
      'chapletSource': 'Vatican News: Terço da Divina Misericórdia',
      'largeBead': 'Conta grande',
      'smallBead': 'Conta pequena {0} de 10',
      'decadeOf': 'Dezena {0} de 5',
      'invocation': 'Três vezes: {0} de 3',
      'optionalClosing': 'Oração final opcional',
      'addOptionalClosing': 'Adicionar a oração final opcional',
      'startAgain': 'Recomeçar',
      'resumed': 'A continuar onde ficou.',
      'finish': 'Terminar',
      'chapletDone': 'O Terço da Divina Misericórdia terminou. Ámen.',
      'holyHour': 'Hora Santa',
      'holySub': 'Uma hora de oração em cinco partes',
      'holyLock': 'Reze uma Hora Santa guiada com Prayer Life Complete.',
      'holyIntro':
          'Passe uma hora com Jesus, diante do Santíssimo Sacramento se puder, ou num lugar tranquilo onde estiver. As partes avançam automaticamente; pode pausar ou avançar a qualquer momento.',
      'minutes': '{0} min',
      'beginHoly': 'Começar a Hora Santa',
      'resumeHoly': 'Continuar: {0}',
      'pause': 'Pausa',
      'resume': 'Retomar',
      'holyTotal': 'Tempo restante da hora: {0}',
      'nextStage': 'Parte seguinte',
      'catechism': 'Catecismo da Igreja Católica, {0}',
      'holy_adoration': 'Adoração',
      'holy_adorationBody':
          'A Igreja adora Cristo na Eucaristia, tanto durante a Missa como fora dela. Recolha-se na sua presença e ofereça-lhe o seu amor.',
      'holy_scripture': 'Escritura',
      'holy_scriptureBody':
          'Una a leitura e a oração: ao ler a Escritura escuta Deus, e ao rezar fala com ele.',
      'holyScriptureRef': 'Lucas 24, 29; João 15, 4–5',
      'holyScriptureAsk':
          'Que palavra ou frase permanece consigo? Apresente-a ao Senhor.',
      'holy_silence': 'Silêncio',
      'holy_silenceBody':
          'A oração contemplativa é um silêncio cheio de amor. Não precisa de procurar muitas palavras. Quando a mente se distrair, volte suavemente a Jesus.',
      'holy_intercession': 'Intercessão',
      'holy_intercessionBody':
          'Na intercessão une-se a Jesus, que intercede sempre junto do Pai por todos. Apresente-lhe os outros, mesmo aqueles que lhe fizeram mal.',
      'inter1':
          'Pela Igreja, pelo Papa, pelos bispos, pelos sacerdotes e por todos os que servem.',
      'inter2':
          'Pela minha família e pelos meus amigos, e por todos os que me pediram orações.',
      'inter3':
          'Pelos doentes, pelos que estão sós, pelos moribundos e pelos fiéis defuntos.',
      'inter4':
          'Pela paz, pelos governantes e por aqueles com quem me custa estar em paz.',
      'myIntentions': 'As minhas intenções',
      'holy_closing': 'Orações finais',
      'holy_closingBody':
          'Dê graças por esta hora. O Ámen final é o nosso «sim» a tudo o que pedimos. Termine com estas orações, sem pressa.',
      'endHoly': 'Terminar esta Hora Santa',
      'endHolyBody': 'O seu progresso nesta hora será apagado.',
      'end': 'Terminar',
      'holyDone': 'Dê graças a Deus. Vá em paz. Ámen.',
      'yearTitle': 'O seu ano em oração',
      'yearSub': 'Um resumo privado e gratuito',
      'yearPrivate':
          'Criado neste dispositivo. Nada daqui é enviado para lado nenhum, a não ser que escolha partilhar.',
      'yearPrevious': 'Ano anterior',
      'yearNext': 'Ano seguinte',
      'yearEmpty':
          'As suas orações deste ano aparecerão aqui à medida que rezar.',
      'yearDays': 'Dias de oração',
      'yearLongest': 'Maior sequência de dias',
      'yearPrayers': 'Orações e programas concluídos',
      'yearDaily': 'Orações diárias',
      'yearRosaries': 'Terços concluídos',
      'yearChaplets': 'Terços da Divina Misericórdia concluídos',
      'yearHoly': 'Horas Santas concluídas',
      'yearHolyMinutes': 'Minutos em Horas Santas',
      'yearCandles': 'Velas acesas por intenções',
      'yearNovenas': 'Dias de novena rezados',
      'yearFavourite': 'A oração a que mais voltou',
      'yearAnswered': 'Intenções atendidas',
      'yearJournal': 'Entradas do diário',
      'yearMonths': 'Dias de oração por mês',
      'yearShare': 'Criar um cartão para partilhar',
      'yearChoose': 'Escolha o que partilhar',
      'yearCard': 'O meu ano em oração: {0}',
      'yearPreview': 'Pré-visualização',
      'yearShareConfirm': 'Partilhar cartão',
      'yearFull':
          'O cartão está cheio. Remova um elemento para adicionar outro.',
      'yearShareFailed':
          'Não foi possível partilhar o cartão. Tente novamente.',
      'yearNote':
          'Os dias de oração incluem o seu histórico anterior. As contagens detalhadas começaram com esta versão e incluem apenas o histórico recente guardado até então.',
    },
    'it': <String, String>{
      'unlock': 'Sblocca con Complete',
      'linkFailed': 'Impossibile aprire il collegamento.',
      'again': 'Prega di nuovo',
      'collections': 'Raccolte',
      'collectionsSub': 'Raggruppa le preghiere salvate',
      'collectionsLock':
          'Organizza le preghiere salvate in raccolte con un nome con Prayer Life Complete.',
      'collectionsIntro':
          'Raggruppa le preghiere salvate come desideri, ad esempio: mattina, famiglia o momenti di bisogno.',
      'prayerCount': 'Preghiere: {0}',
      'newCollection': 'Nuova raccolta',
      'collectionHint': 'Nome della raccolta',
      'nameEmpty': 'Inserisci un nome.',
      'nameLong': 'Usa al massimo 60 caratteri.',
      'nameDuplicate': 'Hai già una raccolta con questo nome.',
      'rename': 'Rinomina',
      'deleteCollection': 'Elimina raccolta',
      'deleteCollectionBody':
          'Le sue preghiere resteranno tra le preghiere salvate.',
      'delete': 'Elimina',
      'options': 'Opzioni',
      'collectionEmpty':
          'Questa raccolta è vuota. Scegli tra le preghiere salvate.',
      'moveUp': 'Sposta su',
      'moveDown': 'Sposta giù',
      'removeFromCollection': 'Rimuovi dalla raccolta',
      'prayCollection': 'Prega con questa raccolta',
      'choosePrayers': 'Scegli preghiere salvate',
      'noSaved':
          'Non ci sono ancora preghiere salvate. Tocca il cuore di una preghiera per salvarla.',
      'done': 'Fatto',
      'addToCollection': 'Aggiungi a una raccolta',
      'unavailablePrayer':
          'Questa preghiera non è più nella libreria. Resta conservata su questo dispositivo.',
      'chaplet': 'Coroncina della Divina Misericordia',
      'chapletSub': 'Una coroncina guidata, grano per grano',
      'chapletLock':
          'Prega la Coroncina della Divina Misericordia grano per grano con Prayer Life Complete.',
      'chapletIntro':
          'Santa Faustina annotò questa coroncina nel suo Diario. Inizia con le preghiere iniziali, prega cinque decine e termina con la triplice invocazione. Tocca Avanti per proseguire. Puoi presentare a Dio le tue intenzioni prima di cominciare.',
      'chapletSource': 'Vatican News: Coroncina della Divina Misericordia',
      'largeBead': 'Grano grande',
      'smallBead': 'Grano piccolo {0} di 10',
      'decadeOf': 'Decina {0} di 5',
      'invocation': 'Tre volte: {0} di 3',
      'optionalClosing': 'Preghiera conclusiva facoltativa',
      'addOptionalClosing': 'Aggiungi la preghiera conclusiva facoltativa',
      'startAgain': 'Ricomincia',
      'resumed': 'Continui da dove avevi interrotto.',
      'finish': 'Termina',
      'chapletDone': 'La Coroncina della Divina Misericordia è conclusa. Amen.',
      'holyHour': 'Ora santa',
      'holySub': 'Un’ora di preghiera in cinque parti',
      'holyLock': 'Prega con un’Ora santa guidata con Prayer Life Complete.',
      'holyIntro':
          'Trascorri un’ora con Gesù, davanti al Santissimo Sacramento se puoi, oppure in un luogo tranquillo dove ti trovi. Le parti avanzano da sole; puoi mettere in pausa o andare avanti in qualsiasi momento.',
      'minutes': '{0} min',
      'beginHoly': 'Inizia l’Ora santa',
      'resumeHoly': 'Continua: {0}',
      'pause': 'Pausa',
      'resume': 'Riprendi',
      'holyTotal': 'Tempo rimanente dell’ora: {0}',
      'nextStage': 'Parte successiva',
      'catechism': 'Catechismo della Chiesa Cattolica, {0}',
      'holy_adoration': 'Adorazione',
      'holy_adorationBody':
          'La Chiesa adora Cristo nell’Eucaristia sia durante la Messa sia al di fuori di essa. Raccogliti alla sua presenza e offrigli il tuo amore.',
      'holy_scripture': 'Scrittura',
      'holy_scriptureBody':
          'Unisci lettura e preghiera: leggendo la Scrittura ascolti Dio e, pregando, gli parli.',
      'holyScriptureRef': 'Luca 24, 29; Giovanni 15, 4–5',
      'holyScriptureAsk':
          'Quale parola o frase rimane in te? Presentala al Signore.',
      'holy_silence': 'Silenzio',
      'holy_silenceBody':
          'La preghiera contemplativa è un silenzio pieno d’amore. Non devi cercare molte parole. Quando la mente si distrae, torna dolcemente a Gesù.',
      'holy_intercession': 'Intercessione',
      'holy_intercessionBody':
          'Nell’intercessione ti unisci a Gesù, che intercede sempre presso il Padre per tutti. Presentagli gli altri, anche chi ti ha fatto del male.',
      'inter1':
          'Per la Chiesa, il Papa, i vescovi, i sacerdoti e tutti coloro che servono.',
      'inter2':
          'Per la mia famiglia e i miei amici, e per tutti quelli che mi hanno chiesto di pregare.',
      'inter3': 'Per i malati, le persone sole, i morenti e i fedeli defunti.',
      'inter4':
          'Per la pace, per i governanti e per coloro con cui faccio fatica a vivere in pace.',
      'myIntentions': 'Le mie intenzioni',
      'holy_closing': 'Preghiere conclusive',
      'holy_closingBody':
          'Ringrazia per quest’ora. L’Amen finale è il nostro «sì» a tutto ciò che abbiamo chiesto. Concludi con queste preghiere, con calma.',
      'endHoly': 'Interrompere quest’Ora santa',
      'endHolyBody': 'I progressi di quest’ora verranno cancellati.',
      'end': 'Interrompi',
      'holyDone': 'Rendi grazie a Dio. Va’ in pace. Amen.',
      'yearTitle': 'Il tuo anno di preghiera',
      'yearSub': 'Un riepilogo privato e gratuito',
      'yearPrivate':
          'Creato su questo dispositivo. Nulla viene inviato altrove, a meno che tu non scelga di condividerlo.',
      'yearPrevious': 'Anno precedente',
      'yearNext': 'Anno successivo',
      'yearEmpty':
          'Le tue preghiere di quest’anno appariranno qui man mano che preghi.',
      'yearDays': 'Giorni di preghiera',
      'yearLongest': 'Serie più lunga di giorni',
      'yearPrayers': 'Preghiere e programmi completati',
      'yearDaily': 'Preghiere quotidiane',
      'yearRosaries': 'Rosari completati',
      'yearChaplets': 'Coroncine della Divina Misericordia completate',
      'yearHoly': 'Ore sante completate',
      'yearHolyMinutes': 'Minuti di Ore sante',
      'yearCandles': 'Candele accese per le intenzioni',
      'yearNovenas': 'Giorni di novena pregati',
      'yearFavourite': 'La preghiera a cui sei tornato di più',
      'yearAnswered': 'Intenzioni esaudite',
      'yearJournal': 'Voci del diario',
      'yearMonths': 'Giorni di preghiera per mese',
      'yearShare': 'Crea una scheda da condividere',
      'yearChoose': 'Scegli cosa condividere',
      'yearCard': 'Il mio anno di preghiera: {0}',
      'yearPreview': 'Anteprima',
      'yearShareConfirm': 'Condividi la scheda',
      'yearFull':
          'La scheda è piena. Rimuovi un elemento per aggiungerne un altro.',
      'yearShareFailed': 'Impossibile condividere la scheda. Riprova.',
      'yearNote':
          'I giorni di preghiera includono la cronologia precedente. I conteggi dettagliati sono iniziati con questa versione e comprendono solo la cronologia recente conservata in precedenza.',
    },
  };
}
