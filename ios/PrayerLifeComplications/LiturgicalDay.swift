import Foundation

/// Liturgical colour of the day (Roman Rite).
enum LiturgicalColour: String {
  case violet, rose, white, red, green
}

/// What the watch-face complication shows for one civil day. Pure integer
/// date maths (no time zones, no DST), so it is safe in a widget extension
/// and testable anywhere. Mirrors lib/data/liturgical_calendar.dart, with
/// the Christmas season running to the Baptism of the Lord (universal
/// calendar) and the Paschal Triduum shown on its own.
struct LiturgicalDay: Equatable {
  /// advent, christmas, lent, triduum, easter, ordinary
  let seasonKey: String
  /// Week of the season (Advent 1-4, Lent 1-5, Easter 1-7, Ordinary 1-34);
  /// 6 in Lent is Holy Week; nil when there is no week to show.
  let week: Int?
  /// Key of a major feast in ComplicationTexts, or nil on an ordinary day.
  let feastKey: String?
  let colour: LiturgicalColour
}

enum LiturgicalCalc {
  // MARK: Day numbers

  /// Days since 1970-01-01 for a proleptic Gregorian date (H. Hinnant).
  static func dayNumber(_ y: Int, _ m: Int, _ d: Int) -> Int {
    let yy = m <= 2 ? y - 1 : y
    let era = (yy >= 0 ? yy : yy - 399) / 400
    let yoe = yy - era * 400
    let mp = (m + 9) % 12
    let doy = (153 * mp + 2) / 5 + d - 1
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146097 + doe - 719468
  }

  /// 0 = Sunday … 6 = Saturday.
  static func weekday(_ n: Int) -> Int { ((n + 4) % 7 + 7) % 7 }

  static func easter(_ year: Int) -> Int {
    let a = year % 19, b = year / 100, c = year % 100
    let d = b / 4, e = b % 4, f = (b + 8) / 25, g = (b - f + 1) / 3
    let h = (19 * a + b - d - g + 15) % 30
    let i = c / 4, k = c % 4
    let l = (32 + 2 * e + 2 * i - h - k) % 7
    let m = (a + 11 * h + 22 * l) / 451
    let month = (h + l - 7 * m + 114) / 31
    let day = (h + l - 7 * m + 114) % 31 + 1
    return dayNumber(year, month, day)
  }

  /// First Sunday of Advent.
  static func advent(_ year: Int) -> Int {
    let christmas = dayNumber(year, 12, 25)
    let wd = weekday(christmas)
    return christmas - (wd == 0 ? 7 : wd) - 21
  }

  /// Baptism of the Lord: the Sunday after 6 January.
  static func baptism(_ year: Int) -> Int {
    let jan6 = dayNumber(year, 1, 6)
    return jan6 + 7 - weekday(jan6)
  }

  /// Holy Family: the Sunday within the Octave of Christmas, else 30 December.
  static func holyFamily(_ year: Int) -> Int {
    let christmas = dayNumber(year, 12, 25)
    for n in (christmas + 1)...(christmas + 6) where weekday(n) == 0 { return n }
    return dayNumber(year, 12, 30)
  }

  // MARK: The day

