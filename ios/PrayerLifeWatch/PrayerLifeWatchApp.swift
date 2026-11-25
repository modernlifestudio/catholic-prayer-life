import SwiftUI

/// Prayer Life on Apple Watch (1.2.0): the prayer of the day, the user's
/// intentions and a Rosary bead counter. Everything arrives from the iPhone
/// app over WatchConnectivity and is kept on the watch; nothing goes to a
/// server. UNTESTED on a real watch (written without a Mac or a watch).
@main
struct PrayerLifeWatchApp: App {
  @StateObject private var store = WatchStore()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environmentObject(store)
    }
  }
}
