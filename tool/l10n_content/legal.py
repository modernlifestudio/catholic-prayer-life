# Generates lib/core/legal_l10n.dart: the privacy policy and the contact page
# in es, fr, pt, it. English lives in lib/core/app_strings.dart.
# Run from src/: python3 tool/l10n_content/legal.py
import json, pathlib
T = {
'privacyPageTitle': ['Política de privacidad', 'Politique de confidentialité', 'Política de privacidade', 'Informativa sulla privacy'],
'privacyPolicyText': ['Política de privacidad – Catholic Prayer Life', 'Politique de confidentialité – Catholic Prayer Life', 'Política de privacidade – Catholic Prayer Life', 'Informativa sulla privacy – Catholic Prayer Life'],
'effective': ['Fecha de entrada en vigor:', 'Date d’entrée en vigueur :', 'Data de entrada em vigor:', 'Data di entrata in vigore:'],
'date': [' 1 de diciembre de 2026', ' 1er décembre 2026', ' 1 de dezembro de 2026', ' 1° dicembre 2026'],
'personalInformation': [
 'Catholic Prayer Life (la App) está publicada por Modern Life (nosotros). Esta política explica cómo trata la App tu información. En resumen: no recogemos tu información personal.',
 'Catholic Prayer Life (l’App) est publiée par Modern Life (nous). Cette politique explique comment l’App traite vos informations. En bref : nous ne collectons pas vos informations personnelles.',
 'O Catholic Prayer Life (a App) é publicado pela Modern Life (nós). Esta política explica como a App trata a sua informação. Em resumo: não recolhemos a sua informação pessoal.',
 'Catholic Prayer Life (l’App) è pubblicata da Modern Life (noi). Questa informativa spiega come l’App tratta le tue informazioni. In breve: non raccogliamo le tue informazioni personali.'],
'summary': ['Resumen', 'Résumé', 'Resumo', 'In sintesi'],
'summaryText': [
 '- La App no requiere cuenta ni inicio de sesión.\n- No recogemos, guardamos en nuestros servidores, vendemos ni compartimos tu información personal.\n- La App no contiene publicidad, analítica ni seguimiento.\n- Todo lo que creas en la App se queda en tu dispositivo.',
 '- L’App ne demande ni compte ni connexion.\n- Nous ne collectons pas vos informations personnelles, ne les stockons pas sur nos serveurs, ne les vendons pas et ne les partageons pas.\n- L’App ne contient ni publicité, ni outil d’analyse, ni suivi.\n- Tout ce que vous créez dans l’App reste sur votre appareil.',
 '- A App não exige conta nem início de sessão.\n- Não recolhemos, guardamos nos nossos servidores, vendemos nem partilhamos a sua informação pessoal.\n- A App não contém publicidade, análise nem rastreamento.\n- Tudo o que cria na App fica no seu dispositivo.',
 '- L’App non richiede un account né un accesso.\n- Non raccogliamo, conserviamo sui nostri server, vendiamo né condividiamo le tue informazioni personali.\n- L’App non contiene pubblicità, analisi né tracciamento.\n- Tutto ciò che crei nell’App resta sul tuo dispositivo.'],
'informationCollect': ['Información que recogemos', 'Informations que nous collectons', 'Informação que recolhemos', 'Informazioni che raccogliamo'],
'informationText': ['No recogemos ninguna información personal a través de la App.', 'Nous ne collectons aucune information personnelle par l’intermédiaire de l’App.', 'Não recolhemos qualquer informação pessoal através da App.', 'Non raccogliamo alcuna informazione personale tramite l’App.'],
'informationStored': ['Información guardada en tu dispositivo', 'Informations stockées sur votre appareil', 'Informação guardada no seu dispositivo', 'Informazioni conservate sul tuo dispositivo'],
'informationStoredText': ['Para funcionar como esperas, la App guarda lo siguiente solo en tu dispositivo:', 'Pour fonctionner comme vous l’attendez, l’App stocke les éléments suivants uniquement sur votre appareil :', 'Para funcionar como espera, a App guarda o seguinte apenas no seu dispositivo:', 'Per funzionare come ti aspetti, l’App conserva quanto segue solo sul tuo dispositivo:'],
'savedPrayers': ['Oraciones guardadas', 'Prières enregistrées', 'Orações guardadas', 'Preghiere salvate'],
'choose': ['– las oraciones que eliges guardar.', '– les prières que vous choisissez d’enregistrer.', '– as orações que escolhe guardar.', '– le preghiere che scegli di salvare.'],
'prayerIntentions': ['Intenciones de oración', 'Intentions de prière', 'Intenções de oração', 'Intenzioni di preghiera'],
'prayerIntentionsText': ['– las intenciones, personas y situaciones que añades. Tú decides qué escribir.', '– les intentions, personnes et situations que vous ajoutez. Vous décidez de ce que vous écrivez.', '– as intenções, pessoas e situações que acrescenta. É você quem decide o que escreve.', '– le intenzioni, le persone e le situazioni che aggiungi. Decidi tu che cosa scrivere.'],
'candle': ['Velas', 'Bougies', 'Velas', 'Candele'],
'candleText': ['– las velas que enciendes y la dedicatoria que añadas', '– les bougies que vous allumez et la dédicace que vous ajoutez', '– as velas que acende e a dedicatória que acrescentar', '– le candele che accendi e la dedica che aggiungi'],
'journalRow': ['Diario y listas', 'Journal et listes', 'Diário e listas', 'Diario ed elenchi'],
'journalRowText': [
 '– tus notas del diario, los nombres que añades de tus difuntos y para la ruleta familiar, y tu avance en las novenas',
 '– vos notes de journal, les noms que vous ajoutez pour vos défunts et pour la roue familiale, et votre progression dans les neuvaines',
 '– as suas notas do diário, os nomes que acrescenta dos seus falecidos e para a roda da família, e o seu progresso nas novenas',
 '– le note del diario, i nomi che aggiungi dei tuoi defunti e per la ruota della famiglia, e il tuo cammino nelle novene'],
'settingText': ['– como la hora de tus recordatorios y tus preferencias', '– comme l’heure de vos rappels et vos préférences', '– como a hora dos lembretes e as suas preferências', '– come l’orario dei promemoria e le tue preferenze'],
'thisInformation': [
 'Esta información nunca se envía ni a nosotros ni a terceros. Permanece en tu dispositivo hasta que la borres en la App o borres la App. Según los ajustes de tu dispositivo, puede incluirse en tus propias copias de seguridad (por ejemplo, iCloud o la copia de seguridad de Google), que controlas tú y Apple o Google según sus propias condiciones.',
 'Ces informations ne nous sont jamais envoyées, ni à aucun tiers. Elles restent sur votre appareil jusqu’à ce que vous les supprimiez dans l’App ou que vous supprimiez l’App. Selon les réglages de votre appareil, elles peuvent figurer dans vos propres sauvegardes (par exemple iCloud ou la sauvegarde Google), qui sont contrôlées par vous et par Apple ou Google selon leurs propres conditions.',
 'Esta informação nunca é enviada para nós nem para terceiros. Fica no seu dispositivo até a apagar na App ou apagar a App. Conforme as definições do dispositivo, pode ser incluída nas suas próprias cópias de segurança (por exemplo, iCloud ou cópia de segurança Google), controladas por si e pela Apple ou pela Google segundo os seus próprios termos.',
 'Queste informazioni non vengono mai inviate a noi né a terzi. Restano sul tuo dispositivo finché non le cancelli nell’App o non elimini l’App. A seconda delle impostazioni del dispositivo, possono essere incluse nei tuoi backup (per esempio iCloud o il backup di Google), che sono gestiti da te e da Apple o Google secondo le loro condizioni.'],
'pleaseRemember': [
 'Recuerda que todo lo que escribes, como nombres o circunstancias personales, se guarda en tu dispositivo, así que quizá quieras protegerlo con un código.',
 'N’oubliez pas que tout ce que vous saisissez, comme des noms ou des situations personnelles, est stocké sur votre appareil ; vous pouvez le protéger par un code.',
 'Lembre-se de que tudo o que escreve, como nomes ou situações pessoais, fica guardado no seu dispositivo; pode querer protegê-lo com um código.',
 'Ricorda che tutto ciò che inserisci, come nomi o situazioni personali, è conservato sul tuo dispositivo; potresti volerlo proteggere con un codice.'],
'notification': ['Notificaciones', 'Notifications', 'Notificações', 'Notifiche'],
'notificationText': [
 'Si decides activar los recordatorios de oración, la App te pide permiso para enviar notificaciones. Los recordatorios son notificaciones locales programadas en tu dispositivo. No usan ningún servicio de notificaciones push y no se nos envía ninguna información sobre ellos. Puedes desactivarlas en cualquier momento en los ajustes del dispositivo.',
 'Si vous choisissez d’activer les rappels de prière, l’App vous demande l’autorisation d’envoyer des notifications. Les rappels sont des notifications locales programmées sur votre appareil. Ils n’utilisent aucun service de notifications push, et aucune information à leur sujet ne nous est envoyée. Vous pouvez désactiver les notifications à tout moment dans les réglages de l’appareil.',
 'Se escolher ativar os lembretes de oração, a App pede autorização para enviar notificações. Os lembretes são notificações locais agendadas no seu dispositivo. Não usam nenhum serviço de notificações push e não nos é enviada qualquer informação sobre eles. Pode desativar as notificações a qualquer momento nas definições do dispositivo.',
 'Se scegli di attivare i promemoria di preghiera, l’App ti chiede il permesso di inviare notifiche. I promemoria sono notifiche locali programmate sul tuo dispositivo. Non usano alcun servizio di notifiche push e nessuna informazione su di essi ci viene inviata. Puoi disattivare le notifiche in qualsiasi momento nelle impostazioni del dispositivo.'],
'sharing': ['Compartir', 'Partage', 'Partilha', 'Condivisione'],
'sharingText': [
 'Si decides compartir una oración con la función de compartir de tu dispositivo, el contenido que eliges pasa a la app o al servicio que selecciones. Esto solo ocurre cuando tú lo inicias, y lo que suceda después se rige por la política de privacidad de esa app o servicio.',
 'Si vous choisissez de partager une prière avec la fonction de partage de votre appareil, le contenu choisi est transmis à l’app ou au service que vous sélectionnez. Cela ne se produit que lorsque vous le lancez, et la suite relève de la politique de confidentialité de cette app ou de ce service.',
 'Se escolher partilhar uma oração com a função de partilha do dispositivo, o conteúdo selecionado é passado para a app ou o serviço que escolher. Isto só acontece quando o inicia, e o que acontece depois rege-se pela política de privacidade dessa app ou serviço.',
 'Se scegli di condividere una preghiera con la funzione di condivisione del dispositivo, il contenuto selezionato passa all’app o al servizio che scegli. Questo avviene solo quando sei tu ad avviarlo, e ciò che accade dopo è regolato dall’informativa sulla privacy di quell’app o servizio.'],
'textSpeech': ['Lectura en voz alta', 'Lecture à voix haute', 'Leitura em voz alta', 'Lettura ad alta voce'],
'textSpeechText': [
 'Si la App ofrece leer una oración en voz alta, utiliza las funciones de voz integradas en tu dispositivo. No recibimos ningún texto ni audio.',
 'Si l’App propose de lire une prière à voix haute, elle utilise les fonctions vocales intégrées à votre appareil. Nous ne recevons aucun texte ni aucun son.',
 'Se a App oferecer ler uma oração em voz alta, usa as funções de voz incorporadas no seu dispositivo. Não recebemos qualquer texto ou áudio.',
 'Se l’App offre di leggere una preghiera ad alta voce, usa le funzioni vocali integrate nel tuo dispositivo. Non riceviamo alcun testo né audio.'],
'purchases': ['Compras', 'Achats', 'Compras', 'Acquisti'],
'purchasesText': [
 'La App se ofrece a través de la App Store de Apple (y, donde esté disponible, de otras tiendas de apps). Los pagos los gestiona por completo la tienda. No recibimos tu nombre, dirección ni datos de pago. Podemos recibir de la tienda informes anónimos y agregados de ventas y descargas. El tratamiento de tu información por parte de la tienda se rige por su propia política de privacidad.',
 'L’App est proposée sur l’App Store d’Apple (et, le cas échéant, sur d’autres boutiques d’applications). Les paiements sont entièrement gérés par la boutique. Nous ne recevons ni votre nom, ni votre adresse, ni vos données de paiement. Nous pouvons recevoir de la boutique des rapports anonymes et agrégés de ventes et de téléchargements. Le traitement de vos informations par la boutique relève de sa propre politique de confidentialité.',
 'A App é disponibilizada através da App Store da Apple (e, quando disponível, de outras lojas de apps). Os pagamentos são tratados inteiramente pela loja. Não recebemos o seu nome, morada nem dados de pagamento. Podemos receber da loja relatórios anónimos e agregados de vendas e descargas. O tratamento da sua informação pela loja rege-se pela sua própria política de privacidade.',
 'L’App è offerta tramite l’App Store di Apple (e, dove disponibili, altri store di app). I pagamenti sono gestiti interamente dallo store. Non riceviamo il tuo nome, il tuo indirizzo né i tuoi dati di pagamento. Possiamo ricevere dallo store report anonimi e aggregati su vendite e download. Il trattamento delle tue informazioni da parte dello store è regolato dalla sua informativa sulla privacy.'],
'thirdParty': ['Servicios de terceros', 'Services tiers', 'Serviços de terceiros', 'Servizi di terze parti'],
'thirdPartyText': [
 'La App no incluye publicidad, analítica ni servicios de seguimiento de terceros. Por sí sola, solo se conecta a internet para dos pequeñas comprobaciones, cada una como máximo una vez al día: para avisarte cuando hay una nueva versión, pregunta a la App Store de Apple cuál es el número de la última versión; y para mantener al día las intenciones de oración mensuales del Papa, descarga un archivo público (intentions.json) de nuestro sitio web, modernlife.studio. Como en cualquier solicitud web, esta descarga permite a modernlife.studio ver la dirección IP de tu dispositivo. No se envía ningún dato personal, y nada de lo que escribes en la App sale de tu dispositivo.',
 'L’App n’inclut aucun service tiers de publicité, d’analyse ou de suivi. D’elle-même, elle ne se connecte à internet que pour deux petites vérifications, chacune au plus une fois par jour : pour vous signaler qu’une nouvelle version est disponible, elle demande à l’App Store d’Apple le numéro de la dernière version ; et pour tenir à jour les intentions de prière mensuelles du Pape, elle télécharge un fichier public (intentions.json) depuis notre site, modernlife.studio. Comme pour toute requête web, ce téléchargement permet à modernlife.studio de voir l’adresse IP de votre appareil. Aucune donnée personnelle n’est envoyée, et rien de ce que vous saisissez dans l’App ne quitte votre appareil.',
 'A App não inclui publicidade, análise nem serviços de rastreamento de terceiros. Por si só, só se liga à internet para duas pequenas verificações, cada uma no máximo uma vez por dia: para lhe dizer quando há uma nova versão, pergunta à App Store da Apple qual é o número da versão mais recente; e para manter atualizadas as intenções de oração mensais do Papa, descarrega um ficheiro público (intentions.json) do nosso site, modernlife.studio. Como em qualquer pedido web, esta transferência permite que o modernlife.studio veja o endereço IP do seu dispositivo. Não é enviado qualquer dado pessoal, e nada do que escreve na App sai do seu dispositivo.',
 'L’App non include pubblicità, analisi né servizi di tracciamento di terze parti. Da sola, si collega a internet solo per due piccoli controlli, ciascuno al massimo una volta al giorno: per avvisarti quando è disponibile una nuova versione, chiede all’App Store di Apple il numero dell’ultima versione; e per tenere aggiornate le intenzioni di preghiera mensili del Papa, scarica un file pubblico (intentions.json) dal nostro sito, modernlife.studio. Come per qualsiasi richiesta web, questo download permette a modernlife.studio di vedere l’indirizzo IP del tuo dispositivo. Non viene inviato alcun dato personale, e nulla di ciò che scrivi nell’App lascia il tuo dispositivo.'],
'childrenPrivacy': ['Privacidad de los menores', 'Confidentialité des enfants', 'Privacidade das crianças', 'Privacy dei minori'],
'childrenPrivacyText': [
 'La App no recoge información personal de nadie, incluidos los menores de 13 años (o de la edad que corresponda en tu país).',
 'L’App ne collecte d’informations personnelles auprès de personne, y compris les enfants de moins de 13 ans (ou de l’âge applicable dans votre pays).',
 'A App não recolhe informação pessoal de ninguém, incluindo crianças com menos de 13 anos (ou a idade aplicável no seu país).',
 'L’App non raccoglie informazioni personali da nessuno, compresi i minori di 13 anni (o dell’età prevista nel tuo Paese).'],
'yourRights': ['Tus derechos', 'Vos droits', 'Os seus direitos', 'I tuoi diritti'],
'yourRightsText': [
 'Como no recogemos ni conservamos tu información personal, no hay por nuestra parte datos personales que consultar, corregir o borrar. Puedes borrar en cualquier momento todo lo que guarda la App eliminando elementos dentro de la App o borrando la App de tu dispositivo. Si tienes una pregunta o una solicitud sobre privacidad, contáctanos con los datos que aparecen más abajo.',
 'Comme nous ne collectons ni ne conservons vos informations personnelles, il n’existe de notre côté aucune donnée personnelle à consulter, corriger ou supprimer. Vous pouvez supprimer à tout moment tout ce que l’App stocke en retirant des éléments dans l’App ou en supprimant l’App de votre appareil. Pour toute question ou demande relative à la confidentialité, contactez-nous avec les coordonnées ci-dessous.',
 'Como não recolhemos nem conservamos a sua informação pessoal, não existem do nosso lado dados pessoais para consultar, corrigir ou apagar. Pode apagar a qualquer momento tudo o que a App guarda, removendo itens na App ou apagando a App do dispositivo. Se tiver uma pergunta ou um pedido sobre privacidade, contacte-nos através dos dados abaixo.',
 'Poiché non raccogliamo né conserviamo le tue informazioni personali, da parte nostra non ci sono dati personali da consultare, correggere o cancellare. Puoi cancellare in qualsiasi momento tutto ciò che l’App conserva eliminando gli elementi nell’App o eliminando l’App dal dispositivo. Per domande o richieste sulla privacy, contattaci ai recapiti qui sotto.'],
'internationalUser': ['Usuarios de otros países', 'Utilisateurs internationaux', 'Utilizadores internacionais', 'Utenti internazionali'],
'internationalUserText': [
 'La App funciona igual en todo el mundo. Como tu información se queda en tu dispositivo, nosotros no la transferimos a otros países.',
 'L’App fonctionne de la même manière partout dans le monde. Comme vos informations restent sur votre appareil, nous ne les transférons pas à l’étranger.',
 'A App funciona da mesma forma em todo o mundo. Como a sua informação fica no seu dispositivo, não a transferimos para outros países.',
 'L’App funziona allo stesso modo in tutto il mondo. Poiché le tue informazioni restano sul tuo dispositivo, non le trasferiamo all’estero.'],
'changesPolicy': ['Cambios en esta política', 'Modifications de cette politique', 'Alterações a esta política', 'Modifiche a questa informativa'],
'changesPolicyText': [
 'Podemos actualizar esta política de vez en cuando, por ejemplo si cambian las funciones de la App. La fecha de entrada en vigor indicada arriba muestra cuándo se actualizó por última vez. Los cambios importantes se reflejarán en la política actualizada y, cuando proceda, en la App.',
 'Nous pouvons mettre à jour cette politique de temps à autre, par exemple si les fonctions de l’App changent. La date d’entrée en vigueur ci-dessus indique la dernière mise à jour. Les changements importants figureront dans la politique mise à jour et, le cas échéant, dans l’App.',
 'Podemos atualizar esta política de tempos a tempos, por exemplo se as funções da App mudarem. A data de entrada em vigor acima indica quando foi atualizada pela última vez. As alterações importantes serão refletidas na política atualizada e, quando adequado, na App.',
 'Possiamo aggiornare questa informativa di tanto in tanto, per esempio se cambiano le funzioni dell’App. La data di entrata in vigore indicata sopra mostra quando è stata aggiornata l’ultima volta. Le modifiche importanti saranno riportate nell’informativa aggiornata e, se opportuno, nell’App.'],
'contact': ['Contacto', 'Contact', 'Contacto', 'Contatti'],
'contactText': [
 'Modern Life\n45 Palmer Road, Sandbach CW11 4EZ, Reino Unido\nCorreo electrónico: hello@modernlife.studio\nWeb: https://modernlife.studio ',
 'Modern Life\n45 Palmer Road, Sandbach CW11 4EZ, Royaume-Uni\nE-mail : hello@modernlife.studio\nSite web : https://modernlife.studio ',
 'Modern Life\n45 Palmer Road, Sandbach CW11 4EZ, Reino Unido\nE-mail: hello@modernlife.studio\nSite: https://modernlife.studio ',
 'Modern Life\n45 Palmer Road, Sandbach CW11 4EZ, Regno Unito\nEmail: hello@modernlife.studio\nSito web: https://modernlife.studio '],
'contactInfo': ['Ponte en contacto', 'Nous contacter', 'Fale connosco', 'Contattaci'],
'aboutQuestion': [
 '¿Tienes una pregunta sobre las apps católicas, los servicios informáticos para parroquias o los libros de Modern Life? Nos encantará saber de ti. Envíanos un correo y te responderemos lo antes posible.',
 'Une question sur les applications catholiques, les services informatiques pour les paroisses ou les livres de Modern Life ? Nous serons heureux de vous lire. Envoyez-nous un e-mail et nous vous répondrons dès que possible.',
 'Tem uma pergunta sobre as apps católicas, os serviços informáticos para paróquias ou os livros da Modern Life? Gostaríamos muito de saber de si. Envie-nos um e-mail e responderemos assim que possível.',
 'Hai una domanda sulle app cattoliche, sui servizi informatici per le parrocchie o sui libri di Modern Life? Ci farà piacere sentirti. Scrivici un’email e ti risponderemo appena possibile.'],
'canHelp': ['En qué podemos ayudarte', 'Comment nous pouvons vous aider', 'Como podemos ajudar', 'Come possiamo aiutarti'],
'catholicApps': ['Apps católicas', 'Applications catholiques', 'Apps católicas', 'App cattoliche'],
'catholicAppText': [
 'Preguntas sobre Catholic Prayer Life y nuestras otras apps: funciones, ayuda y sugerencias.',
 'Questions sur Catholic Prayer Life et nos autres applications : fonctions, assistance et suggestions.',
 'Perguntas sobre o Catholic Prayer Life e as nossas outras apps: funções, apoio e sugestões.',
 'Domande su Catholic Prayer Life e sulle nostre altre app: funzioni, assistenza e suggerimenti.'],
'churchServices': ['Servicios informáticos para parroquias', 'Services informatiques pour les paroisses', 'Serviços informáticos para paróquias', 'Servizi informatici per le parrocchie'],
'churchServicesText': [
 'Consultas de parroquias y diócesis sobre webs, retransmisiones en directo, donativos digitales y auditorías tecnológicas parroquiales.',
 'Demandes des paroisses et diocèses concernant les sites web, la diffusion en direct, les dons en ligne et les audits informatiques paroissiaux.',
 'Pedidos de paróquias e dioceses sobre sites, transmissões em direto, donativos digitais e auditorias tecnológicas paroquiais.',
 'Richieste di parrocchie e diocesi su siti web, dirette streaming, offerte digitali e verifiche informatiche parrocchiali.'],
'books': ['Libros', 'Livres', 'Livros', 'Libri'],
'booksText': [
 'Preguntas sobre nuestros libros, disponibilidad, pedidos al por mayor o ejemplares para prensa y reseñas.',
 'Questions sur nos livres, leur disponibilité, les commandes en nombre ou les exemplaires pour la presse et les critiques.',
 'Perguntas sobre os nossos livros, disponibilidade, encomendas em quantidade ou exemplares para imprensa e críticas.',
 'Domande sui nostri libri, disponibilità, ordini in quantità o copie per stampa e recensioni.'],
'preferWrite': ['¿Prefieres escribirnos directamente?', 'Vous préférez écrire directement ?', 'Prefere escrever diretamente?', 'Preferisci scriverci direttamente?'],
'preferWriteText': [
 'El correo electrónico es la mejor forma de contactarnos. Leemos todos los mensajes y respondemos lo antes posible.',
 'L’e-mail est le meilleur moyen de nous joindre. Nous lisons chaque message et répondons aussi vite que possible.',
 'O e-mail é a melhor forma de nos contactar. Lemos todas as mensagens e respondemos o mais depressa possível.',
 'L’email è il modo migliore per raggiungerci. Leggiamo ogni messaggio e rispondiamo il prima possibile.'],
}
# 1.2.1: Sync with iCloud.
T.update({'date': [' 6 de diciembre de 2026', ' 6 décembre 2026', ' 6 de dezembro de 2026', ' 6 dicembre 2026'], 'summaryText': ['- La App no requiere cuenta ni inicio de sesión.\n- No recogemos, guardamos en nuestros servidores, vendemos ni compartimos tu información personal.\n- La App no contiene publicidad, analítica ni seguimiento.\n- Todo lo que creas en la App se queda en tu dispositivo y, si «Sincronizar con iCloud» está activado, en tu propia cuenta de iCloud.', '- L’App ne demande ni compte ni connexion.\n- Nous ne collectons pas vos informations personnelles, ne les stockons pas sur nos serveurs, ne les vendons pas et ne les partageons pas.\n- L’App ne contient ni publicité, ni outil d’analyse, ni suivi.\n- Tout ce que vous créez dans l’App reste sur votre appareil et, si « Synchroniser avec iCloud » est activé, dans votre propre compte iCloud.', '- A App não exige conta nem início de sessão.\n- Não recolhemos, guardamos nos nossos servidores, vendemos nem partilhamos a sua informação pessoal.\n- A App não contém publicidade, análise nem rastreamento.\n- Tudo o que cria na App fica no seu dispositivo e, se «Sincronizar com o iCloud» estiver ativado, na sua própria conta iCloud.', '- L’App non richiede un account né un accesso.\n- Non raccogliamo, conserviamo sui nostri server, vendiamo né condividiamo le tue informazioni personali.\n- L’App non contiene pubblicità, analisi né tracciamento.\n- Tutto ciò che crei nell’App resta sul tuo dispositivo e, se «Sincronizza con iCloud» è attivo, nel tuo account iCloud.'], 'informationStoredText': ['Para funcionar como esperas, la App guarda lo siguiente en tu dispositivo y, si «Sincronizar con iCloud» está activado, en tu propia cuenta de iCloud:', 'Pour fonctionner comme vous l’attendez, l’App stocke les éléments suivants sur votre appareil et, si « Synchroniser avec iCloud » est activé, dans votre propre compte iCloud :', 'Para funcionar como espera, a App guarda o seguinte no seu dispositivo e, se «Sincronizar com o iCloud» estiver ativado, na sua própria conta iCloud:', 'Per funzionare come ti aspetti, l’App conserva quanto segue sul tuo dispositivo e, se «Sincronizza con iCloud» è attivo, nel tuo account iCloud:'], 'thisInformation': ['Esta información nunca se envía ni a nosotros ni a terceros. Si «Sincronizar con iCloud» está activado (lo está salvo que lo desactives en Ajustes), tus oraciones guardadas, intenciones, velas, notas, nombres de la familia y diario también se guardan en tu propia cuenta de iCloud mediante el almacenamiento clave-valor de iCloud de Apple, para que vuelvan en un iPhone nuevo o si reinstalas la App. Nosotros no podemos ver esa copia ni acceder a ella; Apple la guarda según sus propias condiciones. Desactiva «Sincronizar con iCloud» para dejar de sincronizar. Por lo demás, la información permanece en tu dispositivo hasta que la borres en la App o borres la App. Según los ajustes de tu dispositivo, también puede incluirse en tus propias copias de seguridad (por ejemplo, iCloud o la copia de seguridad de Google), que controlas tú y Apple o Google según sus propias condiciones.', 'Ces informations ne nous sont jamais envoyées, ni à aucun tiers. Si « Synchroniser avec iCloud » est activé (c’est le cas sauf si vous le désactivez dans les Réglages), vos prières enregistrées, intentions, bougies, notes, noms de la famille et journal sont aussi conservés dans votre propre compte iCloud grâce au stockage clé-valeur iCloud d’Apple, afin de les retrouver sur un nouvel iPhone ou après avoir réinstallé l’App. Nous ne pouvons ni voir ni consulter cette copie ; Apple la conserve selon ses propres conditions. Désactivez « Synchroniser avec iCloud » pour arrêter la synchronisation. Pour le reste, les informations restent sur votre appareil jusqu’à ce que vous les supprimiez dans l’App ou que vous supprimiez l’App. Selon les réglages de votre appareil, elles peuvent aussi figurer dans vos propres sauvegardes (par exemple iCloud ou la sauvegarde Google), qui sont contrôlées par vous et par Apple ou Google selon leurs propres conditions.', 'Esta informação nunca é enviada para nós nem para terceiros. Se «Sincronizar com o iCloud» estiver ativado (está, a menos que o desative nas Definições), as suas orações guardadas, intenções, velas, notas, nomes da família e diário são também guardados na sua própria conta iCloud através do armazenamento chave-valor do iCloud da Apple, para que voltem num iPhone novo ou depois de reinstalar a App. Nós não podemos ver nem aceder a essa cópia; a Apple guarda-a segundo os seus próprios termos. Desative «Sincronizar com o iCloud» para deixar de sincronizar. De resto, a informação fica no seu dispositivo até a apagar na App ou apagar a App. Conforme as definições do dispositivo, pode também ser incluída nas suas próprias cópias de segurança (por exemplo, iCloud ou cópia de segurança Google), controladas por si e pela Apple ou pela Google segundo os seus próprios termos.', 'Queste informazioni non vengono mai inviate a noi né a terzi. Se «Sincronizza con iCloud» è attivo (lo è, a meno che tu non lo disattivi nelle Impostazioni), le preghiere salvate, le intenzioni, le candele, le note, i nomi della famiglia e il diario sono conservati anche nel tuo account iCloud tramite l’archivio chiave-valore di iCloud di Apple, così li ritrovi su un nuovo iPhone o dopo aver reinstallato l’App. Noi non possiamo vedere né consultare questa copia; Apple la conserva secondo le proprie condizioni. Disattiva «Sincronizza con iCloud» per interrompere la sincronizzazione. Per il resto, le informazioni restano sul tuo dispositivo finché non le cancelli nell’App o non elimini l’App. A seconda delle impostazioni del dispositivo, possono essere incluse anche nei tuoi backup (per esempio iCloud o il backup di Google), che sono gestiti da te e da Apple o Google secondo le loro condizioni.']})
L = ['es', 'fr', 'pt', 'it']
for k, v in T.items():
    assert len(v) == 4, k
def q(s): return json.dumps(s, ensure_ascii=False).replace('$', '\\$')
out = ['// GENERATED by tool/l10n_content/legal.py; do not edit by hand.',
       '// The privacy policy and contact page in es, fr, pt, it (English is in',
       '// app_strings.dart).', '',
       'const Map<String, Map<String, String>> legalL10n = <String, Map<String, String>>{']
for i, l in enumerate(L):
    out.append(f"  '{l}': <String, String>{{")
    for k, v in T.items():
        out.append(f"    '{k}': {q(v[i])},")
    out.append('  },')
out.append('};')
pathlib.Path('lib/core/legal_l10n.dart').write_text('\n'.join(out) + '\n')
en = json.load(open('/tmp/legal_en.json')) if pathlib.Path('/tmp/legal_en.json').exists() else {}
missing = [k for k in en if k not in T]
print(len(T), 'keys; missing', missing)
