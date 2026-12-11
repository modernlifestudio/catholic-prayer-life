import 'ui_copy.dart';

/// Strings added for 1.2.6: the home-screen widget choice in Settings.
/// Every key ships in all five app languages.
class S126 {
  const S126._();

  static String t(String key) =>
      strings126[UiCopy.code]?[key] ?? strings126['en']![key] ?? key;
}

const Map<String, Map<String, String>> strings126 =
    <String, Map<String, String>>{
      'en': <String, String>{
        'widgetRow': 'Home Screen widget',
        'widgetAuto': 'Automatic (Morning / Evening)',
        'widgetAutoShort': 'Automatic',
        'widgetLabel': 'Prayer',
        'widgetMorning': 'Morning',
        'widgetEvening': 'Evening',
        'w_our-father': 'Our Father',
        'w_hail-mary': 'Hail Mary',
        'w_glory-be': 'Glory Be',
        'w_morning': 'Morning Offering',
        'w_evening': 'Evening Offering',
        'w_st-michael': 'St Michael the Archangel',
        'w_memorare': 'The Memorare',
        'w_guardian-angel': 'Guardian Angel',
        'w_hail-holy-queen': 'Hail, Holy Queen',
      },
      'es': <String, String>{
        'widgetRow': 'Widget de la pantalla de inicio',
        'widgetAuto': 'Automático (mañana / noche)',
        'widgetAutoShort': 'Automático',
        'widgetLabel': 'Oración',
        'widgetMorning': 'Mañana',
        'widgetEvening': 'Noche',
        'w_our-father': 'Padre nuestro',
        'w_hail-mary': 'Ave María',
        'w_glory-be': 'Gloria',
        'w_morning': 'Ofrecimiento de la mañana',
        'w_evening': 'Ofrecimiento de la noche',
        'w_st-michael': 'San Miguel Arcángel',
        'w_memorare': 'Acordaos (Memorare)',
        'w_guardian-angel': 'Ángel de la guarda',
        'w_hail-holy-queen': 'La Salve',
      },
      'fr': <String, String>{
        'widgetRow': 'Widget de l’écran d’accueil',
        'widgetAuto': 'Automatique (matin / soir)',
        'widgetAutoShort': 'Automatique',
        'widgetLabel': 'Prière',
        'widgetMorning': 'Matin',
        'widgetEvening': 'Soir',
        'w_our-father': 'Notre Père',
        'w_hail-mary': 'Je vous salue, Marie',
        'w_glory-be': 'Gloire au Père',
        'w_morning': 'Offrande du matin',
        'w_evening': 'Offrande du soir',
        'w_st-michael': 'Saint Michel Archange',
        'w_memorare': 'Souvenez-vous (Memorare)',
        'w_guardian-angel': 'Ange gardien',
        'w_hail-holy-queen': 'Salut, ô Reine',
      },
      'pt': <String, String>{
        'widgetRow': 'Widget do ecrã principal',
        'widgetAuto': 'Automático (manhã / noite)',
        'widgetAutoShort': 'Automático',
        'widgetLabel': 'Oração',
        'widgetMorning': 'Manhã',
        'widgetEvening': 'Noite',
        'w_our-father': 'Pai-Nosso',
        'w_hail-mary': 'Ave-Maria',
        'w_glory-be': 'Glória ao Pai',
        'w_morning': 'Oferecimento da manhã',
        'w_evening': 'Oferecimento da noite',
        'w_st-michael': 'São Miguel Arcanjo',
        'w_memorare': 'Lembrai-vos (Memorare)',
        'w_guardian-angel': 'Anjo da Guarda',
        'w_hail-holy-queen': 'Salve Rainha',
      },
      'it': <String, String>{
        'widgetRow': 'Widget della schermata Home',
        'widgetAuto': 'Automatico (mattino / sera)',
        'widgetAutoShort': 'Automatico',
        'widgetLabel': 'Preghiera',
        'widgetMorning': 'Mattino',
        'widgetEvening': 'Sera',
        'w_our-father': 'Padre nostro',
        'w_hail-mary': 'Ave Maria',
        'w_glory-be': 'Gloria al Padre',
        'w_morning': 'Offerta del mattino',
        'w_evening': 'Offerta della sera',
        'w_st-michael': 'San Michele Arcangelo',
        'w_memorare': 'Ricordati (Memorare)',
        'w_guardian-angel': 'Angelo custode',
        'w_hail-holy-queen': 'Salve Regina',
      },
    };
