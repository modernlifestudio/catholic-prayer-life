import '../core/s12.dart';
import '../core/strings_170.dart';
import '../core/ui_copy.dart';
import '../models/prayer.dart';
import 'app_storage.dart';
import 'prayer_l10n.dart';
import 'prayer_repository.dart';

class ChapletStep {
  const ChapletStep({
    required this.label,
    required this.text,
    this.decade,
    this.bead,
    this.inEnglish = false,
  });

  final String label;
  final String text;
  final int? decade;
  final int? bead;
  final bool inEnglish;
}

/// The Chaplet of Divine Mercy in the form given in St Faustina's Diary,
/// no. 476, with the standard wording published by Vatican News.
class DivineMercy {
  const DivineMercy._();

  static const String progressKey = 'divine_mercy_progress_v1';
  static const String optionalKey = 'divine_mercy_optional_closing_v1';

  static const Map<String, String> sources = <String, String>{
    'en': 'https://www.vaticannews.va/en/prayers/divine-mercy-chaplet.html',
    'es':
        'https://www.vaticannews.va/es/oraciones/coronilla-de-la-divina-misericordia.html',
    'fr':
        'https://www.vaticannews.va/fr/priere/chapelet-de-la-divine-misericorde.html',
    'pt':
        'https://www.vaticannews.va/pt/oracoes/terco-da-divina-misericordia.html',
    'it':
        'https://www.vaticannews.va/it/preghiere/coroncina-della-misericordia.html',
  };

  static String get sourceUrl => sources[UiCopy.code] ?? sources['en']!;

  static const Map<String, List<String>> words = <String, List<String>>{
    'en': <String>[
      'Eternal Father, I offer you the Body and Blood, Soul and Divinity of Your dearly Beloved Son, Our Lord, Jesus Christ, in atonement for our sins and those of the whole world.',
      'For the sake of His sorrowful Passion, have mercy on us and on the whole world.',
      'Holy God, Holy Mighty One, Holy Immortal One, have mercy on us and on the whole world.',
      'Eternal God, in whom mercy is endless and the treasury of compassion inexhaustible, look kindly upon us and increase Your mercy in us, that in difficult moments we might not despair nor become despondent, but with great confidence submit ourselves to Your holy will, which is Love and Mercy itself.',
    ],
    'es': <String>[
      'Padre Eterno, Te ofrezco el Cuerpo, la Sangre, el Alma y la Divinidad de Tu amadísimo Hijo, Nuestro Señor Jesucristo, como propiciación de nuestros pecados y los del mundo entero.',
      'Por Su dolorosa Pasión, ten misericordia de nosotros y del mundo entero.',
      'Santo Dios, Santo Fuerte, Santo Inmortal, ten misericordia de nosotros y del mundo entero.',
      'Oh Dios Eterno, en quien la misericordia es infinita y el tesoro de compasión inagotable, vuelve a nosotros Tu mirada bondadosa y aumenta Tu misericordia en nosotros, para que en momentos difíciles no nos desesperemos ni nos desalentemos, sino que, con gran confianza, nos sometamos a Tu santa voluntad, que es el Amor y la Misericordia mismos. Amén.',
    ],
    'fr': <String>[
      'Père Éternel, je T’offre le corps et le sang, l’âme et la divinité de Ton Fils bien-aimé, notre Seigneur Jésus-Christ, en réparation de nos péchés et de ceux du monde entier.',
      'Par Sa douloureuse Passion, sois miséricordieux pour nous et pour le monde entier.',
      'Saint Dieu, Saint Fort, Saint Immortel, aie pitié de nous et du monde entier.',
      'Dieu, Père Miséricordieux, Toi qui as révélé Ton amour dans Ton Fils Jésus-Christ, et l’as reversé sur nous dans l’Esprit Saint Consolateur, nous Te confions aujourd’hui le destin du monde et de chaque homme. Penche-Toi sur nos péchés, guéris notre faiblesse, vaincs tout mal, fais que tous les habitants de la terre fassent l’expérience de Ta Miséricorde, afin qu’en Toi, Dieu Un et Trine, ils trouvent toujours la source de l’espérance. Père Éternel, pour la douloureuse Passion et la Résurrection de Ton Fils, accorde-nous ta miséricorde ainsi qu’au monde entier. Amen.',
    ],
    'pt': <String>[
      'Eterno Pai, eu Vos ofereço o Corpo e Sangue, a Alma e Divindade de Vosso diletíssimo Filho, Nosso Senhor Jesus Cristo, em expiação dos nossos pecados e do mundo inteiro.',
      'Pela Sua dolorosa Paixão, tende misericórdia de nós e do mundo inteiro.',
      'Deus Santo, Deus Forte, Deus Imortal, tende piedade de nós e do mundo inteiro.',
      'Ó Deus eterno, em quem a misericórdia é insondável e o tesouro da compaixão é inesgotável, olhai propício para nós e multiplicai em nós a Vossa misericórdia, para que não desesperemos nos momentos difíceis, nem esmoreçamos, mas nos submetamos com grande confiança à Vossa santa vontade, que é Amor e a própria Misericórdia.',
    ],
    'it': <String>[
      'Eterno Padre, Ti offro il Corpo e il Sangue, l’anima e la Divinità del Tuo dilettissimo Figlio e Signore nostro Gesù Cristo, in espiazione dei nostri peccati e di quelli del mondo intero.',
      'Per la Sua dolorosa Passione, abbi misericordia di noi e del mondo intero.',
      'Santo Dio, Santo Forte, Santo Immortale, abbi pietà di noi e del mondo intero.',
      'Dio, Padre Misericordioso, che hai rivelato il Tuo amore nel Figlio Tuo Gesù Cristo, e l’hai riversato su di noi nello Spirito Santo Consolatore, Ti affidiamo oggi i destini del mondo e di ogni uomo. Chinati su di noi peccatori, risana la nostra debolezza, sconfiggi ogni male, fa’ che tutti gli abitanti della terra sperimentino la Tua Misericordia, affinché in Te, Dio Uno e Trino, trovino sempre la fonte della speranza. Eterno Padre, per la dolorosa Passione e la Risurrezione del Tuo Figlio, abbi misericordia di noi e del mondo intero. Amen.',
    ],
  };