  static func day(year: Int, month: Int, day dd: Int) -> LiturgicalDay {
    let n = dayNumber(year, month, dd)
    let e = easter(year)
    let ash = e - 46
    let pentecost = e + 49
    let adv = advent(year)
    let christKing = adv - 7
    let bap = baptism(year)
    let christmas = dayNumber(year, 12, 25)

    // Season and week.
    var season = "ordinary"
    var week: Int? = nil
    var colour = LiturgicalColour.green
    if n >= christmas || n <= bap {
      season = "christmas"; colour = .white
    } else if n >= adv {
      season = "advent"; week = (n - adv) / 7 + 1; colour = .violet
      if n == adv + 14 { colour = .rose }
    } else if n >= ash && n < e - 3 {
      season = "lent"; colour = .violet
      let firstSunday = ash + 4
      week = n < firstSunday ? nil : (n - firstSunday) / 7 + 1
      if n == ash + 25 { colour = .rose }
      if n >= e - 7 { colour = n == e - 7 ? .red : .violet }
    } else if n >= e - 3 && n < e {
      season = "triduum"; colour = n == e - 2 ? .red : (n == e - 3 ? .white : .violet)
    } else if n >= e && n <= pentecost {
      season = "easter"; week = (n - e) / 7 + 1; colour = .white
      if n == pentecost { colour = .red; week = nil }
    } else if n < ash {
      week = 1 + (n - bap) / 7
    } else {
      let sunday = n - weekday(n)
      week = 34 - (christKing - sunday) / 7
    }

    // Major feasts (moveable first: they take precedence).
    var feast: String? = nil
    var feastColour: LiturgicalColour? = nil
    let moveable: [(Int, String, LiturgicalColour?)] = [
      (ash, "ashWednesday", .violet), (ash + 25, "laetare", .rose), (e - 7, "palmSunday", .red),
      (e - 3, "holyThursday", .white), (e - 2, "goodFriday", .red), (e - 1, "holySaturday", .violet),
      (e, "easterSunday", .white), (e + 7, "divineMercy", .white), (e + 39, "ascension", .white),
      (pentecost, "pentecost", .red), (e + 56, "trinity", .white), (e + 60, "corpusChristi", .white),
      (e + 68, "sacredHeart", .white), (christKing, "christKing", .white), (adv + 14, "gaudete", .rose),
      (bap, "baptism", .white), (holyFamily(year), "holyFamily", .white),
    ]
    for (day, key, c) in moveable where day == n { feast = key; feastColour = c; break }

    if feast == nil {
      // 8 December on an Advent Sunday moves to Monday 9 December.
      let dec8 = dayNumber(year, 12, 8)
      let immaculate = weekday(dec8) == 0 ? dec8 + 1 : dec8
      if n == immaculate { feast = "immaculate"; feastColour = .white }
    }
    if feast == nil {
      let fixed: [(Int, Int, String, LiturgicalColour)] = [
        (1, 1, "maryMother", .white), (1, 6, "epiphany", .white), (2, 2, "presentation", .white),
        (3, 19, "joseph", .white), (3, 25, "annunciation", .white), (6, 24, "johnBaptist", .white),
        (6, 29, "peterPaul", .red), (8, 6, "transfiguration", .white), (8, 15, "assumption", .white),
        (9, 14, "holyCross", .red), (10, 7, "rosaryLady", .white), (11, 1, "allSaints", .white),
        (11, 2, "allSouls", .violet), (12, 12, "guadalupe", .white), (12, 25, "christmasDay", .white),
        (12, 26, "stStephen", .red),
      ]
      // St Joseph and the Annunciation never show in Holy Week or the Easter Octave
      // (they are transferred); nor does a weekday feast replace a Lent/Advent Sunday,
      // except the solemnities that keep their day.
      let inHolyWeekOrOctave = n >= e - 7 && n <= e + 7
      for (m, d, key, c) in fixed where m == month && d == dd {
        if (key == "joseph" || key == "annunciation") && inHolyWeekOrOctave { break }
        if weekday(n) == 0 && (season == "advent" || season == "lent")
          && !["joseph", "annunciation"].contains(key) { break }
        feast = key; feastColour = c; break
      }
    }

    return LiturgicalDay(seasonKey: season, week: week, feastKey: feast, colour: feastColour ?? colour)
  }

  /// Rosary mysteries by weekday (Rosarium Virginis Mariae 38).
  static func mysteriesKey(year: Int, month: Int, day: Int) -> String {
    switch weekday(dayNumber(year, month, day)) {
    case 1, 6: return "joyful"
    case 2, 5: return "sorrowful"
    case 4: return "luminous"
    default: return "glorious"
    }
  }

  /// Prayer for the hour shown on the watch face.
  static func promptKey(hour: Int, seasonKey: String) -> String {
    switch hour {
    case 5..<12: return "morning"
    case 12..<15: return seasonKey == "easter" ? "reginaCaeli" : "angelus"
    case 15..<18: return "mercy"
    case 18..<22: return "evening"
    default: return "night"
    }
  }

  /// Hours at which the prompt changes (timeline entries).
  static let promptHours = [0, 5, 12, 15, 18, 22]
}
