/// Related words for search, so "grief" also finds prayers for the
/// departed, eternal rest, comfort and hope, and common Spanish, French,
/// Portuguese and Italian words find the book's English prayers.
/// Values are word starts matched against the English corpus.
class SearchSynonyms {
  const SearchSynonyms._();

  static const Map<String, List<String>> _related = <String, List<String>>{
    'grief': <String>['bereave', 'loss', 'mourn', 'departed', 'death', 'eternal', 'comfort', 'sorrow'],
    'grieving': <String>['grief', 'bereave', 'mourn', 'departed', 'comfort'],
    'bereavement': <String>['grief', 'mourn', 'departed', 'loss', 'eternal'],
    'loss': <String>['grief', 'bereave', 'departed', 'comfort'],
    'anxiety': <String>['anxi', 'worry', 'fear', 'peace', 'calm', 'trust', 'stress'],
    'anxious': <String>['anxi', 'worry', 'fear', 'peace', 'trust'],
    'worry': <String>['anxi', 'fear', 'peace', 'trust'],
    'stress': <String>['anxi', 'worry', 'peace', 'calm'],
    'fear': <String>['afraid', 'courage', 'protect', 'trust'],
    'scared': <String>['fear', 'afraid', 'courage', 'protect'],
    'sick': <String>['ill', 'heal', 'health', 'disease', 'surgery'],
    'illness': <String>['sick', 'heal', 'health', 'disease'],
    'cancer': <String>['heal', 'sick', 'surgery', 'ill'],
    'surgery': <String>['operation', 'heal', 'doctor', 'surgeon'],
    'operation': <String>['surgery', 'heal', 'doctor'],
    'depression': <String>['despair', 'darkness', 'hope', 'sorrow', 'lonel'],
    'depressed': <String>['despair', 'darkness', 'hope', 'sorrow'],
    'lonely': <String>['lonel', 'alone', 'comfort'],
    'loneliness': <String>['lonel', 'alone', 'comfort'],
    'anger': <String>['angry', 'forgiv', 'patien', 'peace'],
    'angry': <String>['anger', 'forgiv', 'patien', 'peace'],
    'temptation': <String>['tempt', 'purity', 'strength', 'protect'],
    'decision': <String>['discern', 'guidance', 'wisdom', 'choice'],
    'job': <String>['work', 'employ', 'provide'],
    'work': <String>['job', 'employ', 'labour', 'labor'],
    'unemployed': <String>['work', 'job', 'employ', 'provide'],
    'money': <String>['financ', 'debt', 'provide', 'poverty'],
    'debt': <String>['financ', 'money', 'provide'],
    'exam': <String>['exam', 'study', 'student', 'wisdom'],
    'exams': <String>['exam', 'study', 'student', 'wisdom'],
    'baby': <String>['unborn', 'pregnan', 'child', 'birth'],
    'pregnancy': <String>['pregnan', 'unborn', 'child', 'birth', 'mother'],
    'marriage': <String>['marri', 'spouse', 'husband', 'wife'],
    'husband': <String>['spouse', 'marri'],
    'wife': <String>['spouse', 'marri'],
    'kids': <String>['child', 'son', 'daughter', 'famil'],
    'children': <String>['child', 'son', 'daughter', 'famil'],
    'sleep': <String>['night', 'evening', 'rest'],
    'night': <String>['night', 'evening', 'sleep'],
    'morning': <String>['morning', 'offering', 'day'],
    'thanks': <String>['thank', 'grati', 'prais'],
    'gratitude': <String>['thank', 'grati', 'prais'],
    'forgiveness': <String>['forgiv', 'mercy', 'contrition'],
    'dying': <String>['death', 'departed', 'eternal', 'last'],
    'death': <String>['dying', 'departed', 'eternal'],
  };

