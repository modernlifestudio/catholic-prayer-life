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
    },
  };
}
