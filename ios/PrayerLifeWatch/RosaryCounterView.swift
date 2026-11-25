import SwiftUI
import WatchKit

/// A bead counter that walks the same steps as the iPhone Rosary screen
/// (texts and labels come from the phone, in the phone's language). The
/// position is kept for the day, so the Rosary can be prayed in parts.
struct RosaryCounterView: View {
  @EnvironmentObject var store: WatchStore
  @AppStorage("rosary.index") private var index: Int = 0
  @AppStorage("rosary.day") private var day: String = ""
  @State private var crown: Double = 0
  @State private var showText = false

  var body: some View {
    if let set = store.rosaryForToday(), !set.steps.isEmpty {
      counter(set)
        .onAppear { resetIfNewDay() }
    } else {
      VStack {
        Text(store.label("watchRosary", "Rosary")).font(.headline)
        Text(store.label("watchStale", "Open Prayer Life on your iPhone to update.")).font(.footnote)
      }
    }
  }

  private func resetIfNewDay() {
    let today = WatchStore.ymd(Date())
    if day != today {
      day = today
      index = 0
    }
  }

  @ViewBuilder
  private func counter(_ set: RosarySet) -> some View {
    let total = set.steps.count
    let done = index >= total
    let step = set.steps[min(index, total - 1)]
    ScrollView {
      VStack(spacing: 6) {
        Text(set.name).font(.caption2).foregroundStyle(.secondary)
        if done {
          Text(store.label("watchDone", "Amen. Rosary complete.")).font(.headline)
        } else {
          if let m = step.mystery { Text(m).font(.footnote).multilineTextAlignment(.center) }
          Text(step.label).font(.headline).multilineTextAlignment(.center)
          beads(step)
          Button(store.label("watchNext", "Next bead")) { advance(total: total) }
            .buttonStyle(.borderedProminent)
          Button(showText ? "–" : "…") { showText.toggle() }
            .buttonStyle(.plain)
          if showText { Text(step.text).font(.footnote) }
        }
        Button(store.label("watchRestart", "Start again")) { index = 0 }
          .font(.footnote)
      }
    }
    .focusable(true)
    .digitalCrownRotation($crown, from: 0, through: Double(total), by: 1, sensitivity: .low)
    .onChange(of: crown) { _, value in
      let target = Int(value.rounded())
      if target != index { index = max(0, min(total, target)); WKInterfaceDevice.current().play(.click) }
    }
    .onAppear { crown = Double(index) }
  }

  private func beads(_ step: RosaryStepItem) -> some View {
    HStack(spacing: 3) {
      ForEach(1...10, id: \.self) { b in
        Circle()
          .fill(step.bead != nil && b <= (step.bead ?? 0) ? Color.accentColor : Color.gray.opacity(0.35))
          .frame(width: 8, height: 8)
      }
    }
    .opacity(step.decade == nil ? 0.3 : 1)
  }

  private func advance(total: Int) {
    index = min(total, index + 1)
    crown = Double(index)
    WKInterfaceDevice.current().play(index >= total ? .success : .click)
  }
}