  /// Common words in the app's other languages, mapped to English starts.
  static const Map<String, List<String>> _foreign = <String, List<String>>{
    // Spanish
    'duelo': <String>['grief', 'mourn', 'departed'], 'luto': <String>['grief', 'mourn', 'departed'],
    'enfermo': <String>['sick', 'ill', 'heal'], 'enfermedad': <String>['sick', 'ill', 'heal'],
    'sanación': <String>['heal'], 'curación': <String>['heal'], 'ansiedad': <String>['anxi', 'worry', 'peace'],
    'miedo': <String>['fear', 'afraid'], 'paz': <String>['peace'], 'esperanza': <String>['hope'],
    'familia': <String>['famil'], 'hijos': <String>['child', 'son', 'daughter'], 'niños': <String>['child'],
    'trabajo': <String>['work', 'job'], 'empleo': <String>['employ', 'work'], 'dinero': <String>['money', 'financ'],
    'matrimonio': <String>['marri'], 'muerte': <String>['death', 'dying'], 'difuntos': <String>['departed', 'dead'],
    'gracias': <String>['thank', 'grati'], 'perdón': <String>['forgiv', 'mercy'], 'noche': <String>['night', 'evening'],
    'mañana': <String>['morning'], 'protección': <String>['protect'], 'fuerza': <String>['strength'],
    'rosario': <String>['rosary'], 'virgen': <String>['mary', 'virgin'], 'ángel': <String>['angel'],
    'santo': <String>['saint'], 'santa': <String>['saint'], 'cirugía': <String>['surgery'], 'operación': <String>['surgery', 'operation'],
    // French
    'deuil': <String>['grief', 'mourn', 'departed'], 'malade': <String>['sick', 'ill', 'heal'],
    'maladie': <String>['sick', 'ill', 'heal'], 'guérison': <String>['heal'], 'opération': <String>['surgery', 'operation'], 'chirurgie': <String>['surgery'], 'anxiété': <String>['anxi', 'worry', 'peace'],
    'peur': <String>['fear', 'afraid'], 'paix': <String>['peace'], 'espérance': <String>['hope'], 'espoir': <String>['hope'],
    'famille': <String>['famil'], 'enfants': <String>['child'], 'travail': <String>['work', 'job'],
    'argent': <String>['money', 'financ'], 'mariage': <String>['marri'], 'mort': <String>['death', 'dying'],
    'défunts': <String>['departed', 'dead'], 'merci': <String>['thank'], 'pardon': <String>['forgiv', 'mercy'],
    'nuit': <String>['night', 'evening'], 'matin': <String>['morning'], 'force': <String>['strength'],
    'chapelet': <String>['rosary'], 'vierge': <String>['mary', 'virgin'], 'ange': <String>['angel'],
    // Portuguese
    'doente': <String>['sick', 'ill', 'heal'], 'doença': <String>['sick', 'ill', 'heal'], 'cura': <String>['heal'],
    'ansiedade': <String>['anxi', 'worry', 'peace'], 'medo': <String>['fear', 'afraid'], 'esperança': <String>['hope'],
    'família': <String>['famil'], 'filhos': <String>['child', 'son', 'daughter'], 'crianças': <String>['child'],
    'trabalho': <String>['work', 'job'], 'emprego': <String>['employ', 'work'], 'dinheiro': <String>['money', 'financ'],
    'casamento': <String>['marri'], 'morte': <String>['death', 'dying'], 'falecidos': <String>['departed', 'dead'],
    'gratidão': <String>['thank', 'grati'], 'perdão': <String>['forgiv', 'mercy'], 'noite': <String>['night', 'evening'],
    'manhã': <String>['morning'], 'proteção': <String>['protect'], 'força': <String>['strength'],
    'terço': <String>['rosary'], 'rosário': <String>['rosary'], 'virgem': <String>['mary', 'virgin'], 'anjo': <String>['angel'],
    'cirurgia': <String>['surgery'],
    // Italian
    'lutto': <String>['grief', 'mourn', 'departed'], 'malato': <String>['sick', 'ill', 'heal'],
    'malattia': <String>['sick', 'ill', 'heal'], 'guarigione': <String>['heal'], 'ansia': <String>['anxi', 'worry', 'peace'],
    'paura': <String>['fear', 'afraid'], 'pace': <String>['peace'], 'speranza': <String>['hope'],
    'famiglia': <String>['famil'], 'figli': <String>['child', 'son', 'daughter'], 'bambini': <String>['child'],
    'lavoro': <String>['work', 'job'], 'soldi': <String>['money', 'financ'], 'denaro': <String>['money', 'financ'],
    'defunti': <String>['departed', 'dead'], 'grazie': <String>['thank'], 'perdono': <String>['forgiv', 'mercy'],
    'notte': <String>['night', 'evening'], 'mattina': <String>['morning'], 'protezione': <String>['protect'],
    'forza': <String>['strength'], 'vergine': <String>['mary', 'virgin'], 'angelo': <String>['angel'],
    'intervento': <String>['surgery', 'operation'],
  };

  /// Word starts related to [term] (never including [term] itself).
  static List<String> forTerm(String term) => <String>[
    ...?_related[term],
    ...?_foreign[term],
  ].where((String s) => s != term).toList();
}
