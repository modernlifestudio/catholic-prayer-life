import '../data/journeys.dart';

/// Lent 2027. Each entry follows the liturgical calendar, so a person who
/// joins late still prays with the Church on the same day.
class LentJourney {
  const LentJourney._();

  static const JourneySource fastingSource = JourneySource(
    reference: <String, String>{"en": "United States Conference of Catholic Bishops: Fast and Abstinence", "es": "Conferencia de Obispos Católicos de Estados Unidos: ayuno y abstinencia", "fr": "Conférence des évêques catholiques des États-Unis : jeûne et abstinence", "pt": "Conferência dos Bispos Católicos dos Estados Unidos: jejum e abstinência", "it": "Conferenza dei Vescovi Cattolici degli Stati Uniti: digiuno e astinenza"},
    url:
        'https://www.usccb.org/prayer-and-worship/liturgical-year-and-calendar/lent/catholic-information-on-lenten-fast-and-abstinence',
    quote: <String, String>{"en": "“Fridays during Lent are obligatory days of abstinence.”", "es": "«Los viernes de Cuaresma son días obligatorios de abstinencia».", "fr": "« Les vendredis de Carême sont des jours obligatoires d’abstinence. »", "pt": "«As sextas-feiras da Quaresma são dias obrigatórios de abstinência.»", "it": "«I venerdì di Quaresima sono giorni obbligatori di astinenza»."},
  );

  static const JourneySource canonSource = JourneySource(
    reference: <String, String>{"en": "Code of Canon Law 1249–1253", "es": "Código de Derecho Canónico 1249–1253", "fr": "Code de droit canonique 1249–1253", "pt": "Código de Direito Canónico 1249–1253", "it": "Codice di Diritto Canonico 1249–1253"},
    url:
        'https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann1244-1253_en.html',
  );

