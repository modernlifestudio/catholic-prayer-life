import 'strings_130.dart';
import 'ui_copy.dart';

/// Strings added for part 2 of 1.3.0: the gentle prayer chain with mercy
/// days, and the novena and Lent journeys. Every key ships in all five app
/// languages; English follows the device region (British by default,
/// American when the region is the United States). {0}, {1} are filled in.
class S130b {
  const S130b._();

  static String t(String key, [List<Object> args = const <Object>[]]) {
    final String code = UiCopy.code;
    String s =
        (code == 'en' && S130.american ? strings130b['en-US']![key] : null) ??
        strings130b[code]?[key] ??
        strings130b['en']![key] ??
        key;
    for (int i = 0; i < args.length; i++) {
      s = s.replaceAll('{$i}', '${args[i]}');
    }
    return s;
  }
}

const Map<String, Map<String, String>>
strings130b = <String, Map<String, String>>{
  'en': <String, String>{
    'chainTitle': 'Your prayer chain',
    'chainDaysOne': '1 day of prayer',
    'chainDays': '{0} days of prayer',
    'chainMercy': 'A mercy day kept your chain.',
    'chainMercyLeft': 'Mercy days left this week: {0}',
    'chainEmpty': 'Your prayed days will gather here.',
    'chainWelcome': 'Welcome back — every day is a fresh start.',
    'chainShow': 'Show prayer chain',
    'chainShowSub': 'A gentle count of your days of prayer, with mercy days.',
  },
  'en-US': <String, String>{},
  'es': <String, String>{
    'chainTitle': 'Tu cadena de oración',
    'chainDaysOne': '1 día de oración',
    'chainDays': '{0} días de oración',
    'chainMercy': 'Un día de misericordia mantuvo tu cadena.',
    'chainMercyLeft': 'Días de misericordia que quedan esta semana: {0}',
    'chainEmpty': 'Tus días de oración se reunirán aquí.',
    'chainWelcome': 'Bienvenido de nuevo: cada día es un nuevo comienzo.',
    'chainShow': 'Mostrar la cadena de oración',
    'chainShowSub':
        'Una cuenta amable de tus días de oración, con días de misericordia.',
  },
  'fr': <String, String>{
    'chainTitle': 'Votre chaîne de prière',
    'chainDaysOne': '1 jour de prière',
    'chainDays': '{0} jours de prière',
    'chainMercy': 'Un jour de miséricorde a gardé votre chaîne.',
    'chainMercyLeft': 'Jours de miséricorde restants cette semaine : {0}',
    'chainEmpty': 'Vos jours de prière se rassembleront ici.',
    'chainWelcome': 'Bon retour — chaque jour est un nouveau départ.',
    'chainShow': 'Afficher la chaîne de prière',
    'chainShowSub':
        'Un décompte doux de vos jours de prière, avec des jours de miséricorde.',
  },
  'pt': <String, String>{
    'chainTitle': 'A sua corrente de oração',
    'chainDaysOne': '1 dia de oração',
    'chainDays': '{0} dias de oração',
    'chainMercy': 'Um dia de misericórdia manteve a sua corrente.',
    'chainMercyLeft': 'Dias de misericórdia restantes esta semana: {0}',
    'chainEmpty': 'Os seus dias de oração vão reunir-se aqui.',
    'chainWelcome': 'Bem-vindo de volta — cada dia é um novo começo.',
    'chainShow': 'Mostrar a corrente de oração',
    'chainShowSub':
        'Uma contagem suave dos seus dias de oração, com dias de misericórdia.',
  },
  'it': <String, String>{
    'chainTitle': 'La tua catena di preghiera',
    'chainDaysOne': '1 giorno di preghiera',
    'chainDays': '{0} giorni di preghiera',
    'chainMercy': 'Un giorno di misericordia ha custodito la tua catena.',
    'chainMercyLeft': 'Giorni di misericordia rimasti questa settimana: {0}',
    'chainEmpty': 'I tuoi giorni di preghiera si raccoglieranno qui.',
    'chainWelcome': 'Bentornato — ogni giorno è un nuovo inizio.',
    'chainShow': 'Mostra la catena di preghiera',
    'chainShowSub':
        'Un conteggio gentile dei tuoi giorni di preghiera, con giorni di misericordia.',
  },
};
