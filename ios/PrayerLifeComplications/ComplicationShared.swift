import Foundation

/// Optional hand-off from the Watch app to the complication through the App
/// Group group.com.modernlife.catholicPrayer: the phone's prayer of the day
/// (14 dated titles) and the app language. When the App Group is not in the
/// provisioning profiles, containerURL is nil, nothing is read or written,
/// and the complication uses its own built-in liturgical calendar. Never
/// crashes either way. Compiled into both PrayerLifeWatch and
/// PrayerLifeComplications.
enum ComplicationShared {
  static let appGroup = "group.com.modernlife.catholicPrayer"
  private static let prayersKey = "complication.prayers.v1"
  private static let langKey = "complication.lang.v1"

  struct Snapshot {
    let prayers: [String: String]  // "yyyy-MM-dd" -> title
    let lang: String?
  }

  private static var defaults: UserDefaults? {
    guard FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) != nil
    else { return nil }
    return UserDefaults(suiteName: appGroup)
  }

  static func read() -> Snapshot? {
    guard let d = defaults else { return nil }
    let prayers = d.dictionary(forKey: prayersKey) as? [String: String] ?? [:]
    let lang = d.string(forKey: langKey)
    if prayers.isEmpty && lang == nil { return nil }
    return Snapshot(prayers: prayers, lang: lang)
  }

  /// Called by the Watch app whenever a payload arrives from the iPhone.
  @discardableResult
  static func write(payload: [String: Any]) -> Bool {
    guard let d = defaults, !payload.isEmpty else { return false }
    var map: [String: String] = [:]
    for item in payload["prayers"] as? [[String: Any]] ?? [] {
      if let date = item["date"] as? String, let title = item["title"] as? String, !title.isEmpty {
        map[date] = title
      }
    }
    d.set(map, forKey: prayersKey)
    if let lang = payload["lang"] as? String, !lang.isEmpty { d.set(lang, forKey: langKey) }
    return true
  }
}