  static final JourneyDefinition lent = JourneyDefinition(
    id: 'lent',
    title: <String, String>{"en": "40 Days of Lent", "es": "40 días de Cuaresma", "fr": "40 jours de Carême", "pt": "40 dias de Quaresma", "it": "40 giorni di Quaresima"},
    summary: <String, String>{"en": "A daily reflection and prayer from Ash Wednesday to Easter", "es": "Una reflexión y una oración diarias desde el Miércoles de Ceniza hasta la Pascua", "fr": "Une réflexion et une prière quotidiennes du mercredi des Cendres à Pâques", "pt": "Uma reflexão e uma oração diárias da Quarta-feira de Cinzas à Páscoa", "it": "Una riflessione e una preghiera quotidiane dal Mercoledì delle Ceneri a Pasqua"},
    intro: <String, String>{"en": "Walk with the Church from Ash Wednesday, 10 February 2027, to Easter Sunday, 28 March 2027. Each day offers a short reflection and prayer, following the Church’s calendar. Sundays are days of rest from Lenten fasting, with a reflection of their own. If you start late or miss a day, join today where the Church is praying. Your first seven days of prayer are free; the rest of the journey is included with Complete.", "es": "Camina con la Iglesia desde el Miércoles de Ceniza, 10 de febrero de 2027, hasta el Domingo de Pascua, 28 de marzo de 2027. Cada día ofrece una breve reflexión y una oración, siguiendo el calendario de la Iglesia. Los domingos son días de descanso del ayuno cuaresmal y tienen su propia reflexión. Si empiezas tarde o dejas pasar un día, únete hoy a la oración de la Iglesia. Tus primeros siete días de oración son gratis; el resto del itinerario está incluido en Complete.", "fr": "Marchez avec l’Église du mercredi des Cendres, 10 février 2027, au dimanche de Pâques, 28 mars 2027. Chaque jour propose une courte réflexion et une prière, selon le calendrier de l’Église. Le dimanche interrompt le jeûne du Carême et offre une réflexion qui lui est propre. Si vous commencez tard ou si vous laissez passer un jour, unissez-vous aujourd’hui à la prière de l’Église. Vos sept premiers jours de prière sont gratuits ; le reste du parcours est inclus dans Complete.", "pt": "Caminhe com a Igreja desde a Quarta-feira de Cinzas, 10 de fevereiro de 2027, até ao Domingo de Páscoa, 28 de março de 2027. Cada dia oferece uma breve reflexão e uma oração, segundo o calendário da Igreja. Aos domingos interrompe-se o jejum quaresmal e há uma reflexão própria. Se começar mais tarde ou deixar passar um dia, junte-se hoje à oração da Igreja. Os seus primeiros sete dias de oração são grátis; o resto do caminho está incluído no Complete.", "it": "Cammina con la Chiesa dal Mercoledì delle Ceneri, 10 febbraio 2027, alla Domenica di Pasqua, 28 marzo 2027. Ogni giorno offre una breve riflessione e una preghiera, seguendo il calendario della Chiesa. Le domeniche sono giorni di riposo dal digiuno quaresimale e hanno una riflessione propria. Se inizi in ritardo o salti un giorno, unisciti oggi alla preghiera della Chiesa. I tuoi primi sette giorni di preghiera sono gratuiti; il resto del percorso è incluso in Complete."},
    completion: <String, String>{"en": "You have prayed with the Church through Lent and into the joy of Easter. May the peace of the risen Christ remain with you.", "es": "Has rezado con la Iglesia durante la Cuaresma hasta llegar a la alegría de la Pascua. Que la paz de Cristo resucitado permanezca contigo.", "fr": "Vous avez prié avec l’Église pendant le Carême jusqu’à la joie de Pâques. Que la paix du Christ ressuscité demeure avec vous.", "pt": "Rezou com a Igreja durante a Quaresma até à alegria da Páscoa. Que a paz de Cristo ressuscitado permaneça consigo.", "it": "Hai pregato con la Chiesa durante la Quaresima fino alla gioia della Pasqua. La pace di Cristo risorto rimanga con te."},
    reminderBase: 9920,
    reminderCapacity: 40,
    availableFrom: DateTime(2027, 2, 10),
    availableUntil: DateTime(2027, 3, 28),
    offerFrom: DateTime(2027, 2, 3),
    restWeekdays: const <int>{DateTime.sunday},
    calendarBased: true,
    freeDays: 7,
    source: JourneySource(
      reference: <String, String>{"en": "Catechism of the Catholic Church 540", "es": "Catecismo de la Iglesia Católica 540", "fr": "Catéchisme de l’Église catholique 540", "pt": "Catecismo da Igreja Católica 540", "it": "Catechismo della Chiesa Cattolica 540"},
      url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
      quote: <String, String>{"en": "“forty days of Lent”", "es": "«cuarenta días de Cuaresma»", "fr": "« quarante jours de Carême »", "pt": "«quarenta dias da Quaresma»", "it": "«quaranta giorni di Quaresima»"},
    ),
    additionalSources: const <JourneySource>[canonSource, fastingSource],
    optionPrompt: <String, String>{"en": "Choose a practice for Lent", "es": "Elige una práctica para la Cuaresma", "fr": "Choisissez une pratique pour le Carême", "pt": "Escolha uma prática para a Quaresma", "it": "Scegli una pratica per la Quaresima"},
    options: <JourneyOption>[
      JourneyOption(
        id: 'prayer',
        label: <String, String>{"en": "One prayer each day", "es": "Una oración cada día", "fr": "Une prière chaque jour", "pt": "Uma oração por dia", "it": "Una preghiera ogni giorno"},
        prayer: <String, String>{"en": "Lord, keep me faithful to our daily time together.", "es": "Señor, hazme fiel a nuestro encuentro diario.", "fr": "Seigneur, garde-moi fidèle à notre rendez-vous quotidien.", "pt": "Senhor, conserva-me fiel ao nosso encontro diário.", "it": "Signore, mantienimi fedele al nostro incontro quotidiano."},
      ),
      JourneyOption(
        id: 'fasting',
        label: <String, String>{"en": "A small act of self-denial", "es": "Un pequeño acto de renuncia", "fr": "Un petit renoncement", "pt": "Um pequeno ato de renúncia", "it": "Una piccola rinuncia"},
        prayer: <String, String>{"en": "Lord, receive what I give up today, and free my heart to love you.", "es": "Señor, recibe lo que hoy dejo y libera mi corazón para amarte.", "fr": "Seigneur, reçois ce à quoi je renonce aujourd’hui et libère mon cœur pour que je t’aime.", "pt": "Senhor, recebe aquilo a que hoje renuncio e liberta o meu coração para te amar.", "it": "Signore, accogli ciò a cui rinuncio oggi e libera il mio cuore perché ti ami."},
      ),
      JourneyOption(
        id: 'kindness',
        label: <String, String>{"en": "A daily act of kindness", "es": "Un acto de bondad cada día", "fr": "Un geste de bonté chaque jour", "pt": "Um gesto de bondade por dia", "it": "Un gesto di bontà ogni giorno"},
        prayer: <String, String>{"en": "Lord, help me to show your kindness to someone today.", "es": "Señor, ayúdame a mostrar hoy tu bondad a alguien.", "fr": "Seigneur, aide-moi à montrer ta bonté à quelqu’un aujourd’hui.", "pt": "Senhor, ajuda-me a mostrar hoje a tua bondade a alguém.", "it": "Signore, aiutami a mostrare oggi la tua bontà a qualcuno."},
      ),
    ],
    days: <JourneyDay>[
      JourneyDay(
        title: <String, String>{"en": "A change of heart", "es": "Un cambio de corazón", "fr": "Un cœur renouvelé", "pt": "Uma mudança de coração", "it": "Un cambiamento del cuore"},
        reflection: <String, String>{"en": "Ashes are a visible sign, but Lent begins within. Before choosing what to give up, ask God which part of your heart needs to turn back to him. Today is Ash Wednesday, a day of fasting and abstinence. Follow the guidance of your bishops; if illness or another valid reason prevents you from fasting, offer another act of penance.", "es": "La ceniza es un signo visible, pero la Cuaresma comienza en nuestro interior. Antes de elegir a qué vas a renunciar, pregunta a Dios qué parte de tu corazón necesita volver a él. Hoy es Miércoles de Ceniza, día de ayuno y abstinencia. Sigue la orientación de tus obispos; si una enfermedad u otra razón válida te impide ayunar, ofrece otro acto de penitencia.", "fr": "Les cendres sont un signe visible, mais le Carême commence à l’intérieur de nous. Avant de choisir à quoi renoncer, demandez à Dieu quelle part de votre cœur a besoin de revenir à lui. Aujourd’hui, c’est le mercredi des Cendres, jour de jeûne et d’abstinence. Suivez les indications de vos évêques ; si la maladie ou une autre raison valable vous empêche de jeûner, offrez un autre acte de pénitence.", "pt": "A cinza é um sinal visível, mas a Quaresma começa no nosso interior. Antes de escolher a que vai renunciar, pergunte a Deus que parte do seu coração precisa de voltar para Ele. Hoje é Quarta-feira de Cinzas, dia de jejum e abstinência. Siga as orientações dos seus bispos; se a doença ou outra razão válida o impedir de jejuar, ofereça outro ato de penitência.", "it": "Le ceneri sono un segno visibile, ma la Quaresima comincia dentro di noi. Prima di scegliere a cosa rinunciare, chiedi a Dio quale parte del tuo cuore ha bisogno di tornare a lui. Oggi è il Mercoledì delle Ceneri, giorno di digiuno e astinenza. Segui le indicazioni dei tuoi vescovi; se una malattia o un altro motivo valido ti impedisce di digiunare, offri un altro atto di penitenza."},
        prayer: <String, String>{"en": "Merciful Father, give me a new heart. Receive this small beginning, and lead me closer to you.", "es": "Padre misericordioso, dame un corazón nuevo. Recibe este pequeño comienzo y acércame a ti.", "fr": "Père miséricordieux, donne-moi un cœur nouveau. Reçois ce petit commencement et conduis-moi plus près de toi.", "pt": "Pai misericordioso, dá-me um coração novo. Recebe este pequeno começo e aproxima-me de ti.", "it": "Padre misericordioso, donami un cuore nuovo. Accogli questo piccolo inizio e conducimi più vicino a te."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1430", "es": "Catecismo de la Iglesia Católica 1430", "fr": "Catéchisme de l’Église catholique 1430", "pt": "Catecismo da Igreja Católica 1430", "it": "Catechismo della Chiesa Cattolica 1430"},
          url: "https://www.vatican.va/archive/ENG0015/__P4A.HTM",
          quote: <String, String>{"en": "“the conversion of the heart”", "es": "«la conversión del corazón»", "fr": "« la conversion du cœur »", "pt": "«a conversão do coração»", "it": "«la conversione del cuore»"},
        ),
        label: <String, String>{"en": "Fasting and abstinence", "es": "Ayuno y abstinencia", "fr": "Jeûne et abstinence", "pt": "Jejum e abstinência", "it": "Digiuno e astinenza"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Prayer, fasting and giving", "es": "Oración, ayuno y limosna", "fr": "Prière, jeûne et aumône", "pt": "Oração, jejum e esmola", "it": "Preghiera, digiuno ed elemosina"},
        reflection: <String, String>{"en": "The Church offers three practices that belong together: prayer turns us towards God, fasting teaches us self-discipline, and almsgiving opens our hands to others. Choose one modest, realistic way to practise each of them this Lent.", "es": "La Iglesia ofrece tres prácticas que van unidas: la oración nos vuelve hacia Dios, el ayuno nos enseña a dominarnos y la limosna nos abre las manos a los demás. Elige una manera sencilla y realista de practicar cada una durante esta Cuaresma.", "fr": "L’Église propose trois pratiques qui vont ensemble : la prière nous tourne vers Dieu, le jeûne nous apprend la maîtrise de soi et l’aumône ouvre nos mains aux autres. Choisissez une manière simple et réaliste de pratiquer chacune d’elles pendant ce Carême.", "pt": "A Igreja oferece três práticas que andam unidas: a oração volta-nos para Deus, o jejum ensina-nos a dominar-nos e a esmola abre as nossas mãos aos outros. Escolha uma forma simples e realista de praticar cada uma delas nesta Quaresma.", "it": "La Chiesa offre tre pratiche che vanno insieme: la preghiera ci rivolge a Dio, il digiuno ci insegna il dominio di sé e l’elemosina apre le nostre mani agli altri. Scegli un modo semplice e realistico di praticare ciascuna di esse in questa Quaresima."},
        prayer: <String, String>{"en": "Lord, help me to pray faithfully, to live more simply and to share generously. Amen.", "es": "Señor, ayúdame a rezar con fidelidad, a vivir con mayor sencillez y a compartir con generosidad. Amén.", "fr": "Seigneur, aide-moi à prier fidèlement, à vivre plus simplement et à partager généreusement. Amen.", "pt": "Senhor, ajuda-me a rezar com fidelidade, a viver com mais simplicidade e a partilhar com generosidade. Ámen.", "it": "Signore, aiutami a pregare fedelmente, a vivere con più semplicità e a condividere con generosità. Amen."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1434", "es": "Catecismo de la Iglesia Católica 1434", "fr": "Catéchisme de l’Église catholique 1434", "pt": "Catecismo da Igreja Católica 1434", "it": "Catechismo della Chiesa Cattolica 1434"},
          url: "https://www.vatican.va/archive/ENG0015/__P4B.HTM",
          quote: <String, String>{"en": "“fasting, prayer, and almsgiving”", "es": "«el ayuno, la oración y la limosna»", "fr": "« le jeûne, la prière et l’aumône »", "pt": "«o jejum, a oração e a esmola»", "it": "«il digiuno, la preghiera e l’elemosina»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Remembering the Cross", "es": "Recordando la Cruz", "fr": "En mémoire de la Croix", "pt": "Recordar a Cruz", "it": "Ricordando la Croce"},
        reflection: <String, String>{"en": "Fridays recall the death of the Lord. Pray the Stations of the Cross today, at your parish or quietly at home. If you pray alone, pause at a few stations and imagine walking beside Jesus. Consider how much he accepted out of love for us.", "es": "Los viernes recuerdan la muerte del Señor. Reza hoy el Viacrucis, en tu parroquia o en la tranquilidad de tu casa. Si rezas a solas, detente en algunas estaciones e imagina que caminas junto a Jesús. Considera cuánto aceptó sufrir por amor a nosotros.", "fr": "Les vendredis rappellent la mort du Seigneur. Priez aujourd’hui le chemin de croix, dans votre paroisse ou dans le calme de votre maison. Si vous priez dans la solitude, arrêtez-vous à quelques stations et imaginez que vous marchez auprès de Jésus. Considérez tout ce qu’il a accepté par amour pour nous.", "pt": "As sextas-feiras recordam a morte do Senhor. Reze hoje a Via-Sacra, na sua paróquia ou na tranquilidade da sua casa. Se rezar sem companhia, detenha-se em algumas estações e imagine que caminha ao lado de Jesus. Considere tudo o que Ele aceitou por amor de nós.", "it": "I venerdì ricordano la morte del Signore. Prega oggi la Via Crucis, nella tua parrocchia o nella tranquillità della tua casa. Se preghi in solitudine, soffermati su alcune stazioni e immagina di camminare accanto a Gesù. Considera quanto ha accettato per amore nostro."},
        prayer: <String, String>{"en": "Jesus, I walk with you on the way of the Cross. Help me to recognise your love and to follow you.", "es": "Jesús, camino contigo por el camino de la Cruz. Ayúdame a reconocer tu amor y a seguirte.", "fr": "Jésus, je marche avec toi sur le chemin de la Croix. Aide-moi à reconnaître ton amour et à te suivre.", "pt": "Jesus, caminho contigo pela via da Cruz. Ajuda-me a reconhecer o teu amor e a seguir-te.", "it": "Gesù, cammino con te sulla via della Croce. Aiutami a riconoscere il tuo amore e a seguirti."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1674", "es": "Catecismo de la Iglesia Católica 1674", "fr": "Catéchisme de l’Église catholique 1674", "pt": "Catecismo da Igreja Católica 1674", "it": "Catechismo della Chiesa Cattolica 1674"},
          url: "https://www.vatican.va/archive/ENG0015/__P58.HTM",
          quote: <String, String>{"en": "“the stations of the cross”", "es": "«el viacrucis»", "fr": "« le chemin de croix »", "pt": "«a via-sacra»", "it": "«la via crucis»"},
        ),
        label: <String, String>{"en": "Friday abstinence · Stations of the Cross", "es": "Abstinencia de viernes · Viacrucis", "fr": "Abstinence du vendredi · Chemin de croix", "pt": "Abstinência de sexta-feira · Via-Sacra", "it": "Astinenza del venerdì · Via Crucis"},
      ),
      JourneyDay(
        title: <String, String>{"en": "With Mary in trust", "es": "Con María, en confianza", "fr": "Avec Marie, dans la confiance", "pt": "Com Maria, na confiança", "it": "Con Maria, nella fiducia"},
        reflection: <String, String>{"en": "When the angel announced that she would bear the Son of God, Mary trusted what God had promised. Saturdays are a fitting time to remember her. Bring God one worry today, and ask for the grace to respond with her willingness.", "es": "Cuando el ángel le anunció que daría a luz al Hijo de Dios, María confió en lo que Dios había prometido. Los sábados son un buen momento para recordarla. Lleva hoy a Dios una preocupación y pídele la gracia de responder con la misma disposición que ella.", "fr": "Lorsque l’ange annonça à Marie qu’elle porterait le Fils de Dieu, elle se fia à la promesse de Dieu. Le samedi est un jour propice pour se souvenir d’elle. Confiez aujourd’hui un souci à Dieu et demandez la grâce de répondre avec la même disponibilité qu’elle.", "pt": "Quando o anjo anunciou a Maria que daria à luz o Filho de Deus, ela confiou naquilo que Deus tinha prometido. Os sábados são um bom momento para a recordar. Leve hoje a Deus uma preocupação e peça a graça de responder com a mesma disponibilidade de Maria.", "it": "Quando l’angelo annunciò a Maria che avrebbe dato alla luce il Figlio di Dio, ella si fidò di ciò che Dio aveva promesso. Il sabato è un momento adatto per ricordarla. Porta oggi a Dio una preoccupazione e chiedi la grazia di rispondere con la stessa disponibilità di Maria."},
        prayer: <String, String>{"en": "Holy Mary, pray for me. Lord, teach me to trust your promises when I cannot see the way ahead.", "es": "Santa María, ruega por mí. Señor, enséñame a confiar en tus promesas cuando no vea el camino que tengo delante.", "fr": "Sainte Marie, prie pour moi. Seigneur, apprends-moi à me fier à tes promesses lorsque je ne vois pas le chemin à suivre.", "pt": "Santa Maria, rogai por mim. Senhor, ensina-me a confiar nas tuas promessas quando não vejo o caminho à minha frente.", "it": "Santa Maria, prega per me. Signore, insegnami a fidarmi delle tue promesse quando non vedo la strada davanti a me."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 494", "es": "Catecismo de la Iglesia Católica 494", "fr": "Catéchisme de l’Église catholique 494", "pt": "Catecismo da Igreja Católica 494", "it": "Catechismo della Chiesa Cattolica 494"},
          url: "https://www.vatican.va/archive/ENG0015/__P1K.HTM",
          quote: <String, String>{"en": "“with God nothing will be impossible”", "es": "«para Dios nada hay imposible»", "fr": "« rien n’est impossible à Dieu »", "pt": "«a Deus nada é impossível»", "it": "«nulla è impossibile a Dio»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "God calls first", "es": "Dios llama primero", "fr": "Dieu appelle le premier", "pt": "Deus chama primeiro", "it": "Dio chiama per primo"},
        reflection: <String, String>{"en": "You do not have to make yourself perfect before you pray. God is already seeking you, even when you feel distant from him. Your prayer is an answer to his love. Begin by simply being present to him for a moment.", "es": "No tienes que hacerte perfecto antes de rezar. Dios ya te busca, incluso cuando te sientes lejos de él. Tu oración es una respuesta a su amor. Comienza sencillamente por estar en su presencia un momento.", "fr": "Vous n’avez pas besoin de devenir parfait avant de prier. Dieu vous cherche déjà, même lorsque vous vous sentez loin de lui. Votre prière est une réponse à son amour. Commencez simplement par vous tenir un instant en sa présence.", "pt": "Não precisa de se tornar perfeito antes de rezar. Deus já está à sua procura, mesmo quando se sente longe d’Ele. A sua oração é uma resposta ao amor de Deus. Comece simplesmente por estar um momento na sua presença.", "it": "Non devi renderti perfetto prima di pregare. Dio ti sta già cercando, anche quando ti senti lontano da lui. La tua preghiera è una risposta al suo amore. Comincia semplicemente stando un momento alla sua presenza."},
        prayer: <String, String>{"en": "Father, thank you for calling me. Here I am; help me to listen and to answer.", "es": "Padre, gracias por llamarme. Aquí estoy; ayúdame a escuchar y a responder.", "fr": "Père, merci de m’appeler. Me voici ; aide-moi à écouter et à répondre.", "pt": "Pai, obrigado por me chamares. Eis-me aqui; ajuda-me a escutar e a responder.", "it": "Padre, grazie perché mi chiami. Eccomi; aiutami ad ascoltare e a rispondere."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2567", "es": "Catecismo de la Iglesia Católica 2567", "fr": "Catéchisme de l’Église catholique 2567", "pt": "Catecismo da Igreja Católica 2567", "it": "Catechismo della Chiesa Cattolica 2567"},
          url: "https://www.vatican.va/archive/ENG0015/__P90.HTM",
          quote: <String, String>{"en": "“God calls man first.”", "es": "«Dios llama primero al hombre».", "fr": "« Dieu appelle l’homme le premier. »", "pt": "«Deus chama primeiro o ser humano.»", "it": "«Dio chiama per primo l’uomo»."},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Making time for God", "es": "Hacer tiempo para Dios", "fr": "Prendre du temps pour Dieu", "pt": "Reservar tempo para Deus", "it": "Trovare il tempo per Dio"},
        reflection: <String, String>{"en": "A quiet moment rarely appears by itself. Choose a regular time and place for prayer, however short, and keep to it even on days when prayer feels dry. Faithfulness matters more than strong feelings.", "es": "Un momento de silencio rara vez aparece por sí solo. Elige una hora y un lugar habituales para rezar, aunque sea poco tiempo, y mantenlos incluso los días en que la oración te resulte árida. La fidelidad importa más que los sentimientos intensos.", "fr": "Un moment de calme se présente rarement de lui-même. Choisissez une heure et un lieu réguliers pour prier, même brièvement, et gardez-les même les jours où la prière vous semble aride. La fidélité compte davantage que l’intensité des sentiments.", "pt": "Um momento de sossego raramente aparece por si só. Escolha uma hora e um lugar habituais para rezar, por pouco tempo que seja, e mantenha-os mesmo nos dias em que a oração lhe parecer árida. A fidelidade importa mais do que os sentimentos intensos.", "it": "Un momento di quiete raramente si presenta da solo. Scegli un orario e un luogo abituali per pregare, anche per poco, e mantienili anche nei giorni in cui la preghiera ti sembra arida. La fedeltà conta più dell’intensità dei sentimenti."},
        prayer: <String, String>{"en": "Lord Jesus, I give you this time. When I am distracted or weary, bring my attention back to you.", "es": "Señor Jesús, te doy este tiempo. Cuando me distraiga o me canse, vuelve a dirigir mi atención hacia ti.", "fr": "Seigneur Jésus, je te donne ce temps. Quand je suis distrait ou fatigué, ramène mon attention vers toi.", "pt": "Senhor Jesus, dou-te este tempo. Quando me distrair ou estiver com cansaço, volta a minha atenção para ti.", "it": "Signore Gesù, ti dono questo tempo. Quando sono distratto o stanco, riporta la mia attenzione a te."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2710", "es": "Catecismo de la Iglesia Católica 2710", "fr": "Catéchisme de l’Église catholique 2710", "pt": "Catecismo da Igreja Católica 2710", "it": "Catechismo della Chiesa Cattolica 2710"},
          url: "https://www.vatican.va/archive/ENG0015/__P9M.HTM",
          quote: <String, String>{"en": "“makes time for the Lord”", "es": "«dedica tiempo al Señor»", "fr": "« prend du temps pour le Seigneur »", "pt": "«reserva tempo para o Senhor»", "it": "«trova il tempo per il Signore»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Beginning again", "es": "Comenzar de nuevo", "fr": "Recommencer", "pt": "Recomeçar", "it": "Ricominciare"},
        reflection: <String, String>{"en": "Conversion is a turning of our whole life towards God, sustained by hope in his mercy. If yesterday's good intentions slipped, do not give up. Name what happened honestly, ask for help, and take the next small step.", "es": "La conversión consiste en volver toda nuestra vida hacia Dios, sostenidos por la esperanza en su misericordia. Si ayer no cumpliste tus buenos propósitos, no te rindas. Reconoce con sinceridad lo que pasó, pide ayuda y da el siguiente pequeño paso.", "fr": "Se convertir, c’est tourner toute notre vie vers Dieu, soutenus par l’espérance en sa miséricorde. Si vos bonnes résolutions d’hier ont faibli, n’abandonnez pas. Reconnaissez honnêtement ce qui s’est passé, demandez de l’aide et faites le petit pas suivant.", "pt": "A conversão consiste em voltar toda a nossa vida para Deus, sustentados pela esperança na sua misericórdia. Se ontem não cumpriu os seus bons propósitos, não desista. Reconheça com sinceridade o que aconteceu, peça ajuda e dê o próximo pequeno passo.", "it": "La conversione consiste nel rivolgere tutta la nostra vita a Dio, sostenuti dalla speranza nella sua misericordia. Se i buoni propositi di ieri sono venuti meno, non arrenderti. Riconosci con sincerità ciò che è successo, chiedi aiuto e fai il prossimo piccolo passo."},
        prayer: <String, String>{"en": "God of mercy, I place my failures in your hands. Give me courage to begin again today.", "es": "Dios de misericordia, pongo mis faltas en tus manos. Dame valor para comenzar de nuevo hoy.", "fr": "Dieu de miséricorde, je remets mes manquements entre tes mains. Donne-moi le courage de recommencer aujourd’hui.", "pt": "Deus de misericórdia, ponho as minhas faltas nas tuas mãos. Dá-me coragem para recomeçar hoje.", "it": "Dio di misericordia, affido alle tue mani i miei mancamenti. Dammi il coraggio di ricominciare oggi."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1431", "es": "Catecismo de la Iglesia Católica 1431", "fr": "Catéchisme de l’Église catholique 1431", "pt": "Catecismo da Igreja Católica 1431", "it": "Catechismo della Chiesa Cattolica 1431"},
          url: "https://www.vatican.va/archive/ENG0015/__P4A.HTM",
          quote: <String, String>{"en": "“a conversion to God with all our heart”", "es": "«una conversión a Dios con todo nuestro corazón»", "fr": "« une conversion à Dieu de tout notre cœur »", "pt": "«uma conversão a Deus de todo o nosso coração»", "it": "«una conversione a Dio con tutto il nostro cuore»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Listening to Scripture", "es": "Escuchar la Escritura", "fr": "Écouter l’Écriture", "pt": "Escutar a Escritura", "it": "Ascoltare la Scrittura"},
        reflection: <String, String>{"en": "Open the Gospel and read a few lines slowly. Notice a word that speaks to you, and consider what the Lord may be asking of you. There is no need to read a long passage; a little, received with attention, can stay with you all day.", "es": "Abre el Evangelio y lee despacio unas líneas. Fíjate en una palabra que te hable y considera qué puede estar pidiéndote el Señor. No hace falta leer un pasaje largo; unas pocas palabras, recibidas con atención, pueden acompañarte todo el día.", "fr": "Ouvrez l’Évangile et lisez lentement quelques lignes. Relevez un mot qui vous parle et demandez-vous ce que le Seigneur attend peut-être de vous. Il n’est pas nécessaire de lire un long passage ; quelques mots, reçus avec attention, peuvent vous accompagner toute la journée.", "pt": "Abra o Evangelho e leia devagar algumas linhas. Repare numa palavra que lhe diga algo e considere o que o Senhor lhe poderá estar a pedir. Não é preciso ler uma longa passagem; algumas palavras, recebidas com atenção, podem acompanhá-lo durante todo o dia.", "it": "Apri il Vangelo e leggi lentamente qualche riga. Nota una parola che ti parla e considera che cosa il Signore possa chiederti. Non è necessario leggere un lungo brano; poche parole, accolte con attenzione, possono accompagnarti per tutto il giorno."},
        prayer: <String, String>{"en": "Holy Spirit, open my mind and heart as I listen to your word. Show me how to live it today.", "es": "Espíritu Santo, abre mi mente y mi corazón mientras escucho tu palabra. Muéstrame cómo vivirla hoy.", "fr": "Esprit Saint, ouvre mon esprit et mon cœur tandis que j’écoute ta parole. Montre-moi comment la vivre aujourd’hui.", "pt": "Espírito Santo, abre a minha mente e o meu coração enquanto escuto a tua palavra. Mostra-me como vivê-la hoje.", "it": "Spirito Santo, apri la mia mente e il mio cuore mentre ascolto la tua parola. Mostrami come viverla oggi."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2705", "es": "Catecismo de la Iglesia Católica 2705", "fr": "Catéchisme de l’Église catholique 2705", "pt": "Catecismo da Igreja Católica 2705", "it": "Catechismo della Chiesa Cattolica 2705"},
          url: "https://www.vatican.va/archive/ENG0015/__P9L.HTM",
          quote: <String, String>{"en": "“Meditation is above all a quest.”", "es": "«La meditación es, sobre todo, una búsqueda».", "fr": "« La méditation est avant tout une quête. »", "pt": "«A meditação é, antes de tudo, uma procura.»", "it": "«La meditazione è soprattutto una ricerca»."},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Carrying the daily cross", "es": "Llevar la cruz de cada día", "fr": "Porter la croix de chaque jour", "pt": "Carregar a cruz de cada dia", "it": "Portare la croce quotidiana"},
        reflection: <String, String>{"en": "Following Jesus often means accepting the ordinary difficulties of a day with patience. As you pray the Stations, think of the people who carry heavy burdens unseen. Offer them a prayer, and look for a practical way to lighten someone's load.", "es": "Seguir a Jesús significa a menudo aceptar con paciencia las dificultades ordinarias del día. Mientras rezas el Viacrucis, piensa en las personas que llevan cargas pesadas sin que nadie las vea. Ofréceles una oración y busca una manera práctica de aliviar la carga de alguien.", "fr": "Suivre Jésus signifie souvent accepter avec patience les difficultés ordinaires de la journée. En priant le chemin de croix, pensez aux personnes qui portent de lourds fardeaux sans être vues. Offrez-leur une prière et cherchez un moyen concret d’alléger le fardeau de quelqu’un.", "pt": "Seguir Jesus significa muitas vezes aceitar com paciência as dificuldades comuns do dia. Enquanto reza a Via-Sacra, pense nas pessoas que carregam fardos pesados sem que ninguém as veja. Ofereça-lhes uma oração e procure uma forma prática de aliviar o fardo de alguém.", "it": "Seguire Gesù significa spesso accettare con pazienza le difficoltà ordinarie della giornata. Mentre preghi la Via Crucis, pensa alle persone che portano pesi gravosi senza essere viste. Offri loro una preghiera e trova un modo concreto per alleggerire il peso di qualcuno."},
        prayer: <String, String>{"en": "Christ my Saviour, through your Cross strengthen me in my daily trials, and make me gentle towards those who suffer.", "es": "Cristo, Salvador mío, por tu Cruz fortaléceme en mis pruebas diarias y hazme dulce con quienes sufren.", "fr": "Christ mon Sauveur, par ta Croix, fortifie-moi dans mes épreuves quotidiennes et rends-moi doux envers ceux qui souffrent.", "pt": "Cristo, meu Salvador, pela tua Cruz fortalece-me nas minhas provações diárias e dá-me mansidão para com aqueles que sofrem.", "it": "Cristo, mio Salvatore, per la tua Croce dammi forza nelle prove quotidiane e rendimi mite verso chi soffre."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1435", "es": "Catecismo de la Iglesia Católica 1435", "fr": "Catéchisme de l’Église catholique 1435", "pt": "Catecismo da Igreja Católica 1435", "it": "Catechismo della Chiesa Cattolica 1435"},
          url: "https://www.vatican.va/archive/ENG0015/__P4B.HTM",
          quote: <String, String>{"en": "“Taking up one's cross each day”", "es": "«Tomar la cruz cada día»", "fr": "« Prendre sa croix chaque jour »", "pt": "«Tomar a cruz cada dia»", "it": "«Prendere la propria croce ogni giorno»"},
        ),
        label: <String, String>{"en": "Friday abstinence · Stations of the Cross", "es": "Abstinencia de viernes · Viacrucis", "fr": "Abstinence du vendredi · Chemin de croix", "pt": "Abstinência de sexta-feira · Via-Sacra", "it": "Astinenza del venerdì · Via Crucis"},
      ),
      JourneyDay(
        title: <String, String>{"en": "The gift of forgiveness", "es": "El don del perdón", "fr": "Le don du pardon", "pt": "O dom do perdão", "it": "Il dono del perdono"},
        reflection: <String, String>{"en": "In the sacrament of Reconciliation, God restores us to his grace and friendship. If you have been putting off confession, find out when your parish offers it. Come to God truthfully, trusting that he wants to forgive.", "es": "En el sacramento de la Reconciliación, Dios nos devuelve su gracia y su amistad. Si has ido posponiendo la confesión, averigua cuándo se ofrece en tu parroquia. Acércate a Dios con sinceridad, confiando en que él quiere perdonarte.", "fr": "Dans le sacrement de la Réconciliation, Dieu nous rend sa grâce et son amitié. Si vous repoussez le moment de la confession, renseignez-vous sur les horaires de votre paroisse. Venez à Dieu en vérité, en ayant confiance dans son désir de vous pardonner.", "pt": "No sacramento da Reconciliação, Deus restitui-nos a sua graça e a sua amizade. Se tem adiado a confissão, informe-se sobre os horários da sua paróquia. Aproxime-se de Deus com sinceridade, confiando em que Ele quer perdoar-lhe.", "it": "Nel sacramento della Riconciliazione, Dio ci restituisce la sua grazia e la sua amicizia. Se hai rimandato la confessione, informati sugli orari della tua parrocchia. Avvicinati a Dio nella verità, confidando che egli vuole perdonarti."},
        prayer: <String, String>{"en": "Father of mercies, I am sorry for my sins. Help me to return to you and to receive your forgiveness.", "es": "Padre de misericordia, me arrepiento de mis pecados. Ayúdame a volver a ti y a recibir tu perdón.", "fr": "Père des miséricordes, je regrette mes péchés. Aide-moi à revenir à toi et à recevoir ton pardon.", "pt": "Pai das misericórdias, arrependo-me dos meus pecados. Ajuda-me a voltar para ti e a receber o teu perdão.", "it": "Padre delle misericordie, mi pento dei miei peccati. Aiutami a tornare a te e a ricevere il tuo perdono."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1468", "es": "Catecismo de la Iglesia Católica 1468", "fr": "Catéchisme de l’Église catholique 1468", "pt": "Catecismo da Igreja Católica 1468", "it": "Catechismo della Chiesa Cattolica 1468"},
          url: "https://www.vatican.va/archive/ENG0015/__P4F.HTM",
          quote: <String, String>{"en": "“restoring us to God's grace”", "es": "«devolvernos la gracia de Dios»", "fr": "« nous rendre la grâce de Dieu »", "pt": "«restituir-nos a graça de Deus»", "it": "«restituirci alla grazia di Dio»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Looking inward with hope", "es": "Mirar dentro de mí con esperanza", "fr": "Regarder en soi avec espérance", "pt": "Olhar para dentro de mim com esperança", "it": "Guardare dentro di sé con speranza"},
        reflection: <String, String>{"en": "Before confession or at the end of the day, review your actions in the light of God's word. Thank him for what was good, and acknowledge where you hurt others or turned away from him. This is an honest meeting with a loving Father, not an exercise in self-condemnation.", "es": "Antes de confesarte o al final del día, examina tus actos a la luz de la palabra de Dios. Dale gracias por lo que fue bueno y reconoce dónde hiciste daño a otros o te alejaste de él. Es un encuentro sincero con un Padre que te ama, no un ejercicio de condena propia.", "fr": "Avant la confession ou à la fin de la journée, relisez vos actes à la lumière de la parole de Dieu. Remerciez-le pour ce qui a été bon et reconnaissez où vous avez blessé les autres ou vous êtes détourné de lui. C’est une rencontre sincère avec un Père aimant, et non un exercice de condamnation de soi.", "pt": "Antes da confissão ou no fim do dia, reveja os seus atos à luz da palavra de Deus. Agradeça-lhe pelo que foi bom e reconheça onde magoou os outros ou se afastou d’Ele. É um encontro sincero com um Pai que ama, não um exercício de condenação de si próprio.", "it": "Prima della confessione o alla fine della giornata, esamina le tue azioni alla luce della parola di Dio. Ringrazialo per ciò che è stato buono e riconosci dove hai fatto del male agli altri o ti sei allontanato da lui. È un incontro sincero con un Padre amorevole, non un esercizio di autocondanna."},
        prayer: <String, String>{"en": "Lord, let your light show me the truth about myself. Give me sincere sorrow and a willing heart.", "es": "Señor, que tu luz me muestre la verdad sobre mí. Dame un arrepentimiento sincero y un corazón dispuesto.", "fr": "Seigneur, que ta lumière me montre la vérité sur moi-même. Donne-moi une contrition sincère et un cœur disposé.", "pt": "Senhor, que a tua luz me mostre a verdade sobre mim. Dá-me um arrependimento sincero e um coração disponível.", "it": "Signore, la tua luce mi mostri la verità su di me. Donami un pentimento sincero e un cuore disponibile."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1454", "es": "Catecismo de la Iglesia Católica 1454", "fr": "Catéchisme de l’Église catholique 1454", "pt": "Catecismo da Igreja Católica 1454", "it": "Catechismo della Chiesa Cattolica 1454"},
          url: "https://www.vatican.va/archive/ENG0015/__P4D.HTM",
          quote: <String, String>{"en": "“an examination of conscience”", "es": "«un examen de conciencia»", "fr": "« un examen de conscience »", "pt": "«um exame de consciência»", "it": "«un esame di coscienza»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Contrition and a new resolve", "es": "La contrición y un nuevo propósito", "fr": "La contrition et une résolution nouvelle", "pt": "A contrição e um novo propósito", "it": "La contrizione e un nuovo proposito"},
        reflection: <String, String>{"en": "Being sorry includes wanting to change. Think of one habit that draws you away from love, and decide on one concrete response the next time it arises. God's grace will help you keep that resolve.", "es": "Arrepentirse implica querer cambiar. Piensa en un hábito que te aleje del amor y decide una respuesta concreta para la próxima vez que aparezca. La gracia de Dios te ayudará a mantener ese propósito.", "fr": "Regretter, c’est aussi vouloir changer. Pensez à une habitude qui vous éloigne de l’amour et décidez d’une réponse concrète pour la prochaine fois qu’elle se présentera. La grâce de Dieu vous aidera à tenir cette résolution.", "pt": "Arrepender-se inclui querer mudar. Pense num hábito que o afasta do amor e decida uma resposta concreta para a próxima vez que ele surgir. A graça de Deus ajudá-lo-á a manter esse propósito.", "it": "Pentirsi significa anche voler cambiare. Pensa a un’abitudine che ti allontana dall’amore e decidi una risposta concreta per la prossima volta che si presenterà. La grazia di Dio ti aiuterà a mantenere questo proposito."},
        prayer: <String, String>{"en": "Jesus, turn my sorrow into change. When temptation comes, remind me of your presence.", "es": "Jesús, transforma mi arrepentimiento en cambio. Cuando llegue la tentación, recuérdame tu presencia.", "fr": "Jésus, transforme mon regret en changement. Quand vient la tentation, rappelle-moi ta présence.", "pt": "Jesus, transforma o meu arrependimento em mudança. Quando vier a tentação, lembra-me da tua presença.", "it": "Gesù, trasforma il mio pentimento in cambiamento. Quando arriva la tentazione, ricordami la tua presenza."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1451", "es": "Catecismo de la Iglesia Católica 1451", "fr": "Catéchisme de l’Église catholique 1451", "pt": "Catecismo da Igreja Católica 1451", "it": "Catechismo della Chiesa Cattolica 1451"},
          url: "https://www.vatican.va/archive/ENG0015/__P4D.HTM",
          quote: <String, String>{"en": "“the resolution not to sin again”", "es": "«el propósito de no pecar más»", "fr": "« la résolution de ne plus pécher »", "pt": "«o propósito de não mais pecar»", "it": "«il proposito di non peccare più»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "The strength of grace", "es": "La fuerza de la gracia", "fr": "La force de la grâce", "pt": "A força da graça", "it": "La forza della grazia"},
        reflection: <String, String>{"en": "We cannot earn God's love by our Lenten efforts. Grace is his free gift, and it is what enables us to respond to him. Let this free you from comparing your progress with anyone else's.", "es": "No podemos ganarnos el amor de Dios con nuestros esfuerzos cuaresmales. La gracia es su don gratuito y es lo que nos permite responderle. Que esto te libere de comparar tu progreso con el de cualquier otra persona.", "fr": "Nos efforts de Carême ne peuvent pas nous mériter l’amour de Dieu. La grâce est son don gratuit et c’est elle qui nous permet de lui répondre. Que cela vous libère de la comparaison entre vos progrès et ceux des autres.", "pt": "Não podemos merecer o amor de Deus com os nossos esforços quaresmais. A graça é um dom gratuito de Deus e é ela que nos permite responder-lhe. Que isto o liberte de comparar o seu progresso com o de qualquer outra pessoa.", "it": "Non possiamo guadagnarci l’amore di Dio con i nostri sforzi quaresimali. La grazia è il suo dono gratuito ed è ciò che ci permette di rispondergli. Questo ti liberi dal paragonare i tuoi progressi con quelli di chiunque altro."},
        prayer: <String, String>{"en": "Father, everything good in me comes from you. Thank you for your grace; help me to cooperate with it.", "es": "Padre, todo lo bueno que hay en mí viene de ti. Gracias por tu gracia; ayúdame a cooperar con ella.", "fr": "Père, tout ce qu’il y a de bon en moi vient de toi. Merci pour ta grâce ; aide-moi à coopérer avec elle.", "pt": "Pai, tudo o que há de bom em mim vem de ti. Dou-te graças pela tua graça; ajuda-me a cooperar com ela.", "it": "Padre, tutto ciò che c’è di buono in me viene da te. Ti ringrazio per la tua grazia; aiutami a cooperare con essa."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1996", "es": "Catecismo de la Iglesia Católica 1996", "fr": "Catéchisme de l’Église catholique 1996", "pt": "Catecismo da Igreja Católica 1996", "it": "Catechismo della Chiesa Cattolica 1996"},
          url: "https://www.vatican.va/archive/ENG0015/__P6Z.HTM",
          quote: <String, String>{"en": "“free and undeserved help”", "es": "«ayuda gratuita e inmerecida»", "fr": "« aide gratuite et imméritée »", "pt": "«ajuda gratuita e imerecida»", "it": "«aiuto gratuito e immeritato»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Tempering our desires", "es": "Moderar nuestros deseos", "fr": "Modérer nos désirs", "pt": "Moderar os nossos desejos", "it": "Moderare i nostri desideri"},
        reflection: <String, String>{"en": "Good things can take up more room in our lives than they should. Notice what you reach for automatically, whether food, shopping or your phone. Practising a little restraint today can make more room for God and for other people.", "es": "Las cosas buenas pueden ocupar más espacio del debido en nuestra vida. Fíjate en aquello a lo que recurres automáticamente, ya sea la comida, las compras o el teléfono. Practicar hoy un poco de moderación puede dejar más espacio para Dios y para los demás.", "fr": "Les bonnes choses peuvent prendre plus de place qu’elles ne le devraient dans notre vie. Remarquez ce vers quoi vous vous tournez automatiquement : la nourriture, les achats ou votre téléphone. Faire preuve aujourd’hui d’un peu de retenue peut laisser davantage de place à Dieu et aux autres.", "pt": "As coisas boas podem ocupar mais espaço do que deveriam na nossa vida. Repare naquilo que procura automaticamente, seja a comida, as compras ou o telemóvel. Praticar hoje um pouco de moderação pode abrir mais espaço para Deus e para os outros.", "it": "Le cose buone possono occupare nella nostra vita più spazio del dovuto. Nota ciò a cui ricorri automaticamente, che sia il cibo, gli acquisti o il telefono. Praticare oggi un po’ di moderazione può lasciare più spazio a Dio e agli altri."},
        prayer: <String, String>{"en": "Lord, free me from whatever controls my attention. Teach me to use your gifts with balance and gratitude.", "es": "Señor, libérame de todo lo que controla mi atención. Enséñame a usar tus dones con equilibrio y gratitud.", "fr": "Seigneur, libère-moi de tout ce qui accapare mon attention. Apprends-moi à utiliser tes dons avec équilibre et gratitude.", "pt": "Senhor, liberta-me de tudo o que domina a minha atenção. Ensina-me a usar os teus dons com equilíbrio e gratidão.", "it": "Signore, liberami da tutto ciò che domina la mia attenzione. Insegnami a usare i tuoi doni con equilibrio e gratitudine."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1809", "es": "Catecismo de la Iglesia Católica 1809", "fr": "Catéchisme de l’Église catholique 1809", "pt": "Catecismo da Igreja Católica 1809", "it": "Catechismo della Chiesa Cattolica 1809"},
          url: "https://www.vatican.va/archive/ENG0015/__P65.HTM",
          quote: <String, String>{"en": "“provides balance in the use of created goods”", "es": "«aporta equilibrio en el uso de los bienes creados»", "fr": "« assure l’équilibre dans l’usage des biens créés »", "pt": "«proporciona equilíbrio no uso dos bens criados»", "it": "«assicura l’equilibrio nell’uso dei beni creati»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Standing with the suffering", "es": "Junto a quienes sufren", "fr": "Auprès de ceux qui souffrent", "pt": "Junto de quem sofre", "it": "Accanto a chi soffre"},
        reflection: <String, String>{"en": "Christ took on our suffering and united himself to every person. During today's Stations of the Cross, remember those who are ill, lonely or afraid. A visit, a call or a message can show them that they are not alone.", "es": "Cristo asumió nuestro sufrimiento y se unió a toda persona. Durante el Viacrucis de hoy, recuerda a quienes están enfermos, solos o tienen miedo. Una visita, una llamada o un mensaje pueden mostrarles que no están solos.", "fr": "Le Christ a pris sur lui notre souffrance et s’est uni à toute personne. Pendant le chemin de croix d’aujourd’hui, souvenez-vous de ceux qui sont malades, seuls ou effrayés. Une visite, un appel ou un message peuvent leur montrer qu’ils ne sont pas seuls.", "pt": "Cristo tomou sobre si o nosso sofrimento e uniu-se a todas as pessoas. Durante a Via-Sacra de hoje, lembre-se de quem está doente, só ou com medo. Uma visita, uma chamada ou uma mensagem podem mostrar a essas pessoas que não estão sozinhas.", "it": "Cristo ha preso su di sé la nostra sofferenza e si è unito a ogni persona. Durante la Via Crucis di oggi, ricorda chi è malato, solo o impaurito. Una visita, una telefonata o un messaggio possono mostrargli che non è solo."},
        prayer: <String, String>{"en": "Jesus, you are close to all who suffer. Comfort them, and use me to bring them your care.", "es": "Jesús, estás cerca de todos los que sufren. Consuélalos y sírvete de mí para llevarles tu cuidado.", "fr": "Jésus, tu es proche de tous ceux qui souffrent. Console-les et sers-toi de moi pour leur apporter ta tendresse.", "pt": "Jesus, estás perto de todos os que sofrem. Consola-os e serve-te de mim para lhes levar o teu cuidado.", "it": "Gesù, tu sei vicino a tutti coloro che soffrono. Consolali e serviti di me per portare loro la tua premura."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 618", "es": "Catecismo de la Iglesia Católica 618", "fr": "Catéchisme de l’Église catholique 618", "pt": "Catecismo da Igreja Católica 618", "it": "Catechismo della Chiesa Cattolica 618"},
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{"en": "“united himself to every man”", "es": "«se unió a todo hombre»", "fr": "« s’est uni à tout homme »", "pt": "«uniu-se a todos os seres humanos»", "it": "«si è unito a ogni uomo»"},
        ),
        label: <String, String>{"en": "Friday abstinence · Stations of the Cross", "es": "Abstinencia de viernes · Viacrucis", "fr": "Abstinence du vendredi · Chemin de croix", "pt": "Abstinência de sexta-feira · Via-Sacra", "it": "Astinenza del venerdì · Via Crucis"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Remembering Baptism", "es": "Recordar el Bautismo", "fr": "Se souvenir du Baptême", "pt": "Recordar o Batismo", "it": "Ricordare il Battesimo"},
        reflection: <String, String>{"en": "Lent prepares the Church for Easter, when many people will be baptised. Recall your own Baptism, through which you became a child of God and a member of his Church. Pray today for those preparing to receive the sacraments at Easter.", "es": "La Cuaresma prepara a la Iglesia para la Pascua, cuando muchas personas serán bautizadas. Recuerda tu propio Bautismo, por el cual llegaste a ser hijo de Dios y miembro de su Iglesia. Reza hoy por quienes se preparan para recibir los sacramentos en Pascua.", "fr": "Le Carême prépare l’Église à Pâques, où de nombreuses personnes seront baptisées. Rappelez-vous votre propre Baptême, par lequel vous êtes devenu enfant de Dieu et membre de son Église. Priez aujourd’hui pour ceux qui se préparent à recevoir les sacrements à Pâques.", "pt": "A Quaresma prepara a Igreja para a Páscoa, quando muitas pessoas serão batizadas. Recorde o seu próprio Batismo, pelo qual se tornou filho de Deus e membro da sua Igreja. Reze hoje por aqueles que se preparam para receber os sacramentos na Páscoa.", "it": "La Quaresima prepara la Chiesa alla Pasqua, quando molte persone saranno battezzate. Ricorda il tuo Battesimo, mediante il quale sei diventato figlio di Dio e membro della sua Chiesa. Prega oggi per coloro che si preparano a ricevere i sacramenti a Pasqua."},
        prayer: <String, String>{"en": "Father, thank you for the gift of new life. Bless all who are preparing for Baptism this Easter.", "es": "Padre, gracias por el don de la vida nueva. Bendice a todos los que se preparan para el Bautismo en esta Pascua.", "fr": "Père, merci pour le don de la vie nouvelle. Bénis tous ceux qui se préparent au Baptême pour cette fête de Pâques.", "pt": "Pai, dou-te graças pelo dom da vida nova. Abençoa todos os que se preparam para o Batismo nesta Páscoa.", "it": "Padre, ti ringrazio per il dono della vita nuova. Benedici tutti coloro che si preparano al Battesimo in questa Pasqua."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1213", "es": "Catecismo de la Iglesia Católica 1213", "fr": "Catéchisme de l’Église catholique 1213", "pt": "Catecismo da Igreja Católica 1213", "it": "Catechismo della Chiesa Cattolica 1213"},
          url: "https://www.vatican.va/archive/ENG0015/__P3G.HTM",
          quote: <String, String>{"en": "“the basis of the whole Christian life”", "es": "«el fundamento de toda la vida cristiana»", "fr": "« le fondement de toute la vie chrétienne »", "pt": "«o fundamento de toda a vida cristã»", "it": "«il fondamento di tutta la vita cristiana»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "A light for the world", "es": "Una luz para el mundo", "fr": "Une lumière pour le monde", "pt": "Uma luz para o mundo", "it": "Una luce per il mondo"},
        reflection: <String, String>{"en": "Baptism has long been called enlightenment, because through it we receive the light of Christ. Consider one place in your ordinary routine where someone could use encouragement. A kind word or an honest action can reflect that light.", "es": "Desde antiguo, el Bautismo se llama iluminación, porque por él recibimos la luz de Cristo. Piensa en un momento de tu rutina diaria en el que alguien podría necesitar ánimo. Una palabra amable o una acción honrada pueden reflejar esa luz.", "fr": "Depuis longtemps, le Baptême est appelé illumination, parce que par lui nous recevons la lumière du Christ. Pensez à un moment de votre quotidien où quelqu’un aurait besoin d’être encouragé. Une parole bienveillante ou un acte honnête peuvent refléter cette lumière.", "pt": "Desde há muito que o Batismo é chamado iluminação, porque por ele recebemos a luz de Cristo. Pense num momento da sua rotina em que alguém possa precisar de encorajamento. Uma palavra bondosa ou uma ação honesta podem refletir essa luz.", "it": "Da tempo il Battesimo è chiamato illuminazione, perché mediante esso riceviamo la luce di Cristo. Pensa a un momento della tua giornata in cui qualcuno potrebbe aver bisogno di incoraggiamento. Una parola gentile o un’azione onesta possono riflettere quella luce."},
        prayer: <String, String>{"en": "Lord Jesus, light of the world, let me live as your child and share your goodness with others.", "es": "Señor Jesús, luz del mundo, haz que viva como hijo tuyo y comparta tu bondad con los demás.", "fr": "Seigneur Jésus, lumière du monde, fais-moi vivre comme ton enfant et partager ta bonté avec les autres.", "pt": "Senhor Jesus, luz do mundo, faz que eu viva como teu filho e partilhe a tua bondade com os outros.", "it": "Signore Gesù, luce del mondo, fa’ che io viva come tuo figlio e condivida la tua bontà con gli altri."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1216", "es": "Catecismo de la Iglesia Católica 1216", "fr": "Catéchisme de l’Église catholique 1216", "pt": "Catecismo da Igreja Católica 1216", "it": "Catechismo della Chiesa Cattolica 1216"},
          url: "https://www.vatican.va/archive/ENG0015/__P3H.HTM",
          quote: <String, String>{"en": "“the true light”", "es": "«la luz verdadera»", "fr": "« la vraie lumière »", "pt": "«a luz verdadeira»", "it": "«la luce vera»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Hunger and almsgiving", "es": "El hambre y la limosna", "fr": "La faim et l’aumône", "pt": "A fome e a esmola", "it": "La fame e l’elemosina"},
        reflection: <String, String>{"en": "When we ask God for daily bread, we ask for everyone, not only ourselves. The hunger of others calls Christians to respond. Set aside something today for a person in need or for a charity that helps them, according to your means.", "es": "Cuando pedimos a Dios el pan de cada día, lo pedimos para todos, no solo para nosotros. El hambre de los demás llama a los cristianos a dar una respuesta. Aparta hoy algo, según tus posibilidades, para una persona necesitada o para una entidad que la ayude.", "fr": "Quand nous demandons à Dieu le pain de ce jour, nous le demandons pour tous et non seulement pour nous. La faim des autres appelle les chrétiens à répondre. Mettez aujourd’hui quelque chose de côté, selon vos moyens, pour une personne dans le besoin ou pour une œuvre qui l’aide.", "pt": "Quando pedimos a Deus o pão de cada dia, pedimo-lo para todos, não apenas para nós. A fome dos outros chama os cristãos a dar uma resposta. Separe hoje alguma coisa, segundo as suas possibilidades, para uma pessoa necessitada ou para uma instituição que a ajude.", "it": "Quando chiediamo a Dio il pane quotidiano, lo chiediamo per tutti, non solo per noi stessi. La fame degli altri chiama i cristiani a rispondere. Metti da parte oggi qualcosa, secondo le tue possibilità, per una persona nel bisogno o per un’associazione che la aiuta."},
        prayer: <String, String>{"en": "Father, give daily bread to all your children. Make me attentive and generous to those who have too little.", "es": "Padre, da el pan de cada día a todos tus hijos. Hazme atento y generoso con quienes tienen muy poco.", "fr": "Père, donne à tous tes enfants le pain de ce jour. Rends-moi attentif et généreux envers ceux qui manquent de tant de choses.", "pt": "Pai, dá o pão de cada dia a todos os teus filhos. Torna-me atento e generoso para com aqueles que têm tão pouco.", "it": "Padre, dona il pane quotidiano a tutti i tuoi figli. Rendimi attento e generoso verso chi ha troppo poco."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2831", "es": "Catecismo de la Iglesia Católica 2831", "fr": "Catéchisme de l’Église catholique 2831", "pt": "Catecismo da Igreja Católica 2831", "it": "Catechismo della Chiesa Cattolica 2831"},
          url: "https://www.vatican.va/archive/ENG0015/__PAA.HTM",
          quote: <String, String>{"en": "“those who hunger because they lack bread”", "es": "«los que pasan hambre por falta de pan»", "fr": "« ceux qui ont faim faute de pain »", "pt": "«aqueles que passam fome por falta de pão»", "it": "«coloro che soffrono la fame per mancanza di pane»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Works of mercy", "es": "Obras de misericordia", "fr": "Les œuvres de miséricorde", "pt": "Obras de misericórdia", "it": "Opere di misericordia"},
        reflection: <String, String>{"en": "Mercy takes concrete forms, both for the body and for the spirit. Feeding someone who is hungry, visiting a sick person, comforting a grieving friend and forgiving an insult are all works of mercy. Pick one that is within your reach today.", "es": "La misericordia adopta formas concretas, tanto para el cuerpo como para el espíritu. Dar de comer al hambriento, visitar a un enfermo, consolar a un amigo afligido y perdonar una ofensa son obras de misericordia. Elige hoy una que esté a tu alcance.", "fr": "La miséricorde prend des formes concrètes, pour le corps comme pour l’esprit. Nourrir une personne qui a faim, visiter un malade, consoler un ami en deuil et pardonner une offense sont autant d’œuvres de miséricorde. Choisissez-en une qui soit à votre portée aujourd’hui.", "pt": "A misericórdia assume formas concretas, tanto para o corpo como para o espírito. Dar de comer a quem tem fome, visitar um doente, consolar um amigo enlutado e perdoar uma ofensa são obras de misericórdia. Escolha hoje uma que esteja ao seu alcance.", "it": "La misericordia assume forme concrete, sia per il corpo sia per lo spirito. Dare da mangiare a chi ha fame, visitare un malato, consolare un amico nel lutto e perdonare un’offesa sono tutte opere di misericordia. Scegline oggi una che sia alla tua portata."},
        prayer: <String, String>{"en": "Merciful Lord, show me the needs around me, and give me the willingness to help.", "es": "Señor misericordioso, muéstrame las necesidades que me rodean y dame la voluntad de ayudar.", "fr": "Seigneur miséricordieux, montre-moi les besoins qui m’entourent et donne-moi la volonté d’aider.", "pt": "Senhor misericordioso, mostra-me as necessidades à minha volta e dá-me a vontade de ajudar.", "it": "Signore misericordioso, mostrami i bisogni che mi circondano e donami la volontà di aiutare."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2447", "es": "Catecismo de la Iglesia Católica 2447", "fr": "Catéchisme de l’Église catholique 2447", "pt": "Catecismo da Igreja Católica 2447", "it": "Catechismo della Chiesa Cattolica 2447"},
          url: "https://www.vatican.va/archive/ENG0015/__P8F.HTM",
          quote: <String, String>{"en": "“feeding the hungry”", "es": "«dar de comer al hambriento»", "fr": "« donner à manger aux affamés »", "pt": "«dar de comer a quem tem fome»", "it": "«dare da mangiare agli affamati»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Faith when I feel weak", "es": "La fe cuando me siento débil", "fr": "La foi quand je me sens faible", "pt": "A fé quando me sinto fraco", "it": "La fede quando mi sento debole"},
        reflection: <String, String>{"en": "Faith is entrusting ourselves to God because he is truthful. If you are carrying doubts or questions, do not hide them from him. Bring them into prayer and speak with someone whose faith you trust.", "es": "La fe consiste en confiarnos a Dios porque él es veraz. Si llevas contigo dudas o preguntas, no se las ocultes. Llévalas a la oración y habla con alguien en cuya fe confíes.", "fr": "La foi consiste à nous confier à Dieu parce qu’il est véridique. Si vous portez des doutes ou des questions, ne les lui cachez pas. Présentez-les dans la prière et parlez-en à une personne dont la foi vous inspire confiance.", "pt": "A fé consiste em confiarmo-nos a Deus, porque Ele é verdadeiro. Se traz consigo dúvidas ou perguntas, não lhas esconda. Leve-as para a oração e fale com alguém em cuja fé confia.", "it": "La fede consiste nell’affidarci a Dio perché egli è veritiero. Se porti dentro di te dubbi o domande, non nasconderglieli. Portali nella preghiera e parla con una persona della cui fede ti fidi."},
        prayer: <String, String>{"en": "Lord, strengthen my faith and keep me close to you, even when I have questions.", "es": "Señor, fortalece mi fe y mantenme cerca de ti, incluso cuando tenga preguntas.", "fr": "Seigneur, fortifie ma foi et garde-moi près de toi, même lorsque j’ai des questions.", "pt": "Senhor, fortalece a minha fé e conserva-me perto de ti, mesmo quando tiver perguntas.", "it": "Signore, rafforza la mia fede e tienimi vicino a te, anche quando ho delle domande."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1814", "es": "Catecismo de la Iglesia Católica 1814", "fr": "Catéchisme de l’Église catholique 1814", "pt": "Catecismo da Igreja Católica 1814", "it": "Catechismo della Chiesa Cattolica 1814"},
          url: "https://www.vatican.va/archive/ENG0015/__P66.HTM",
          quote: <String, String>{"en": "“Faith is the theological virtue”", "es": "«La fe es la virtud teológica»", "fr": "« La foi est la vertu théologale »", "pt": "«A fé é a virtude teologal»", "it": "«La fede è la virtù teologale»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "His love to the end", "es": "Su amor hasta el extremo", "fr": "Son amour jusqu’au bout", "pt": "O seu amor até ao fim", "it": "Il suo amore fino alla fine"},
        reflection: <String, String>{"en": "Jesus knew and loved each of us when he gave his life. Pray the Stations of the Cross slowly today, allowing that personal love to sink in. You may also pray for someone from whom you feel distant.", "es": "Jesús conocía y amaba a cada uno de nosotros cuando entregó su vida. Reza hoy despacio el Viacrucis, dejando que ese amor personal penetre en tu corazón. También puedes rezar por alguien de quien te sientes alejado.", "fr": "Jésus connaissait et aimait chacun de nous lorsqu’il a donné sa vie. Priez lentement le chemin de croix aujourd’hui, en laissant cet amour personnel pénétrer votre cœur. Vous pouvez aussi prier pour une personne dont vous vous sentez éloigné.", "pt": "Jesus conhecia e amava cada um de nós quando entregou a sua vida. Reze hoje devagar a Via-Sacra, deixando que esse amor pessoal entre no seu coração. Também pode rezar por alguém de quem se sente afastado.", "it": "Gesù conosceva e amava ciascuno di noi quando ha donato la sua vita. Prega oggi lentamente la Via Crucis, lasciando che questo amore personale entri nel tuo cuore. Puoi anche pregare per qualcuno da cui ti senti lontano."},
        prayer: <String, String>{"en": "Jesus, you gave yourself for me. Draw me into your love, and teach me to love as you love.", "es": "Jesús, te entregaste por mí. Atráeme a tu amor y enséñame a amar como tú amas.", "fr": "Jésus, tu t’es donné pour moi. Attire-moi dans ton amour et apprends-moi à aimer comme tu aimes.", "pt": "Jesus, entregaste-te por mim. Atrai-me para o teu amor e ensina-me a amar como tu amas.", "it": "Gesù, ti sei donato per me. Attirami nel tuo amore e insegnami ad amare come tu ami."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 616", "es": "Catecismo de la Iglesia Católica 616", "fr": "Catéchisme de l’Église catholique 616", "pt": "Catecismo da Igreja Católica 616", "it": "Catechismo della Chiesa Cattolica 616"},
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{"en": "“He knew and loved us all”", "es": "«Nos conocía y nos amaba a todos»", "fr": "« Il nous connaissait et nous aimait tous »", "pt": "«Ele conhecia-nos e amava-nos a todos»", "it": "«Egli ci conosceva e ci amava tutti»"},
        ),
        label: <String, String>{"en": "Friday abstinence · Stations of the Cross", "es": "Abstinencia de viernes · Viacrucis", "fr": "Abstinence du vendredi · Chemin de croix", "pt": "Abstinência de sexta-feira · Via-Sacra", "it": "Astinenza del venerdì · Via Crucis"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Hope beyond our strength", "es": "Una esperanza mayor que nuestras fuerzas", "fr": "Une espérance plus grande que nos forces", "pt": "Uma esperança maior do que as nossas forças", "it": "Una speranza più grande delle nostre forze"},
        reflection: <String, String>{"en": "Christian hope rests on Christ's promises and on the help of the Holy Spirit. It does not depend on everything going as we planned. If you feel discouraged halfway through Lent, remember that God continues to work in you.", "es": "La esperanza cristiana se apoya en las promesas de Cristo y en la ayuda del Espíritu Santo. No depende de que todo salga como habíamos planeado. Si te sientes desanimado a mitad de la Cuaresma, recuerda que Dios sigue actuando en ti.", "fr": "L’espérance chrétienne repose sur les promesses du Christ et sur l’aide de l’Esprit Saint. Elle ne dépend pas du fait que tout se passe comme nous l’avions prévu. Si vous vous découragez au milieu du Carême, souvenez-vous que Dieu continue d’agir en vous.", "pt": "A esperança cristã assenta nas promessas de Cristo e na ajuda do Espírito Santo. Não depende de tudo correr como tínhamos planeado. Se se sente desanimado a meio da Quaresma, lembre-se de que Deus continua a agir em si.", "it": "La speranza cristiana si fonda sulle promesse di Cristo e sull’aiuto dello Spirito Santo. Non dipende dal fatto che tutto vada come avevamo programmato. Se ti senti scoraggiato a metà della Quaresima, ricorda che Dio continua a operare in te."},
        prayer: <String, String>{"en": "God of hope, when my own strength runs out, hold me in your promises. Amen.", "es": "Dios de la esperanza, cuando se acaben mis fuerzas, sostenme en tus promesas. Amén.", "fr": "Dieu de l’espérance, quand mes forces s’épuisent, soutiens-moi par tes promesses. Amen.", "pt": "Deus da esperança, quando as minhas forças se esgotarem, ampara-me nas tuas promessas. Ámen.", "it": "Dio della speranza, quando le mie forze vengono meno, sostienimi con le tue promesse. Amen."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1817", "es": "Catecismo de la Iglesia Católica 1817", "fr": "Catéchisme de l’Église catholique 1817", "pt": "Catecismo da Igreja Católica 1817", "it": "Catechismo della Chiesa Cattolica 1817"},
          url: "https://www.vatican.va/archive/ENG0015/__P66.HTM",
          quote: <String, String>{"en": "“relying not on our own strength”", "es": "«sin apoyarnos en nuestras propias fuerzas»", "fr": "« en ne comptant pas sur nos propres forces »", "pt": "«sem nos apoiarmos nas nossas próprias forças»", "it": "«senza fare affidamento sulle nostre forze»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Giving thanks", "es": "Dar gracias", "fr": "Rendre grâce", "pt": "Dar graças", "it": "Rendere grazie"},
        reflection: <String, String>{"en": "Gratitude recognises that life is received as a gift. At the end of this week, name three things for which you are thankful, including small or ordinary ones. Let thanksgiving shape the way you come to Mass.", "es": "La gratitud reconoce que recibimos la vida como un don. Al final de esta semana, nombra tres cosas por las que estás agradecido, incluidas cosas pequeñas u ordinarias. Que la acción de gracias marque la manera en que acudes a la misa.", "fr": "La gratitude reconnaît que la vie est reçue comme un don. À la fin de cette semaine, nommez trois choses pour lesquelles vous êtes reconnaissant, même petites ou ordinaires. Que l’action de grâce marque la manière dont vous venez à la messe.", "pt": "A gratidão reconhece que recebemos a vida como um dom. No fim desta semana, enumere três coisas pelas quais está grato, incluindo coisas pequenas ou comuns. Que a ação de graças marque a forma como participa na Missa.", "it": "La gratitudine riconosce che riceviamo la vita come un dono. Alla fine di questa settimana, nomina tre cose per cui sei grato, anche piccole o ordinarie. Il rendimento di grazie accompagni il tuo modo di andare a Messa."},
        prayer: <String, String>{"en": "Father, thank you for the gifts I notice and for those I overlook. Make my heart grateful.", "es": "Padre, gracias por los dones que veo y por los que paso por alto. Haz agradecido mi corazón.", "fr": "Père, merci pour les dons que je remarque et pour ceux qui m’échappent. Rends mon cœur reconnaissant.", "pt": "Pai, dou-te graças pelos dons de que me dou conta e por aqueles que me passam despercebidos. Torna grato o meu coração.", "it": "Padre, ti ringrazio per i doni che noto e per quelli che mi sfuggono. Rendi grato il mio cuore."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2637", "es": "Catecismo de la Iglesia Católica 2637", "fr": "Catéchisme de l’Église catholique 2637", "pt": "Catecismo da Igreja Católica 2637", "it": "Catechismo della Chiesa Cattolica 2637"},
          url: "https://www.vatican.va/archive/ENG0015/__P99.HTM",
          quote: <String, String>{"en": "“Thanksgiving”", "es": "«La acción de gracias»", "fr": "« L’action de grâce »", "pt": "«A ação de graças»", "it": "«Il rendimento di grazie»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Forgiving others", "es": "Perdonar a los demás", "fr": "Pardonner aux autres", "pt": "Perdoar aos outros", "it": "Perdonare gli altri"},
        reflection: <String, String>{"en": "The Lord's Prayer joins our request for forgiveness to our willingness to forgive others. Forgiveness can take time, especially when a wound is deep. Ask God to help you begin, even if all you can do today is pray for the desire to forgive.", "es": "El Padrenuestro une nuestra petición de perdón con nuestra disposición a perdonar a los demás. Perdonar puede llevar tiempo, sobre todo cuando la herida es profunda. Pide a Dios que te ayude a comenzar, aunque hoy solo puedas pedirle el deseo de perdonar.", "fr": "Le Notre Père unit notre demande de pardon à notre volonté de pardonner aux autres. Pardonner peut prendre du temps, surtout lorsque la blessure est profonde. Demandez à Dieu de vous aider à commencer, même si aujourd’hui vous ne pouvez que lui demander le désir de pardonner.", "pt": "O Pai-Nosso une o nosso pedido de perdão à nossa disposição para perdoar aos outros. Perdoar pode levar tempo, sobretudo quando a ferida é profunda. Peça a Deus que o ajude a começar, mesmo que hoje só consiga pedir-lhe o desejo de perdoar.", "it": "Il Padre nostro unisce la nostra richiesta di perdono alla nostra disponibilità a perdonare gli altri. Perdonare può richiedere tempo, soprattutto quando la ferita è profonda. Chiedi a Dio di aiutarti a cominciare, anche se oggi puoi soltanto chiedergli il desiderio di perdonare."},
        prayer: <String, String>{"en": "Father, forgive me as I learn to forgive others. Heal the hurts I carry, and free me from resentment.", "es": "Padre, perdóname mientras aprendo a perdonar a los demás. Sana las heridas que llevo y libérame del rencor.", "fr": "Père, pardonne-moi tandis que j’apprends à pardonner aux autres. Guéris les blessures que je porte et libère-moi du ressentiment.", "pt": "Pai, perdoa-me enquanto aprendo a perdoar aos outros. Cura as feridas que trago comigo e liberta-me do ressentimento.", "it": "Padre, perdonami mentre imparo a perdonare gli altri. Guariscimi le ferite che porto dentro e liberami dal risentimento."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2845", "es": "Catecismo de la Iglesia Católica 2845", "fr": "Catéchisme de l’Église catholique 2845", "pt": "Catecismo da Igreja Católica 2845", "it": "Catechismo della Chiesa Cattolica 2845"},
          url: "https://www.vatican.va/archive/ENG0015/__PAB.HTM",
          quote: <String, String>{"en": "“There is no limit or measure”", "es": "«No hay límite ni medida»", "fr": "« Il n’y a ni limite ni mesure »", "pt": "«Não há limite nem medida»", "it": "«Non c’è limite né misura»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Peace in my heart", "es": "Paz en mi corazón", "fr": "La paix dans mon cœur", "pt": "Paz no meu coração", "it": "Pace nel mio cuore"},
        reflection: <String, String>{"en": "Jesus calls us to peace of heart and warns against anger that feeds hatred. When irritation rises today, pause before speaking. A short prayer can help you answer calmly rather than wound someone further.", "es": "Jesús nos llama a la paz del corazón y nos advierte contra la ira que alimenta el odio. Cuando hoy sientas irritación, detente antes de hablar. Una breve oración puede ayudarte a responder con calma en lugar de herir más a alguien.", "fr": "Jésus nous appelle à la paix du cœur et nous met en garde contre la colère qui nourrit la haine. Si l’irritation monte aujourd’hui, faites une pause avant de parler. Une courte prière peut vous aider à répondre calmement plutôt qu’à blesser davantage quelqu’un.", "pt": "Jesus chama-nos à paz do coração e adverte-nos contra a ira que alimenta o ódio. Quando hoje surgir a irritação, pare antes de falar. Uma breve oração pode ajudá-lo a responder com calma em vez de magoar ainda mais alguém.", "it": "Gesù ci chiama alla pace del cuore e ci mette in guardia contro l’ira che alimenta l’odio. Quando oggi sorge l’irritazione, fermati prima di parlare. Una breve preghiera può aiutarti a rispondere con calma invece di ferire ulteriormente qualcuno."},
        prayer: <String, String>{"en": "Prince of Peace, calm the anger within me. Guard my words and make me an instrument of your peace.", "es": "Príncipe de la Paz, calma la ira que hay en mí. Guarda mis palabras y hazme instrumento de tu paz.", "fr": "Prince de la Paix, apaise la colère qui est en moi. Garde mes paroles et fais de moi un instrument de ta paix.", "pt": "Príncipe da Paz, acalma a ira que há em mim. Guarda as minhas palavras e faz de mim instrumento da tua paz.", "it": "Principe della pace, placa l’ira che è in me. Custodisci le mie parole e fa’ di me uno strumento della tua pace."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2302", "es": "Catecismo de la Iglesia Católica 2302", "fr": "Catéchisme de l’Église catholique 2302", "pt": "Catecismo da Igreja Católica 2302", "it": "Catechismo della Chiesa Cattolica 2302"},
          url: "https://www.vatican.va/archive/ENG0015/__P81.HTM",
          quote: <String, String>{"en": "“peace of heart”", "es": "«paz del corazón»", "fr": "« paix du cœur »", "pt": "«paz do coração»", "it": "«pace del cuore»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Speaking the truth in love", "es": "Decir la verdad con amor", "fr": "Dire la vérité dans l’amour", "pt": "Dizer a verdade com amor", "it": "Dire la verità nell’amore"},
        reflection: <String, String>{"en": "Our words can damage another person's good name, even in casual conversation. Today, avoid gossip and refuse to repeat a story that could harm someone. If an opportunity arises, say something good about a person who is absent.", "es": "Nuestras palabras pueden dañar la buena reputación de otra persona, incluso en una conversación casual. Hoy, evita los chismes y niégate a repetir algo que pueda perjudicar a alguien. Si surge la ocasión, di algo bueno de una persona que esté ausente.", "fr": "Nos paroles peuvent porter atteinte à la réputation d’autrui, même dans une conversation ordinaire. Aujourd’hui, évitez les commérages et refusez de répéter une histoire qui pourrait nuire à quelqu’un. Si l’occasion se présente, dites du bien d’une personne absente.", "pt": "As nossas palavras podem prejudicar o bom nome de outra pessoa, mesmo numa conversa casual. Hoje, evite a murmuração e recuse repetir uma história que possa prejudicar alguém. Se surgir a oportunidade, diga algo de bom sobre uma pessoa que está ausente.", "it": "Le nostre parole possono danneggiare la reputazione di un’altra persona, anche in una conversazione casuale. Oggi evita i pettegolezzi e rifiutati di ripetere una storia che potrebbe nuocere a qualcuno. Se se ne presenta l’occasione, di’ qualcosa di buono su una persona assente."},
        prayer: <String, String>{"en": "Lord, purify my speech. Help me to speak truthfully and to protect the dignity of others.", "es": "Señor, purifica mis palabras. Ayúdame a hablar con verdad y a proteger la dignidad de los demás.", "fr": "Seigneur, purifie mes paroles. Aide-moi à parler avec vérité et à protéger la dignité des autres.", "pt": "Senhor, purifica as minhas palavras. Ajuda-me a falar com verdade e a proteger a dignidade dos outros.", "it": "Signore, purifica le mie parole. Aiutami a parlare secondo verità e a proteggere la dignità degli altri."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2479", "es": "Catecismo de la Iglesia Católica 2479", "fr": "Catéchisme de l’Église catholique 2479", "pt": "Catecismo da Igreja Católica 2479", "it": "Catechismo della Chiesa Cattolica 2479"},
          url: "https://www.vatican.va/archive/ENG0015/__P8K.HTM",
          quote: <String, String>{"en": "“destroy the reputation”", "es": "«destruyen la reputación»", "fr": "« détruisent la réputation »", "pt": "«destroem a reputação»", "it": "«distruggono la reputazione»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "With Mary beneath the Cross", "es": "Con María al pie de la Cruz", "fr": "Avec Marie au pied de la Croix", "pt": "Com Maria aos pés da Cruz", "it": "Con Maria sotto la Croce"},
        reflection: <String, String>{"en": "Mary remained with Jesus at the foot of the Cross. As you pray the Stations, remember her faithful presence. Sometimes we cannot remove another person's pain, but we can stay beside them and pray.", "es": "María permaneció con Jesús al pie de la Cruz. Mientras rezas el Viacrucis, recuerda su presencia fiel. A veces no podemos quitar el dolor de otra persona, pero podemos permanecer a su lado y rezar.", "fr": "Marie est demeurée auprès de Jésus au pied de la Croix. En priant le chemin de croix, souvenez-vous de sa présence fidèle. Parfois, nous ne pouvons pas enlever la souffrance d’une autre personne, mais nous pouvons rester auprès d’elle et prier.", "pt": "Maria permaneceu com Jesus aos pés da Cruz. Enquanto reza a Via-Sacra, recorde a sua presença fiel. Por vezes não podemos tirar a dor de outra pessoa, mas podemos ficar ao seu lado e rezar.", "it": "Maria rimase con Gesù ai piedi della Croce. Mentre preghi la Via Crucis, ricorda la sua presenza fedele. A volte non possiamo togliere il dolore di un’altra persona, ma possiamo restarle accanto e pregare."},
        prayer: <String, String>{"en": "Holy Mary, you stood beside your Son in his Passion. Teach me to remain faithful to those who are suffering.", "es": "Santa María, estuviste junto a tu Hijo en su Pasión. Enséñame a permanecer fiel a quienes sufren.", "fr": "Sainte Marie, vous vous êtes tenue auprès de votre Fils dans sa Passion. Apprenez-moi à demeurer fidèle à ceux qui souffrent.", "pt": "Santa Maria, estivestes junto do vosso Filho na sua Paixão. Ensinai-me a permanecer fiel a quem sofre.", "it": "Santa Maria, sei rimasta accanto a tuo Figlio nella sua Passione. Insegnami a restare fedele a chi soffre."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 969", "es": "Catecismo de la Iglesia Católica 969", "fr": "Catéchisme de l’Église catholique 969", "pt": "Catecismo da Igreja Católica 969", "it": "Catechismo della Chiesa Cattolica 969"},
          url: "https://www.vatican.va/archive/ENG0015/__P2C.HTM",
          quote: <String, String>{"en": "“beneath the cross”", "es": "«al pie de la cruz»", "fr": "« au pied de la croix »", "pt": "«aos pés da cruz»", "it": "«sotto la croce»"},
        ),
        label: <String, String>{"en": "Friday abstinence · Stations of the Cross", "es": "Abstinencia de viernes · Viacrucis", "fr": "Abstinence du vendredi · Chemin de croix", "pt": "Abstinência de sexta-feira · Via-Sacra", "it": "Astinenza del venerdì · Via Crucis"},
      ),
      JourneyDay(
        title: <String, String>{"en": "The example of the saints", "es": "El ejemplo de los santos", "fr": "L’exemple des saints", "pt": "O exemplo dos santos", "it": "L’esempio dei santi"},
        reflection: <String, String>{"en": "The saints went before us and continue to pray for the Church. Their lives show that holiness is possible in many different circumstances. Ask the intercession of a saint whose example encourages you, and imitate one small virtue of theirs.", "es": "Los santos nos precedieron y siguen rezando por la Iglesia. Sus vidas muestran que la santidad es posible en circunstancias muy diversas. Pide la intercesión de un santo cuyo ejemplo te anime e imita alguna pequeña virtud suya.", "fr": "Les saints nous ont précédés et continuent de prier pour l’Église. Leur vie montre que la sainteté est possible dans des circonstances très diverses. Demandez l’intercession d’un saint dont l’exemple vous encourage et imitez l’une de ses petites vertus.", "pt": "Os santos precederam-nos e continuam a rezar pela Igreja. As suas vidas mostram que a santidade é possível em circunstâncias muito diversas. Peça a intercessão de um santo cujo exemplo o anime e imite uma pequena virtude desse santo.", "it": "I santi ci hanno preceduto e continuano a pregare per la Chiesa. Le loro vite mostrano che la santità è possibile in circostanze molto diverse. Chiedi l’intercessione di un santo il cui esempio ti incoraggia e imita una piccola virtù di quel santo."},
        prayer: <String, String>{"en": "Father, thank you for the witness of your saints. Through their prayers, help me to follow Christ each day.", "es": "Padre, gracias por el testimonio de tus santos. Por sus oraciones, ayúdame a seguir a Cristo cada día.", "fr": "Père, merci pour le témoignage de tes saints. Par leurs prières, aide-moi à suivre le Christ chaque jour.", "pt": "Pai, dou-te graças pelo testemunho dos teus santos. Pelas suas orações, ajuda-me a seguir Cristo todos os dias.", "it": "Padre, ti ringrazio per la testimonianza dei tuoi santi. Per le loro preghiere, aiutami a seguire Cristo ogni giorno."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2683", "es": "Catecismo de la Iglesia Católica 2683", "fr": "Catéchisme de l’Église catholique 2683", "pt": "Catecismo da Igreja Católica 2683", "it": "Catechismo della Chiesa Cattolica 2683"},
          url: "https://www.vatican.va/archive/ENG0015/__P9H.HTM",
          quote: <String, String>{"en": "“The witnesses who have preceded us”", "es": "«Los testigos que nos han precedido»", "fr": "« Les témoins qui nous ont précédés »", "pt": "«As testemunhas que nos precederam»", "it": "«I testimoni che ci hanno preceduto»"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Love made practical"},
        reflection: <String, String>{"en": "Charity is loving God above everything and loving our neighbour for his sake. This love is often expressed in unnoticed tasks done at home or at work. Offer today's ordinary duties to God, and do them with care."},
        prayer: <String, String>{"en": "Lord, let everything I do today, even the smallest task, be done out of love for you and for others."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1822", "es": "Catecismo de la Iglesia Católica 1822", "fr": "Catéchisme de l’Église catholique 1822", "pt": "Catecismo da Igreja Católica 1822", "it": "Catechismo della Chiesa Cattolica 1822"},
          url: "https://www.vatican.va/archive/ENG0015/__P66.HTM",
          quote: <String, String>{"en": "“love God above all things”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Loving those who are difficult"},
        reflection: <String, String>{"en": "Jesus asks us to love even our enemies and to be a neighbour to those far from us. Think of someone you find difficult to be around. Pray for that person by name, without needing to pretend that the difficulty does not exist."},
        prayer: <String, String>{"en": "Jesus, you loved us while we were still far from you. Enlarge my heart to include those I struggle to love."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1825", "es": "Catecismo de la Iglesia Católica 1825", "fr": "Catéchisme de l’Église catholique 1825", "pt": "Catecismo da Igreja Católica 1825", "it": "Catechismo della Chiesa Cattolica 1825"},
          url: "https://www.vatican.va/archive/ENG0015/__P66.HTM",
          quote: <String, String>{"en": "“even our enemies”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Courage to persevere"},
        reflection: <String, String>{"en": "Fortitude helps us remain steady when doing good is hard. The coming days lead towards Holy Week. Ask for perseverance, not only to finish Lent, but to keep the habits of prayer and charity that have begun to grow."},
        prayer: <String, String>{"en": "Lord God, give me courage and perseverance. Keep me faithful on the road to Easter and beyond."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1808", "es": "Catecismo de la Iglesia Católica 1808", "fr": "Catéchisme de l’Église catholique 1808", "pt": "Catecismo da Igreja Católica 1808", "it": "Catechismo della Chiesa Cattolica 1808"},
          url: "https://www.vatican.va/archive/ENG0015/__P65.HTM",
          quote: <String, String>{"en": "“firmness in difficulties”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Praying for others"},
        reflection: <String, String>{"en": "Intercession means bringing other people before God. No one is beyond the reach of this prayer. Take a moment to pray for your family, your parish, those preparing for Baptism, and anyone who has no one to pray for them."},
        prayer: <String, String>{"en": "Father, I entrust to you everyone I love and everyone in need. Let your mercy reach them."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2635", "es": "Catecismo de la Iglesia Católica 2635", "fr": "Catéchisme de l’Église catholique 2635", "pt": "Catecismo da Igreja Católica 2635", "it": "Catechismo della Chiesa Cattolica 2635"},
          url: "https://www.vatican.va/archive/ENG0015/__P98.HTM",
          quote: <String, String>{"en": "“asking on behalf of another”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "The faithful service of Saint Joseph"},
        reflection: <String, String>{"en": "Today the Church celebrates the Solemnity of Saint Joseph, who cared for Jesus and Mary. Because a solemnity falls on this Friday, the general obligation of Friday abstinence does not apply. Learn from Joseph's quiet and faithful service. You may still choose to pray the Stations of the Cross."},
        prayer: <String, String>{"en": "Saint Joseph, guardian of the Holy Family, pray for us. Lord, make me faithful in the care of those entrusted to me."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 532", "es": "Catecismo de la Iglesia Católica 532", "fr": "Catéchisme de l’Église catholique 532", "pt": "Catecismo da Igreja Católica 532", "it": "Catechismo della Chiesa Cattolica 532"},
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{"en": "“Jesus' obedience to his mother and legal father”"},
        ),
        label: <String, String>{"en": "Solemnity of Saint Joseph"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Preparing to welcome the King"},
        reflection: <String, String>{"en": "On the eve of Holy Week, remember that Jesus went to Jerusalem knowing the suffering that awaited him. He invites us to follow him there. Set aside some time this coming week for the liturgies of your parish, as far as you are able."},
        prayer: <String, String>{"en": "Lord Jesus, you go before me on the road to Jerusalem. Give me a steadfast heart to follow you this Holy Week."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 554", "es": "Catecismo de la Iglesia Católica 554", "fr": "Catéchisme de l’Église catholique 554", "pt": "Catecismo da Igreja Católica 554", "it": "Catechismo della Chiesa Cattolica 554"},
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{"en": "“must go to Jerusalem”"},
        ),
      ),
      JourneyDay(
        title: <String, String>{"en": "Following the humble King"},
        reflection: <String, String>{"en": "Holy Week begins after the crowds welcomed Jesus into Jerusalem. Throughout his life he showed us humility. As this week unfolds, notice where you seek recognition or control, and choose one opportunity to serve without being noticed."},
        prayer: <String, String>{"en": "Humble Jesus, free me from pride. Help me to welcome you and to serve others as you have served us."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 520", "es": "Catecismo de la Iglesia Católica 520", "fr": "Catéchisme de l’Église catholique 520", "pt": "Catecismo da Igreja Católica 520", "it": "Catechismo della Chiesa Cattolica 520"},
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{"en": "“In humbling himself”"},
        ),
        label: <String, String>{"en": "Holy Week"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Remaining faithful"},
        reflection: <String, String>{"en": "Jesus prayed in Gethsemane in deep anguish, entrusting himself to the Father. Holy Week reminds us that even close disciples struggled to stay faithful. When you face fear or trouble, bring your honest feelings to God and remain with him in prayer."},
        prayer: <String, String>{"en": "Father, in moments of anguish I place myself in your hands. Help me to trust your will."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 612", "es": "Catecismo de la Iglesia Católica 612", "fr": "Catéchisme de l’Église catholique 612", "pt": "Catecismo da Igreja Católica 612", "it": "Catechismo della Chiesa Cattolica 612"},
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{"en": "“in his agony in the garden”"},
        ),
        label: <String, String>{"en": "Holy Week"},
      ),
      JourneyDay(
        title: <String, String>{"en": "God's initiative of love"},
        reflection: <String, String>{"en": "Our salvation begins with God's love. Today, spend a few minutes before a crucifix or simply sit in silence, and consider what it means that Christ died to reconcile us with the Father. If you wish to celebrate the Triduum with a free conscience, this is a good time to seek the sacrament of Reconciliation."},
        prayer: <String, String>{"en": "Father, thank you for loving me first. Reconcile me to yourself, and teach me to forgive."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 620", "es": "Catecismo de la Iglesia Católica 620", "fr": "Catéchisme de l’Église catholique 620", "pt": "Catecismo da Igreja Católica 620", "it": "Catechismo della Chiesa Cattolica 620"},
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{"en": "“Our salvation flows from God's initiative of love”"},
        ),
        label: <String, String>{"en": "Holy Week"},
      ),
      JourneyDay(
        title: <String, String>{"en": "The supper and the washing of feet"},
        reflection: <String, String>{"en": "On the night before he died, Jesus washed the feet of his disciples and gave himself to them at the Last Supper. This evening begins the Paschal Triduum. Join the Mass of the Lord's Supper if you can, and spend some time in prayer with Jesus afterwards."},
        prayer: <String, String>{"en": "Lord Jesus, you gave yourself to us in the Eucharist and served your disciples. Make me humble, and deepen my love for you."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1337", "es": "Catecismo de la Iglesia Católica 1337", "fr": "Catéchisme de l’Église catholique 1337", "pt": "Catecismo da Igreja Católica 1337", "it": "Catechismo della Chiesa Cattolica 1337"},
          url: "https://www.vatican.va/archive/ENG0015/__P3Z.HTM",
          quote: <String, String>{"en": "“he washed their feet”"},
        ),
        label: <String, String>{"en": "Holy Week"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Good Friday: at the foot of the Cross"},
        reflection: <String, String>{"en": "Today the Church keeps the memorial of the Lord's Passion and death. It is a day of fasting and abstinence; observe it according to the guidance of your bishops and your health. Pray the Stations of the Cross, and if possible join the celebration of the Lord's Passion."},
        prayer: <String, String>{"en": "Lord Jesus Christ, you died on the Cross for our salvation. Have mercy on me and on the whole world."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 616", "es": "Catecismo de la Iglesia Católica 616", "fr": "Catéchisme de l’Église catholique 616", "pt": "Catecismo da Igreja Católica 616", "it": "Catechismo della Chiesa Cattolica 616"},
          url: "https://www.vatican.va/archive/ENG0015/__P1O.HTM",
          quote: <String, String>{"en": "“the love of Christ”"},
        ),
        label: <String, String>{"en": "Holy Week · Fasting and abstinence · Stations of the Cross"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Holy Saturday: waiting in silence"},
        reflection: <String, String>{"en": "On Holy Saturday the Church keeps watch beside the tomb of Christ. It is a day for silence and hopeful waiting. This evening the Easter Vigil celebrates the passage from darkness to light. Carry whatever grief or uncertainty you hold into that hope."},
        prayer: <String, String>{"en": "Lord Jesus, even in silence and darkness I trust you. Prepare my heart for the joy of your Resurrection."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 625", "es": "Catecismo de la Iglesia Católica 625", "fr": "Catéchisme de l’Église catholique 625", "pt": "Catecismo da Igreja Católica 625", "it": "Catechismo della Chiesa Cattolica 625"},
          url: "https://www.vatican.va/archive/ENG0015/__P1P.HTM",
          quote: <String, String>{"en": "“Christ's stay in the tomb”"},
        ),
        label: <String, String>{"en": "Holy Week"},
      ),
    ],
    restDays: <JourneyDay>[
      JourneyDay(
        title: <String, String>{"en": "The first Sunday of Lent"},
        reflection: <String, String>{"en": "Sunday celebrates the Lord's Resurrection, and Sundays in Lent are not days of Lenten fasting. Rest from the rhythm of your weekday penances, go to Mass, and give thanks."},
        prayer: <String, String>{"en": "Risen Lord, fill this Sunday with your joy. Renew my strength for the week ahead."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 2177", "es": "Catecismo de la Iglesia Católica 2177", "fr": "Catéchisme de l’Église catholique 2177", "pt": "Catecismo da Igreja Católica 2177", "it": "Catechismo della Chiesa Cattolica 2177"},
          url: "https://www.vatican.va/archive/ENG0015/__P7O.HTM",
          quote: <String, String>{"en": "“Sunday is the day”"},
        ),
        label: <String, String>{"en": "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Listen to him"},
        reflection: <String, String>{"en": "Sunday is a day to gather with the Church and listen to God's word. At the Transfiguration, the disciples saw the glory of Christ, which prepared them for the way of the Cross. Rest today in his presence."},
        prayer: <String, String>{"en": "Father, help me to listen to your beloved Son and to rejoice in him today."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 555", "es": "Catecismo de la Iglesia Católica 555", "fr": "Catéchisme de l’Église catholique 555", "pt": "Catecismo da Igreja Católica 555", "it": "Catechismo della Chiesa Cattolica 555"},
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{"en": "“Jesus discloses his divine glory”"},
        ),
        label: <String, String>{"en": "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{"en": "United in the Eucharist"},
        reflection: <String, String>{"en": "Today is Sunday, the Lord's Day. Rest in God's presence and remember that every week the Eucharist renews the Church's life. Share a meal or some time with others if you can."},
        prayer: <String, String>{"en": "Lord, thank you for the rest and fellowship of this day. Refresh everyone who is weary."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1396", "es": "Catecismo de la Iglesia Católica 1396", "fr": "Catéchisme de l’Église catholique 1396", "pt": "Catecismo da Igreja Católica 1396", "it": "Catechismo della Chiesa Cattolica 1396"},
          url: "https://www.vatican.va/archive/ENG0015/__P42.HTM",
          quote: <String, String>{"en": "“the Eucharist makes the Church.”"},
        ),
        label: <String, String>{"en": "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Rejoice on the Lord's Day"},
        reflection: <String, String>{"en": "This is the Fourth Sunday of Lent, Laetare Sunday, when the Church's joy becomes more visible as Easter draws nearer. Rest today and rejoice in the mercy you have received."},
        prayer: <String, String>{"en": "Lord Jesus, thank you for drawing me close to you. Let your joy grow in me."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 1391", "es": "Catecismo de la Iglesia Católica 1391", "fr": "Catéchisme de l’Église catholique 1391", "pt": "Catecismo da Igreja Católica 1391", "it": "Catechismo della Chiesa Cattolica 1391"},
          url: "https://www.vatican.va/archive/ENG0015/__P42.HTM",
          quote: <String, String>{"en": "“an intimate union with Christ Jesus”"},
        ),
        label: <String, String>{"en": "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{"en": "New life approaching"},
        reflection: <String, String>{"en": "Each Sunday points towards Easter. Today, pause and give thanks for the new life Christ offers. Rest without abandoning your trust in God; tomorrow you can take up your Lenten practices again."},
        prayer: <String, String>{"en": "Risen Christ, lead me into new life. Bless my rest and the people with whom I share this day."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 654", "es": "Catecismo de la Iglesia Católica 654", "fr": "Catéchisme de l’Église catholique 654", "pt": "Catecismo da Igreja Católica 654", "it": "Catechismo della Chiesa Cattolica 654"},
          url: "https://www.vatican.va/archive/ENG0015/__P1S.HTM",
          quote: <String, String>{"en": "“he opens for us the way to a new life”"},
        ),
        label: <String, String>{"en": "Sunday rest"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Palm Sunday"},
        reflection: <String, String>{"en": "Palm Sunday opens Holy Week. The Church remembers Jesus entering Jerusalem as the humble King, and then listens to the account of his Passion. Welcome him today and prepare to walk with him through the days ahead."},
        prayer: <String, String>{"en": "Hosanna, Lord Jesus! Enter my heart as my King, and keep me near you throughout this Holy Week."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 560", "es": "Catecismo de la Iglesia Católica 560", "fr": "Catéchisme de l’Église catholique 560", "pt": "Catecismo da Igreja Católica 560", "it": "Catechismo della Chiesa Cattolica 560"},
          url: "https://www.vatican.va/archive/ENG0015/__P1L.HTM",
          quote: <String, String>{"en": "“on Palm Sunday”"},
        ),
        label: <String, String>{"en": "Holy Week · Palm Sunday"},
      ),
      JourneyDay(
        title: <String, String>{"en": "Easter Sunday"},
        reflection: <String, String>{"en": "Christ is risen! Easter is the greatest feast of the Church's year. Celebrate with joy, and carry into the coming weeks the prayer, simplicity and love you have practised during Lent."},
        prayer: <String, String>{"en": "Risen Lord, thank you for conquering sin and death. Fill me with Easter joy and help me to live as a witness to your new life."},
        source: JourneySource(
          reference: <String, String>{"en": "Catechism of the Catholic Church 638", "es": "Catecismo de la Iglesia Católica 638", "fr": "Catéchisme de l’Église catholique 638", "pt": "Catecismo da Igreja Católica 638", "it": "Catechismo della Chiesa Cattolica 638"},
          url: "https://www.vatican.va/archive/ENG0015/__P1S.HTM",
          quote: <String, String>{"en": "“The Resurrection of Jesus is the crowning truth of our faith”"},
        ),
        label: <String, String>{"en": "Easter Sunday"},
      ),
    ],
  );
}
