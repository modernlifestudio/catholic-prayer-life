import Foundation

/// Words the watch-face complication shows, in the app's five languages.
/// Plain Swift (no .strings files) so the extension needs no resources.
enum ComplicationTexts {
  static let supported = ["en", "es", "fr", "pt", "it"]

  /// The phone app's language when it has been shared, else the watch's.
  static func language(preferred: String?) -> String {
    if let p = preferred?.prefix(2).lowercased(), supported.contains(p) { return p }
    for l in Locale.preferredLanguages {
      let code = String(l.prefix(2)).lowercased()
      if supported.contains(code) { return code }
    }
    return "en"
  }

  static func t(_ key: String, _ lang: String) -> String {
    table[lang]?[key] ?? table["en"]?[key] ?? key
  }

  static func week(_ n: Int, _ lang: String) -> String {
    t("week", lang).replacingOccurrences(of: "%d", with: String(n))
  }

  /// "Advent · Week 3", "Holy Week", "Gaudete Sunday", "Ordinary Time · Week 8".
  static func headline(_ day: LiturgicalDay, _ lang: String) -> String {
    if let f = day.feastKey { return t(f, lang) }
    let season = t(day.seasonKey, lang)
    if day.seasonKey == "lent", day.week == 6 { return t("holyWeek", lang) }
    if let w = day.week { return season + " · " + week(w, lang) }
    return season
  }

  /// One short phrase for the inline and corner slots.
  static func shortHeadline(_ day: LiturgicalDay, _ lang: String) -> String {
    if let f = day.feastKey { return t(f, lang) }
    if day.seasonKey == "lent", day.week == 6 { return t("holyWeek", lang) }
    return t(day.seasonKey, lang)
  }

