import SwiftUI
import WidgetKit

/// Prayer Life watch-face complications (WidgetKit, watchOS 10+):
/// circular, corner, rectangular and inline. Content is computed on the
/// watch from the built-in liturgical calendar, so it is right the moment
/// it is added to a face, before the app is ever opened. When the Watch app
/// has shared the phone's prayer of the day (App Group), that title is
/// shown too. Tapping any complication opens the Watch app on Today.

// MARK: Entry

struct PrayerLifeEntry: TimelineEntry {
  let date: Date
  let day: LiturgicalDay
  let lang: String
  let promptKey: String
  let mysteriesKey: String
  let prayerOfDay: String?

  var headline: String { ComplicationTexts.headline(day, lang) }
  var shortHeadline: String { ComplicationTexts.shortHeadline(day, lang) }
  var prompt: String { ComplicationTexts.t(promptKey, lang) }
  var detail: String { prayerOfDay ?? ComplicationTexts.t(mysteriesKey, lang) }

  static func make(for date: Date, shared: ComplicationShared.Snapshot?) -> PrayerLifeEntry {
    let c = Calendar.current.dateComponents([.year, .month, .day, .hour], from: date)
    let y = c.year ?? 2026, m = c.month ?? 1, d = c.day ?? 1
    let day = LiturgicalCalc.day(year: y, month: m, day: d)
    let ymd = String(format: "%04d-%02d-%02d", y, m, d)
    let title = shared?.prayers[ymd]
    return PrayerLifeEntry(
      date: date,
      day: day,
      lang: ComplicationTexts.language(preferred: shared?.lang),
      promptKey: LiturgicalCalc.promptKey(hour: c.hour ?? 9, seasonKey: day.seasonKey),
      mysteriesKey: LiturgicalCalc.mysteriesKey(year: y, month: m, day: d),
      prayerOfDay: (title?.isEmpty ?? true) ? nil : title)
  }
}

// MARK: Timeline

struct PrayerLifeProvider: TimelineProvider {
  func placeholder(in context: Context) -> PrayerLifeEntry {
    PrayerLifeEntry.make(for: Date(), shared: nil)
  }

  func getSnapshot(in context: Context, completion: @escaping (PrayerLifeEntry) -> Void) {
    completion(PrayerLifeEntry.make(for: Date(), shared: ComplicationShared.read()))
  }

  /// One entry now, then one at each prompt change (00:00, 05:00, 12:00,
  /// 15:00, 18:00, 22:00) for the next two days; WidgetKit asks again just
  /// after midnight. The Watch app also reloads timelines when it opens or
  /// receives new data from the iPhone.
  func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerLifeEntry>) -> Void) {
    let now = Date()
    let shared = ComplicationShared.read()
    let cal = Calendar.current
    let today = cal.startOfDay(for: now)
    var dates: [Date] = [now]
    for offset in 0...2 {
      guard let day = cal.date(byAdding: .day, value: offset, to: today) else { continue }
      for hour in LiturgicalCalc.promptHours {
        if let t = cal.date(bySettingHour: hour, minute: 0, second: 0, of: day),
          t > now, t.timeIntervalSince(now) <= 48 * 3600
        {
          dates.append(t)
        }
      }
    }
    let entries = dates.map { PrayerLifeEntry.make(for: $0, shared: shared) }
    let midnight = cal.date(byAdding: .day, value: 1, to: today) ?? now.addingTimeInterval(3600)
    completion(Timeline(entries: entries, policy: .after(midnight.addingTimeInterval(60))))
  }
}

// MARK: Views

private let gold = Color(red: 0.86, green: 0.69, blue: 0.32)

extension LiturgicalColour {
  var color: Color {
    switch self {
    case .violet: return Color(red: 0.58, green: 0.40, blue: 0.86)
    case .rose: return Color(red: 0.93, green: 0.55, blue: 0.70)
    case .white: return Color(red: 0.96, green: 0.92, blue: 0.80)
    case .red: return Color(red: 0.88, green: 0.24, blue: 0.24)
    case .green: return Color(red: 0.30, green: 0.72, blue: 0.42)
    }
  }
}

struct CircularComplication: View {
  let entry: PrayerLifeEntry
  var body: some View {
    ZStack {
      AccessoryWidgetBackground()
      Circle()
        .strokeBorder(entry.day.colour.color, lineWidth: 3)
        .padding(1.5)
        .widgetAccentable()
      Image(systemName: "cross.fill")
        .font(.system(size: 20, weight: .semibold))
        .foregroundStyle(gold)
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(entry.headline))
  }
}

struct CornerComplication: View {
  let entry: PrayerLifeEntry
  var body: some View {
    Image(systemName: "cross.fill")
      .font(.system(size: 22, weight: .semibold))
      .foregroundStyle(gold)
      .widgetAccentable()
      .widgetLabel {
        Text(entry.shortHeadline)
      }
      .accessibilityLabel(Text(entry.headline))
  }
}

struct InlineComplication: View {
  let entry: PrayerLifeEntry
  var body: some View {
    Text("✝ " + entry.shortHeadline)
  }
}

struct RectangularComplication: View {
  let entry: PrayerLifeEntry
  var body: some View {
    VStack(alignment: .leading, spacing: 1) {
      HStack(spacing: 4) {
        Image(systemName: "cross.fill")
          .font(.system(size: 11, weight: .bold))
          .foregroundStyle(gold)
        Text(entry.headline)
          .font(.headline)
          .lineLimit(1)
          .minimumScaleFactor(0.7)
          .widgetAccentable()
      }
      Text(entry.prompt)
        .font(.body)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
      HStack(spacing: 4) {
        Circle()
          .fill(entry.day.colour.color)
          .frame(width: 6, height: 6)
        Text(entry.detail)
          .font(.caption2)
          .foregroundStyle(.secondary)
          .lineLimit(1)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

struct PrayerLifeComplicationView: View {
  @Environment(\.widgetFamily) private var family
  let entry: PrayerLifeEntry

  var body: some View {
    content
      .containerBackground(Color.clear, for: .widget)
      .widgetURL(URL(string: "prayerlifewatch://today"))
  }

  @ViewBuilder private var content: some View {
    switch family {
    case .accessoryCircular: CircularComplication(entry: entry)
    case .accessoryCorner: CornerComplication(entry: entry)
    case .accessoryInline: InlineComplication(entry: entry)
    default: RectangularComplication(entry: entry)
    }
  }
}

// MARK: Widget

struct PrayerLifeComplication: Widget {
  let kind = "PrayerLifeComplication"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: PrayerLifeProvider()) { entry in
      PrayerLifeComplicationView(entry: entry)
    }
    .configurationDisplayName(ComplicationTexts.t("galleryName", ComplicationTexts.language(preferred: nil)))
    .description(ComplicationTexts.t("galleryDescription", ComplicationTexts.language(preferred: nil)))
    .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular, .accessoryInline])
  }
}

@main
struct PrayerLifeComplicationsBundle: WidgetBundle {
  var body: some Widget {
    PrayerLifeComplication()
  }
}