  static bool get optionalClosing => AppStorage.getStr(optionalKey) == '1';

  static void setOptionalClosing(bool on) =>
      AppStorage.setStrQuiet(optionalKey, on ? '1' : '0');

  static Prayer? book(String id) {
    for (final Prayer p in PrayerRepository.allPrayers) {
      if (p.bookId == id) return p;
    }
    return null;
  }

  static ({String text, bool inEnglish})? bookWords(String id) {
    final Prayer? p = book(id);
    if (p == null) return null;
    final Prayer shown = PrayerL10n.shown(p);
    final List<String> paragraphs = id == 'cpl-0007'
        ? shown.paragraphs
              .where(
                (String s) =>
                    s.trim() != p.title.trim() && s.trim() != 'The Our Father',
              )
              .toList()
        : shown.paragraphs;
    return (
      text: paragraphs.join(id == 'cpl-0007' ? '\n' : '\n\n'),
      inEnglish: UiCopy.code != 'en' && !PrayerL10n.isTranslated(p),
    );
  }

  static List<ChapletStep> steps({bool? closing}) {
    final List<String> w = words[UiCopy.code] ?? words['en']!;
    final List<ChapletStep> out = <ChapletStep>[];
    void add(String label, String id) {
      final ({String text, bool inEnglish})? b = bookWords(id);
      if (b != null) {
        out.add(
          ChapletStep(label: label, text: b.text, inEnglish: b.inEnglish),
        );
      }
    }

    add(S12.t('stepSign'), 'cpl-0001');
    add(S12.t('stepOurFather'), 'cpl-0007');
    add(S12.t('stepHailMary'), 'cpl-0004');
    add(S12.t('stepCreed'), 'cpl-0014');
    for (int d = 1; d <= 5; d++) {
      out.add(ChapletStep(label: S170.t('largeBead'), text: w[0], decade: d));
      for (int b = 1; b <= 10; b++) {
        out.add(
          ChapletStep(
            label: S170.t('smallBead', <Object>[b]),
            text: w[1],
            decade: d,
            bead: b,
          ),
        );
      }
    }
    for (int i = 1; i <= 3; i++) {
      out.add(
        ChapletStep(label: S170.t('invocation', <Object>[i]), text: w[2]),
      );
    }
    if (closing ?? optionalClosing) {
      out.add(ChapletStep(label: S170.t('optionalClosing'), text: w[3]));
    }
    add(S12.t('stepSign'), 'cpl-0001');
    return out;
  }

  static int get savedStep =>
      int.tryParse(AppStorage.getStr(progressKey) ?? '') ?? 0;

  static void saveStep(int i) =>
      AppStorage.setStrQuiet(progressKey, i <= 0 ? null : i.toString());
}
