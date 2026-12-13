import SwiftUI
import WidgetKit

/// Prayer Life on Apple Watch (1.2.0): the prayer of the day, the user's
/// intentions, a Rosary bead counter, and a lit candle with a short prayer
/// timer and a gentle daily reminder. Everything arrives from the iPhone
/// app over WatchConnectivity and is kept on the watch; nothing goes to a
/// server. UNTESTED on a real watch (written without a Mac or a watch).
@main
struct PrayerLifeWatchApp: App {
  @StateObject private var store = WatchStore()
  @Environment(\.scenePhase) private var scenePhase

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environmentObject(store)
        .onChange(of: scenePhase) { _, phase in
          if phase == .active {
            store.refreshIfNeeded()
            // Keep the watch face complications current (midnight, new day).
            WidgetCenter.shared.reloadAllTimelines()
          }
        }
    }
  }
}
