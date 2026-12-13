import Combine
import SwiftUI

struct ContentView: View {
  @EnvironmentObject var store: WatchStore
  @State private var page = ContentView.startPage

  /// The simulator screenshot step picks a page with the launch argument
  /// `-PLWatchPage N` (0 today, 1 intentions, 2 rosary, 3 candle), which
  /// lands in the argument domain of UserDefaults. Users never pass launch
  /// arguments, so this is always 0 in normal use.
  static var startPage: Int {
    let n = UserDefaults.standard.integer(forKey: "PLWatchPage")
    return (0...3).contains(n) ? n : 0
  }

  var body: some View {
    TabView(selection: $page) {
      TodayView().tag(0)
      IntentionsView().tag(1)
      RosaryCounterView().tag(2)
      CandleTimerView().tag(3)
    }
    .tabViewStyle(.verticalPage)
    // A tap on a watch face complication opens the app on Today.
    .onOpenURL { url in
      if url.scheme == "prayerlifewatch" { page = 0 }
    }
  }
}

struct TodayView: View {
  @EnvironmentObject var store: WatchStore
  @Environment(\.scenePhase) private var scenePhase
  /// Re-read at midnight and whenever the app becomes active, so the prayer
  /// of the day moves on even if the app stays open across midnight.
  @State private var now = Date()

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 6) {
        Text(store.label("watchToday", "Prayer of the day"))
          .font(.footnote)
          .foregroundStyle(.secondary)
        if let p = store.prayerForToday(now) {
          Text(p.title).font(.headline)
          Text(p.text).font(.body)
          if !p.attribution.isEmpty {
            Text(p.attribution).font(.footnote).italic().foregroundStyle(.secondary)
          }
          if !p.note.isEmpty {
            Text(p.note).font(.caption2).foregroundStyle(.secondary)
          }
        } else {
          Text(store.label("watchStale", "Open Prayer Life on your iPhone to update."))
            .font(.footnote)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .onReceive(
      NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
        .receive(on: RunLoop.main)
    ) { _ in now = Date() }
    .onChange(of: scenePhase) { _, phase in
      if phase == .active { now = Date() }
    }
  }
}

struct IntentionsView: View {
  @EnvironmentObject var store: WatchStore

  var body: some View {
    let items = store.intentions
    List {
      Section(header: Text(store.label("watchIntentions", "Intentions"))) {
        if items.isEmpty {
          Text(
            store.hasData
              ? store.label("watchNoIntentions", "Add the people you pray for in Prayer Life on your iPhone.")
              : store.label("watchStale", "Open Prayer Life on your iPhone to update.")
          )
          .font(.footnote)
        } else {
          ForEach(items) { item in
            VStack(alignment: .leading) {
              Text(item.name)
              if let d = item.date { Text(d).font(.caption2).foregroundStyle(.secondary) }
            }
          }
        }
      }
    }
  }
}
