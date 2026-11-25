import SwiftUI
import UserNotifications
import WatchKit

/// 1.2.0: a lit candle with a short prayer timer, and a gentle daily
/// reminder. Local only: the timer and the reminder are scheduled on the
/// watch itself. UNTESTED on a real watch (written without a Mac or a watch).
struct CandleTimerView: View {
  @EnvironmentObject var store: WatchStore
  @State private var minutes = 3
  @State private var endsAt: Date?
  @State private var finished = false
  @State private var flicker = false

  private static let choices = [1, 3, 5]
  private static let endNoticeID = "prayerlife.watch.candle.end"

  var body: some View {
    ScrollView {
      VStack(spacing: 8) {
        CandleShape(flicker: flicker)
          .frame(width: 30, height: 70)
          .onAppear {
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { flicker = true }
          }
        Text(store.label("watchCandle", "A moment with Jesus")).font(.headline)
        if let end = endsAt {
          Text(timerInterval: Date()...end, countsDown: true)
            .font(.title3.monospacedDigit())
          Button(store.label("watchEnd", "End")) { stop(done: false) }
        } else {
          if finished { Text(store.label("watchAmen", "Amen.")).font(.body) }
          Picker("", selection: $minutes) {
            ForEach(Self.choices, id: \.self) { m in Text("\(m) min").tag(m) }
          }
          .frame(height: 50)
          Button(store.label("watchBegin", "Begin")) { start() }
        }
        Divider()
        ReminderRow()
      }
    }
  }

  private func start() {
    let end = Date().addingTimeInterval(TimeInterval(minutes * 60))
    endsAt = end
    finished = false
    // A gentle tap at the end even if the wrist is lowered.
    let content = UNMutableNotificationContent()
    content.title = store.label("watchCandle", "A moment with Jesus")
    content.body = store.label("watchAmen", "Amen.")
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(minutes * 60), repeats: false)
    UNUserNotificationCenter.current().add(
      UNNotificationRequest(identifier: Self.endNoticeID, content: content, trigger: trigger))
    DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(minutes * 60)) {
      if let e = endsAt, e <= Date().addingTimeInterval(1) { stop(done: true) }
    }
  }

  private func stop(done: Bool) {
    endsAt = nil
    finished = done
    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [Self.endNoticeID])
    if done { WKInterfaceDevice.current().play(.success) }
  }
}

/// A simple drawn candle: a warm flame over a short wick.
struct CandleShape: View {
  var flicker: Bool
  var body: some View {
    VStack(spacing: 0) {
      Ellipse()
        .fill(
          RadialGradient(
            colors: [Color(red: 1, green: 0.93, blue: 0.7), Color(red: 0.96, green: 0.65, blue: 0.2)],
            center: .bottom, startRadius: 2, endRadius: 30)
        )
        .frame(width: flicker ? 18 : 16, height: flicker ? 40 : 36)
        .shadow(color: Color.orange.opacity(0.6), radius: flicker ? 10 : 6)
      Rectangle().fill(Color.gray).frame(width: 2, height: 10)
    }
  }
}

/// One daily reminder at a chosen hour, scheduled on the watch.
struct ReminderRow: View {
  @EnvironmentObject var store: WatchStore
  @AppStorage("prayerlife.watch.remind.on") private var on = false
  @AppStorage("prayerlife.watch.remind.hour") private var hour = 21

  private static let id = "prayerlife.watch.remind.daily"

  var body: some View {
    VStack(alignment: .leading) {
      Toggle(store.label("watchRemind", "Daily reminder"), isOn: $on)
        .onChange(of: on) { _, _ in apply() }
      if on {
        Picker(store.label("watchRemindTime", "Time"), selection: $hour) {
          ForEach(6..<23, id: \.self) { h in Text(String(format: "%02d:00", h)).tag(h) }
        }
        .frame(height: 50)
        .onChange(of: hour) { _, _ in apply() }
      }
    }
  }

  private func apply() {
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [Self.id])
    guard on else { return }
    center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
      guard granted else { return }
      let content = UNMutableNotificationContent()
      content.title = "Prayer Life"
      content.body = store.label("watchRemindBody", "A quiet moment to pray.")
      var when = DateComponents()
      when.hour = hour
      let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: true)
      center.add(UNNotificationRequest(identifier: Self.id, content: content, trigger: trigger))
    }
  }
}
