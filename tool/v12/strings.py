# Generates lib/v12/strings.dart: UI strings for the 1.2.0 additions in
# en, es, fr, pt, it. Sentence case throughout (Tom, 25 Nov: no all-caps).
import json, pathlib
L = ['en','es','fr','pt','it']
T = {
'hub_pray': ['Pray','Rezar','Prier','Rezar','Pregare'],
'hub_prepare': ['Confession and Mass','Confesión y Misa','Confession et messe','Confissão e Missa','Confessione e Messa'],
'hub_family': ['Family','Familia','Famille','Família','Famiglia'],
'hub_remember': ['Those who have died','Los difuntos','Les défunts','Os falecidos','I defunti'],
'hubLine_pray': ['Rosary, daily routine, a moment with Jesus, novenas','Rosario, rutina diaria, un momento con Jesús, novenas','Chapelet, routine du jour, un moment avec Jésus, neuvaines','Terço, rotina diária, um momento com Jesus, novenas','Rosario, routine quotidiana, un momento con Gesù, novene'],
'hubLine_prepare': ['Examination of conscience, coming back, before and after Mass','Examen de conciencia, volver, antes y después de Misa','Examen de conscience, revenir, avant et après la messe','Exame de consciência, voltar, antes e depois da Missa','Esame di coscienza, tornare, prima e dopo la Messa'],
'hubLine_family': ['Who leads tonight, a breath prayer, prayers at home','Quién dirige hoy, oración de respiración, oraciones en casa','Qui guide ce soir, prière du souffle, prières à la maison','Quem conduz hoje, oração da respiração, orações em casa','Chi guida stasera, preghiera del respiro, preghiere in casa'],
'hubLine_remember': ['Your loved ones, what the Church teaches, what to say','Tus seres queridos, lo que enseña la Iglesia, qué decir','Vos proches, ce que l’Église enseigne, que dire','Os seus entes queridos, o que a Igreja ensina, o que dizer','I tuoi cari, cosa insegna la Chiesa, cosa dire'],
'scriptureLabel': ['Scripture','Escritura','Écriture','Escritura','Scrittura'],
'scriptureForThis': ['Scripture for this','Escritura para esto','L’Écriture pour ceci','Escritura para isto','Scrittura per questo'],
'scriptureDra': ['Douay-Rheims Bible, in English','Biblia Douay-Rheims, en inglés','Bible Douay-Rheims, en anglais','Bíblia Douay-Rheims, em inglês','Bibbia Douay-Rheims, in inglese'],
'scriptureLocked': ['Scripture for every need is part of Prayer Life Complete.','La Escritura para cada necesidad forma parte de Prayer Life Complete.','L’Écriture pour chaque besoin fait partie de Prayer Life Complete.','A Escritura para cada necessidade faz parte do Prayer Life Complete.','La Scrittura per ogni necessità fa parte di Prayer Life Complete.'],
'scriptureToday': ['Scripture for today','Escritura de hoy','L’Écriture du jour','Escritura de hoje','Scrittura di oggi'],
'massReadings': ['Today’s Mass readings','Lecturas de la Misa de hoy','Lectures de la messe du jour','Leituras da Missa de hoje','Letture della Messa di oggi'],
'popeIntention': ['The Pope’s intention this month','La intención del Papa este mes','L’intention du Pape ce mois-ci','A intenção do Papa este mês','L’intenzione del Papa questo mese'],
'popeIntentionLink': ['Read the full intention','Leer la intención completa','Lire l’intention complète','Ler a intenção completa','Leggi l’intenzione completa'],
'popeNoYear': ['See this month’s intention on the Pope’s Worldwide Prayer Network.','Consulta la intención de este mes en la Red Mundial de Oración del Papa.','Voir l’intention du mois sur le Réseau mondial de prière du Pape.','Veja a intenção deste mês na Rede Mundial de Oração do Papa.','Vedi l’intenzione del mese sulla Rete mondiale di preghiera del Papa.'],
'churchPrayer': ['Pray','Rezar','Prier','Rezar','Pregare'],
'bookLink': ['The book on Amazon','El libro en Amazon','Le livre sur Amazon','O livro na Amazon','Il libro su Amazon'],
'bookLinkSub': ['The prayer book this app is built on','El libro de oraciones en que se basa la app','Le livre de prières à l’origine de l’app','O livro de orações em que a app se baseia','Il libro di preghiere su cui si basa l’app'],
'musicCredit': ['Music: Erik Satie, Gymnopédie No. 1, played by Robin Alciatore (Musopen), public domain.','Música: Erik Satie, Gymnopédie n.º 1, interpretada por Robin Alciatore (Musopen), dominio público.','Musique : Erik Satie, Gymnopédie n° 1, jouée par Robin Alciatore (Musopen), domaine public.','Música: Erik Satie, Gymnopédie n.º 1, tocada por Robin Alciatore (Musopen), domínio público.','Musica: Erik Satie, Gymnopédie n. 1, suonata da Robin Alciatore (Musopen), pubblico dominio.'],
'prayersFor_confession': ['Prayers before and after Confession','Oraciones antes y después de la confesión','Prières avant et après la confession','Orações antes e depois da confissão','Preghiere prima e dopo la confessione'],
'prayersFor_mass': ['Prayers before and after Mass','Oraciones antes y después de Misa','Prières avant et après la messe','Orações antes e depois da Missa','Preghiere prima e dopo la Messa'],
'prayersFor_family': ['Family prayers and graces','Oraciones en familia y bendición de la mesa','Prières en famille et bénédicités','Orações em família e ação de graças','Preghiere in famiglia e benedizioni della mensa'],
'prayersFor_remember': ['Prayers for the dead','Oraciones por los difuntos','Prières pour les défunts','Orações pelos falecidos','Preghiere per i defunti'],
'nPrayers': ['{0} prayers','{0} oraciones','{0} prières','{0} orações','{0} preghiere'],
'rowRoutine': ['Daily routine','Rutina diaria','Routine du jour','Rotina diária','Routine quotidiana'],
'rowRoutineSub': ['Morning, midday and evening','Mañana, mediodía y noche','Matin, midi et soir','Manhã, meio-dia e noite','Mattino, mezzogiorno e sera'],
'rowRosary': ['The Rosary','El Rosario','Le chapelet','O Terço','Il Rosario'],
'rowRosarySub': ['Today’s mysteries, bead by bead','Los misterios de hoy, cuenta a cuenta','Les mystères du jour, grain par grain','Os mistérios de hoje, conta a conta','I misteri di oggi, grano per grano'],
'rowDevotions': ['Novenas and devotions','Novenas y devociones','Neuvaines et dévotions','Novenas e devoções','Novene e devozioni'],
'rowDevotionsSub': ['Litanies, the Stations, nine-day novenas','Letanías, el Vía Crucis, novenas de nueve días','Litanies, chemin de croix, neuvaines','Ladainhas, Via-Sacra, novenas de nove dias','Litanie, Via Crucis, novene di nove giorni'],
'momentTitle': ['A moment with Jesus','Un momento con Jesús','Un moment avec Jésus','Um momento com Jesus','Un momento con Gesù'],
'momentSub': ['A lit candle and quiet time','Una vela encendida y un rato de silencio','Une bougie allumée et un temps de silence','Uma vela acesa e um tempo de silêncio','Una candela accesa e un tempo di silenzio'],
'momentInvite': ['Sit quietly. He is here with you.','Quédate en silencio. Él está aquí contigo.','Restez en silence. Il est là avec vous.','Fique em silêncio. Ele está aqui consigo.','Resta in silenzio. Egli è qui con te.'],
'momentDone': ['Amen.','Amén.','Amen.','Ámen.','Amen.'],
'momentEnd': ['End','Terminar','Terminer','Terminar','Termina'],
'momentStart': ['Begin','Empezar','Commencer','Começar','Inizia'],
'minutes': ['{0} min','{0} min','{0} min','{0} min','{0} min'],
'momentMusic': ['Gentle music','Música suave','Musique douce','Música suave','Musica dolce'],
'momentMusicCredit': ['Satie, Gymnopédie No. 1','Satie, Gymnopédie n.º 1','Satie, Gymnopédie n° 1','Satie, Gymnopédie n.º 1','Satie, Gymnopédie n. 1'],
'momentLocked': ['Longer times and music are part of Prayer Life Complete.','Los tiempos más largos y la música forman parte de Prayer Life Complete.','Les durées plus longues et la musique font partie de Prayer Life Complete.','Tempos mais longos e música fazem parte do Prayer Life Complete.','Tempi più lunghi e musica fanno parte di Prayer Life Complete.'],
'breathTitle': ['Breath prayer','Oración de respiración','Prière du souffle','Oração da respiração','Preghiera del respiro'],
'breathSub': ['A few words, prayed with each breath','Pocas palabras, rezadas con cada respiración','Quelques mots, priés à chaque souffle','Poucas palavras, rezadas a cada respiração','Poche parole, pregate a ogni respiro'],
'breathParents': ['For a busy parent: one breath at a time','Para padres atareados: una respiración cada vez','Pour un parent débordé : un souffle à la fois','Para pais ocupados: uma respiração de cada vez','Per un genitore indaffarato: un respiro alla volta'],
'breathHow': ['Say the first line as you breathe in, the second as you breathe out.','Di la primera línea al inspirar y la segunda al espirar.','Dites la première ligne en inspirant, la seconde en expirant.','Diga a primeira linha ao inspirar e a segunda ao expirar.','Di’ la prima riga inspirando, la seconda espirando.'],
'breathAnother': ['Another prayer','Otra oración','Une autre prière','Outra oração','Un’altra preghiera'],
'aboutPrayer': ['About these prayers','Sobre estas oraciones','À propos de ces prières','Sobre estas orações','Su queste preghiere'],
'groupConfession': ['Confession','Confesión','Confession','Confissão','Confessione'],
'groupMass': ['Mass','Misa','Messe','Missa','Messa'],
'groupGuidance': ['Guidance','Orientación','Repères','Orientação','Indicazioni'],
'rowExamination': ['Examination of conscience','Examen de conciencia','Examen de conscience','Exame de consciência','Esame di coscienza'],
'wheelTitle': ['Who leads tonight?','¿Quién dirige hoy?','Qui guide ce soir ?','Quem conduz hoje?','Chi guida stasera?'],
'wheelSub': ['Spin to choose, then gentle prompts','Gira para elegir y luego sugerencias','Tournez pour choisir, puis des idées','Gire para escolher e depois sugestões','Gira per scegliere, poi qualche spunto'],
'wheelHow': ['Add the names of the people praying, then spin. Whoever it lands on leads.','Añade los nombres de quienes rezan y gira. Dirige a quien le toque.','Ajoutez les prénoms de ceux qui prient, puis tournez. Celui sur qui elle s’arrête guide.','Adicione os nomes de quem reza e gire. Conduz quem for sorteado.','Aggiungi i nomi di chi prega, poi gira. Guida chi viene scelto.'],
'wheelSpin': ['Spin','Girar','Tourner','Girar','Gira'],
'wheelLeads': ['{0} leads tonight','Hoy dirige {0}','{0} guide ce soir','{0} conduz hoje','Stasera guida {0}'],
'wheelPrompts': ['You might pray','Podéis rezar','Vous pourriez prier','Podem rezar','Potreste pregare'],
'wheelWho': ['Who is praying','Quién reza','Qui prie','Quem reza','Chi prega'],
'wheelAdd': ['Add a name','Añadir un nombre','Ajouter un prénom','Adicionar um nome','Aggiungi un nome'],
'wheelLocked': ['Family prayer time is part of Prayer Life Complete.','La oración en familia forma parte de Prayer Life Complete.','La prière en famille fait partie de Prayer Life Complete.','A oração em família faz parte do Prayer Life Complete.','La preghiera in famiglia fa parte di Prayer Life Complete.'],
'familyLocked': ['Family prayers are part of Prayer Life Complete.','Las oraciones en familia forman parte de Prayer Life Complete.','Les prières en famille font partie de Prayer Life Complete.','As orações em família fazem parte do Prayer Life Complete.','Le preghiere in famiglia fanno parte di Prayer Life Complete.'],
'onDeviceOnly': ['Names stay on this device.','Los nombres se quedan en este dispositivo.','Les prénoms restent sur cet appareil.','Os nomes ficam neste dispositivo.','I nomi restano su questo dispositivo.'],
'add': ['Add','Añadir','Ajouter','Adicionar','Aggiungi'],
'cancel': ['Cancel','Cancelar','Annuler','Cancelar','Annulla'],
'remove': ['Remove','Quitar','Retirer','Remover','Rimuovi'],
'lovedOnes': ['Your loved ones','Tus seres queridos','Vos proches','Os seus entes queridos','I tuoi cari'],
'lovedOnesEmpty': ['Add someone who has died to pray for them by name.','Añade a alguien que ha fallecido para rezar por él por su nombre.','Ajoutez une personne décédée pour prier pour elle par son nom.','Adicione alguém que faleceu para rezar por ele pelo nome.','Aggiungi una persona defunta per pregare per lei per nome.'],
'lovedOnesAdd': ['Add someone','Añadir a alguien','Ajouter quelqu’un','Adicionar alguém','Aggiungi qualcuno'],
'lightCandle': ['Light a candle','Encender una vela','Allumer une bougie','Acender uma vela','Accendi una candela'],
'writeAbout': ['Write about this intention','Escribir sobre esta intención','Écrire sur cette intention','Escrever sobre esta intenção','Scrivi su questa intenzione'],
'novenaStart': ['Start this novena today','Empezar esta novena hoy','Commencer cette neuvaine aujourd’hui','Começar esta novena hoje','Inizia questa novena oggi'],
'novenaDay': ['Day {0} of 9','Día {0} de 9','Jour {0} sur 9','Dia {0} de 9','Giorno {0} di 9'],
'novenaDone': ['Novena complete','Novena terminada','Neuvaine achevée','Novena concluída','Novena conclusa'],
'novenaStop': ['Stop','Detener','Arrêter','Parar','Interrompi'],
'novenaRemind': ['Remind me each evening','Recordármelo cada tarde','Me le rappeler chaque soir','Lembrar-me todas as noites','Ricordamelo ogni sera'],
'novenaNotifTitle': ['Your novena','Tu novena','Votre neuvaine','A sua novena','La tua novena'],
'novenaNotifBody': ['Day {0}: {1}','Día {0}: {1}','Jour {0} : {1}','Dia {0}: {1}','Giorno {0}: {1}'],
'watchCandle': ['A moment with Jesus','Un momento con Jesús','Un moment avec Jésus','Um momento com Jesus','Un momento con Gesù'],
'watchBegin': ['Begin','Empezar','Commencer','Começar','Inizia'],
'watchEnd': ['End','Terminar','Terminer','Terminar','Termina'],
'watchAmen': ['Amen.','Amén.','Amen.','Ámen.','Amen.'],
'watchRemind': ['Daily reminder','Recordatorio diario','Rappel quotidien','Lembrete diário','Promemoria quotidiano'],
'watchRemindBody': ['A quiet moment to pray.','Un momento tranquilo para rezar.','Un moment de calme pour prier.','Um momento tranquilo para rezar.','Un momento tranquillo per pregare.'],
'watchRemindTime': ['Time','Hora','Heure','Hora','Ora'],
}
P = [
 ['Thank God for one good thing today','Dad gracias a Dios por algo bueno de hoy','Remerciez Dieu pour une bonne chose aujourd’hui','Agradeçam a Deus uma coisa boa de hoje','Ringraziate Dio per una cosa bella di oggi'],
 ['Pray for someone who is ill','Rezad por alguien que está enfermo','Priez pour quelqu’un de malade','Rezem por alguém que está doente','Pregate per qualcuno che è malato'],
 ['Thank God for our food and those who provide it','Dad gracias por la comida y por quienes la proveen','Remerciez Dieu pour la nourriture et ceux qui la fournissent','Agradeçam a comida e quem a providencia','Ringraziate per il cibo e per chi lo procura'],
 ['Ask Jesus to stay with us tonight','Pedid a Jesús que se quede con nosotros esta noche','Demandez à Jésus de rester avec nous cette nuit','Peçam a Jesus que fique connosco esta noite','Chiedete a Gesù di restare con noi stanotte'],
 ['Ask Mary to pray for our family','Pedid a María que rece por nuestra familia','Demandez à Marie de prier pour notre famille','Peçam a Maria que reze pela nossa família','Chiedete a Maria di pregare per la nostra famiglia'],
 ['Pray for safety for everyone we love','Rezad por la seguridad de todos los que queremos','Priez pour la sécurité de tous ceux que nous aimons','Rezem pela segurança de todos os que amamos','Pregate per la sicurezza di tutti quelli che amiamo'],
 ['Pray for someone who is lonely','Rezad por alguien que está solo','Priez pour quelqu’un qui est seul','Rezem por alguém que está sozinho','Pregate per qualcuno che è solo'],
 ['Say sorry to God for one thing','Pedid perdón a Dios por una cosa','Demandez pardon à Dieu pour une chose','Peçam perdão a Deus por uma coisa','Chiedete perdono a Dio per una cosa'],
 ['Pray for those who have died','Rezad por los difuntos','Priez pour les défunts','Rezem pelos falecidos','Pregate per i defunti'],
 ['Pray for peace in the world','Rezad por la paz en el mundo','Priez pour la paix dans le monde','Rezem pela paz no mundo','Pregate per la pace nel mondo'],
 ['Pray for the Pope and our priests','Rezad por el Papa y nuestros sacerdotes','Priez pour le Pape et nos prêtres','Rezem pelo Papa e pelos nossos padres','Pregate per il Papa e i nostri sacerdoti'],
 ['Ask St Joseph to protect our home','Pedid a san José que proteja nuestro hogar','Demandez à saint Joseph de protéger notre maison','Peçam a São José que proteja o nosso lar','Chiedete a san Giuseppe di proteggere la nostra casa'],
]
for k,v in T.items(): assert len(v)==5,k
for v in P: assert len(v)==5
def q(s): return json.dumps(s, ensure_ascii=False).replace('$','\\$')
out=["// GENERATED by tool/v12/strings.py; do not edit by hand.","import '../core/ui_copy.dart';","","/// UI strings for the 1.2.0 additions (hubs, moment, wheel, novena).","class V12 {","  const V12._();","","  static String t(String key, [List<Object> args = const <Object>[]]) {","    String s = _s[UiCopy.code]?[key] ?? _s['en']![key] ?? key;","    for (int i = 0; i < args.length; i++) {","      s = s.replaceAll('{$i}', '${args[i]}');","    }","    return s;","  }","","  /// Gentle family prompts: topics, not prayers.","  static List<String> prompts() => _p[UiCopy.code] ?? _p['en']!;","","  static const Map<String, Map<String, String>> _s = <String, Map<String, String>>{"]
for i,l in enumerate(L):
  out.append(f"    '{l}': <String, String>{{")
  for k,v in T.items(): out.append(f"      '{k}': {q(v[i])},")
  out.append("    },")
out.append("  };");out.append("");out.append("  static const Map<String, List<String>> _p = <String, List<String>>{")
for i,l in enumerate(L):
  out.append(f"    '{l}': <String>[")
  for v in P: out.append(f"      {q(v[i])},")
  out.append("    ],")
out.append("  };");out.append("}")
pathlib.Path('lib/v12/strings.dart').write_text('\n'.join(out)+'\n')
print(len(T),'keys')
