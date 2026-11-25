import SwiftUI

struct ContentView: View {
  @EnvironmentObject var store: WatchStore

  var body: some View {
    TabView {
      TodayView()
      IntentionsView()
      RosaryCounterView()
      CandleTimerView()
    }
    .tabViewStyle(.verticalPage)
  }
}

struct TodayView: View {
  @EnvironmentObject var store: WatchStore

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 6) {
        Text(store.label("watchToday", "Prayer of the day"))
          .font(.footnote)
          .foregroundStyle(.secondary)
        if let p = store.prayerForToday() {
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