  static let table: [String: [String: String]] = [
    "en": [
      "galleryName": "Prayer Life",
      "galleryDescription": "Today's feast or season and a prayer for this hour.",
      "advent": "Advent", "christmas": "Christmas", "lent": "Lent", "triduum": "Easter Triduum",
      "easter": "Easter", "ordinary": "Ordinary Time", "week": "Week %d", "holyWeek": "Holy Week",
      "morning": "Morning Offering", "angelus": "The Angelus", "reginaCaeli": "Regina Caeli",
      "mercy": "Divine Mercy Chaplet", "evening": "Evening Offering", "night": "Night Prayer",
      "joyful": "Joyful Mysteries", "sorrowful": "Sorrowful Mysteries",
      "glorious": "Glorious Mysteries", "luminous": "Luminous Mysteries",
      "maryMother": "Mary, Mother of God", "epiphany": "Epiphany", "baptism": "Baptism of the Lord",
      "presentation": "Presentation of the Lord", "joseph": "St Joseph", "annunciation": "Annunciation",
      "ashWednesday": "Ash Wednesday", "laetare": "Laetare Sunday", "palmSunday": "Palm Sunday",
      "holyThursday": "Holy Thursday", "goodFriday": "Good Friday", "holySaturday": "Holy Saturday",
      "easterSunday": "Easter Sunday", "divineMercy": "Divine Mercy Sunday", "ascension": "Ascension",
      "pentecost": "Pentecost", "trinity": "Holy Trinity", "corpusChristi": "Corpus Christi",
      "sacredHeart": "Sacred Heart", "johnBaptist": "Birth of St John the Baptist",
      "peterPaul": "Sts Peter and Paul", "transfiguration": "Transfiguration",
      "assumption": "Assumption", "holyCross": "Holy Cross", "rosaryLady": "Our Lady of the Rosary",
      "allSaints": "All Saints", "allSouls": "All Souls", "christKing": "Christ the King",
      "immaculate": "Immaculate Conception", "guadalupe": "Our Lady of Guadalupe",
      "gaudete": "Gaudete Sunday", "christmasDay": "Christmas Day", "stStephen": "St Stephen",
      "holyFamily": "Holy Family",
    ],
    "es": [
      "galleryName": "Prayer Life",
      "galleryDescription": "La fiesta o el tiempo litúrgico de hoy y una oración para esta hora.",
      "advent": "Adviento", "christmas": "Navidad", "lent": "Cuaresma", "triduum": "Triduo Pascual",
      "easter": "Pascua", "ordinary": "Tiempo Ordinario", "week": "Semana %d", "holyWeek": "Semana Santa",
      "morning": "Ofrecimiento de la mañana", "angelus": "El Ángelus", "reginaCaeli": "Regina Caeli",
      "mercy": "Coronilla de la Misericordia", "evening": "Ofrecimiento de la noche", "night": "Completas",
      "joyful": "Misterios Gozosos", "sorrowful": "Misterios Dolorosos",
      "glorious": "Misterios Gloriosos", "luminous": "Misterios Luminosos",
      "maryMother": "Santa María, Madre de Dios", "epiphany": "Epifanía del Señor",
      "baptism": "Bautismo del Señor", "presentation": "Presentación del Señor", "joseph": "San José",
      "annunciation": "Anunciación del Señor", "ashWednesday": "Miércoles de Ceniza",
      "laetare": "Domingo Laetare", "palmSunday": "Domingo de Ramos", "holyThursday": "Jueves Santo",
      "goodFriday": "Viernes Santo", "holySaturday": "Sábado Santo", "easterSunday": "Domingo de Pascua",
      "divineMercy": "Divina Misericordia", "ascension": "Ascensión del Señor", "pentecost": "Pentecostés",
      "trinity": "Santísima Trinidad", "corpusChristi": "Corpus Christi", "sacredHeart": "Sagrado Corazón",
      "johnBaptist": "Natividad de San Juan Bautista", "peterPaul": "San Pedro y San Pablo",
      "transfiguration": "Transfiguración del Señor", "assumption": "Asunción de la Virgen",
      "holyCross": "Exaltación de la Santa Cruz", "rosaryLady": "Nuestra Señora del Rosario",
      "allSaints": "Todos los Santos", "allSouls": "Fieles Difuntos", "christKing": "Cristo Rey",
      "immaculate": "Inmaculada Concepción", "guadalupe": "Nuestra Señora de Guadalupe",
      "gaudete": "Domingo Gaudete", "christmasDay": "Navidad", "stStephen": "San Esteban",
      "holyFamily": "Sagrada Familia",
    ],
    "fr": [
      "galleryName": "Prayer Life",
      "galleryDescription": "La fête ou le temps liturgique du jour et une prière pour cette heure.",
      "advent": "Avent", "christmas": "Temps de Noël", "lent": "Carême", "triduum": "Triduum pascal",
      "easter": "Temps pascal", "ordinary": "Temps ordinaire", "week": "Semaine %d",
      "holyWeek": "Semaine sainte", "morning": "Offrande du matin", "angelus": "L’Angélus",
      "reginaCaeli": "Regina Caeli", "mercy": "Chapelet de la Miséricorde", "evening": "Offrande du soir",
      "night": "Complies", "joyful": "Mystères joyeux", "sorrowful": "Mystères douloureux",
      "glorious": "Mystères glorieux", "luminous": "Mystères lumineux",
      "maryMother": "Sainte Marie, Mère de Dieu", "epiphany": "Épiphanie", "baptism": "Baptême du Seigneur",
      "presentation": "Présentation du Seigneur", "joseph": "Saint Joseph", "annunciation": "Annonciation",
      "ashWednesday": "Mercredi des Cendres", "laetare": "Dimanche de Laetare",
      "palmSunday": "Dimanche des Rameaux", "holyThursday": "Jeudi saint", "goodFriday": "Vendredi saint",
      "holySaturday": "Samedi saint", "easterSunday": "Dimanche de Pâques",
      "divineMercy": "Divine Miséricorde", "ascension": "Ascension", "pentecost": "Pentecôte",
      "trinity": "Sainte Trinité", "corpusChristi": "Saint-Sacrement", "sacredHeart": "Sacré-Cœur",
      "johnBaptist": "Nativité de saint Jean-Baptiste", "peterPaul": "Saints Pierre et Paul",
      "transfiguration": "Transfiguration", "assumption": "Assomption", "holyCross": "Croix glorieuse",
      "rosaryLady": "Notre-Dame du Rosaire", "allSaints": "Toussaint", "allSouls": "Défunts",
      "christKing": "Christ Roi", "immaculate": "Immaculée Conception",
      "guadalupe": "Notre-Dame de Guadalupe", "gaudete": "Dimanche de Gaudete", "christmasDay": "Noël",
      "stStephen": "Saint Étienne", "holyFamily": "Sainte Famille",
    ],
    "pt": [
      "galleryName": "Prayer Life",
      "galleryDescription": "A festa ou o tempo litúrgico de hoje e uma oração para esta hora.",
      "advent": "Advento", "christmas": "Natal", "lent": "Quaresma", "triduum": "Tríduo Pascal",
      "easter": "Páscoa", "ordinary": "Tempo Comum", "week": "Semana %d", "holyWeek": "Semana Santa",
      "morning": "Oferecimento da manhã", "angelus": "O Ângelus", "reginaCaeli": "Regina Caeli",
      "mercy": "Terço da Misericórdia", "evening": "Oferecimento da noite", "night": "Completas",
      "joyful": "Mistérios Gozosos", "sorrowful": "Mistérios Dolorosos",
      "glorious": "Mistérios Gloriosos", "luminous": "Mistérios Luminosos",
      "maryMother": "Santa Maria, Mãe de Deus", "epiphany": "Epifania do Senhor",
      "baptism": "Batismo do Senhor", "presentation": "Apresentação do Senhor", "joseph": "São José",
      "annunciation": "Anunciação do Senhor", "ashWednesday": "Quarta-feira de Cinzas",
      "laetare": "Domingo Laetare", "palmSunday": "Domingo de Ramos", "holyThursday": "Quinta-feira Santa",
      "goodFriday": "Sexta-feira Santa", "holySaturday": "Sábado Santo", "easterSunday": "Domingo de Páscoa",
      "divineMercy": "Divina Misericórdia", "ascension": "Ascensão do Senhor", "pentecost": "Pentecostes",
      "trinity": "Santíssima Trindade", "corpusChristi": "Corpus Christi", "sacredHeart": "Sagrado Coração",
      "johnBaptist": "Natividade de São João Batista", "peterPaul": "São Pedro e São Paulo",
      "transfiguration": "Transfiguração do Senhor", "assumption": "Assunção de Nossa Senhora",
      "holyCross": "Exaltação da Santa Cruz", "rosaryLady": "Nossa Senhora do Rosário",
      "allSaints": "Todos os Santos", "allSouls": "Fiéis Defuntos", "christKing": "Cristo Rei",
      "immaculate": "Imaculada Conceição", "guadalupe": "Nossa Senhora de Guadalupe",
      "gaudete": "Domingo Gaudete", "christmasDay": "Natal", "stStephen": "Santo Estêvão",
      "holyFamily": "Sagrada Família",
    ],
    "it": [
      "galleryName": "Prayer Life",
      "galleryDescription": "La festa o il tempo liturgico di oggi e una preghiera per quest’ora.",
      "advent": "Avvento", "christmas": "Natale", "lent": "Quaresima", "triduum": "Triduo pasquale",
      "easter": "Pasqua", "ordinary": "Tempo Ordinario", "week": "Settimana %d",
      "holyWeek": "Settimana Santa", "morning": "Offerta del mattino", "angelus": "L’Angelus",
      "reginaCaeli": "Regina Caeli", "mercy": "Coroncina della Misericordia", "evening": "Offerta della sera",
      "night": "Compieta", "joyful": "Misteri Gaudiosi", "sorrowful": "Misteri Dolorosi",
      "glorious": "Misteri Gloriosi", "luminous": "Misteri Luminosi",
      "maryMother": "Maria Madre di Dio", "epiphany": "Epifania del Signore",
      "baptism": "Battesimo del Signore", "presentation": "Presentazione del Signore",
      "joseph": "San Giuseppe", "annunciation": "Annunciazione del Signore",
      "ashWednesday": "Mercoledì delle Ceneri", "laetare": "Domenica Laetare",
      "palmSunday": "Domenica delle Palme", "holyThursday": "Giovedì Santo", "goodFriday": "Venerdì Santo",
      "holySaturday": "Sabato Santo", "easterSunday": "Domenica di Pasqua",
      "divineMercy": "Divina Misericordia", "ascension": "Ascensione del Signore", "pentecost": "Pentecoste",
      "trinity": "Santissima Trinità", "corpusChristi": "Corpus Domini", "sacredHeart": "Sacro Cuore",
      "johnBaptist": "Natività di San Giovanni Battista", "peterPaul": "Santi Pietro e Paolo",
      "transfiguration": "Trasfigurazione del Signore", "assumption": "Assunzione di Maria",
      "holyCross": "Esaltazione della Santa Croce", "rosaryLady": "Beata Vergine del Rosario",
      "allSaints": "Tutti i Santi", "allSouls": "Commemorazione dei Defunti", "christKing": "Cristo Re",
      "immaculate": "Immacolata Concezione", "guadalupe": "Madonna di Guadalupe",
      "gaudete": "Domenica Gaudete", "christmasDay": "Natale", "stStephen": "Santo Stefano",
      "holyFamily": "Santa Famiglia",
    ],
  ]
}
