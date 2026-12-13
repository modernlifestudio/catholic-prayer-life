import Foundation
import WatchConnectivity
import WidgetKit

struct DayPrayer: Identifiable {
  let date: String
  let title: String
  let text: String
  let attribution: String
  let note: String
  var id: String { date }
}

struct WatchIntention: Identifiable {
  let name: String
  let date: String?
  var id: String { name }
}

struct RosaryStepItem {
  let label: String
  let text: String
  let decade: Int?
  let bead: Int?
  let mystery: String?
}

struct RosarySet {
  let name: String
  let steps: [RosaryStepItem]
}

/// Holds the last payload the iPhone sent (WatchConnectivity application
/// context) and keeps a copy in the watch's own UserDefaults so the app
/// works when the phone is out of reach.
final class WatchStore: NSObject, ObservableObject, WCSessionDelegate {
  private static let storageKey = "prayerlife.watch.payload.v1"

  @Published private(set) var payload: [String: Any] = [:]

  override init() {
    super.init()
    if let data = UserDefaults.standard.data(forKey: Self.storageKey),
      let saved = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        as? [String: Any]
    {
      payload = saved
      // Watch face complications: share the saved copy (App Group, when present).
      ComplicationShared.write(payload: saved)
    }
    if WCSession.isSupported() {
      WCSession.default.delegate = self
      WCSession.default.activate()
    }
  }

  // MARK: Reading the payload

  var hasData: Bool { !payload.isEmpty }

  func label(_ key: String, _ fallback: String) -> String {
    (payload["labels"] as? [String: String])?[key] ?? fallback
  }

  static func ymd(_ date: Date) -> String {
    let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
  }

  /// Today's prayer by the watch's own date; nil once the phone's week runs out.
  func prayerForToday(_ now: Date = Date()) -> DayPrayer? {
    let today = Self.ymd(now)
    let days = payload["prayers"] as? [[String: Any]] ?? []
    guard let d = days.first(where: { ($0["date"] as? String) == today }) else { return nil }
    return DayPrayer(
      date: today,
      title: d["title"] as? String ?? "",
      text: d["text"] as? String ?? "",
      attribution: d["attribution"] as? String ?? "",
      note: d["note"] as? String ?? "")
  }

  var intentions: [WatchIntention] {
    let list = payload["intentions"] as? [[String: Any]] ?? []
    return list.compactMap { item in
      guard let name = item["name"] as? String, !name.isEmpty else { return nil }
      return WatchIntention(name: name, date: item["date"] as? String)
    }
  }

  /// The mystery set for the watch's weekday (1 = Monday … 7 = Sunday).
  func rosaryForToday(_ now: Date = Date()) -> RosarySet? {
    let weekday = Calendar(identifier: .gregorian).component(.weekday, from: now)  // 1 = Sunday
    let isoWeekday = weekday == 1 ? 7 : weekday - 1
    guard let byDay = payload["rosaryByWeekday"] as? [String: String],
      let setKey = byDay["\(isoWeekday)"],
      let sets = payload["rosary"] as? [String: Any],
      let set = sets[setKey] as? [String: Any]
    else { return nil }
    let steps = (set["steps"] as? [[String: Any]] ?? []).map { s in
      RosaryStepItem(
        label: s["label"] as? String ?? "",
        text: s["text"] as? String ?? "",
        decade: (s["decade"] as? NSNumber)?.intValue,
        bead: (s["bead"] as? NSNumber)?.intValue,
        mystery: s["mystery"] as? String)
    }
    return RosarySet(name: set["name"] as? String ?? "", steps: steps)
  }

  // MARK: WatchConnectivity

  /// Keeps the newest copy only (sentAt is an ISO-8601 UTC string).
  private func apply(_ context: [String: Any]) {
    guard !context.isEmpty else { return }
    DispatchQueue.main.async {
      let incoming = context["sentAt"] as? String ?? ""
      let current = self.payload["sentAt"] as? String ?? ""
      if !current.isEmpty, !incoming.isEmpty, incoming < current { return }
      if let data = try? PropertyListSerialization.data(fromPropertyList: context, format: .binary, options: 0) {
        UserDefaults.standard.set(data, forKey: Self.storageKey)
      }
      self.payload = context
      // Watch face complications pick up the new prayer of the day at once.
      ComplicationShared.write(payload: context)
      WidgetCenter.shared.reloadAllTimelines()
    }
  }

  /// 1.2.6: ask the iPhone for the latest copy when the saved one is
  /// missing, has run out of days, or is over a day old. The iPhone app
  /// answers in the background (it does not need to be opened).
  func refreshIfNeeded(_ now: Date = Date()) {
    guard WCSession.isSupported() else { return }
    let session = WCSession.default
    guard session.activationState == .activated, session.isReachable else { return }
    var stale = !hasData || prayerForToday(now) == nil
    if let sent = payload["sentAt"] as? String,
      let date = ISO8601DateFormatter.lenient(sent)
    {
      stale = stale || now.timeIntervalSince(date) > 24 * 3600
    }
    guard stale else { return }
    session.sendMessage(["request": "payload"], replyHandler: { _ in }, errorHandler: { _ in })
  }

  func session(
    _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    apply(session.receivedApplicationContext)
    DispatchQueue.main.async { self.refreshIfNeeded() }
  }

  func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
    apply(applicationContext)
  }

  /// Fallback delivery from the iPhone (transferUserInfo).
  func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
    apply(userInfo)
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.refreshIfNeeded() }
  }
}

extension ISO8601DateFormatter {
  /// Parses Dart's toIso8601String() (with or without fractional seconds).
  static func lenient(_ s: String) -> Date? {
    let f = ISO8601DateFormatter()
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let d = f.date(from: s) { return d }
    f.formatOptions = [.withInternetDateTime]
    return f.date(from: s)
  }
}
