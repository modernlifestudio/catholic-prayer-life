import SwiftUI
import WidgetKit

// Home-screen and lock-screen widget: the Morning Offering until 15:00, then
// the Evening Offering. Shows the title and opening (a longer passage on medium
// and large); tapping opens that prayer in the app (1.2.4).
// Texts are bundled (WidgetTexts.swift), so no App Group or network is needed.
// UNTESTED on a device or simulator.

struct OfferingEntry: TimelineEntry {
    let date: Date
    let text: WidgetPrayerText
}

enum OfferingSchedule {
    static let eveningStartsAt = 15
    static let morningStartsAt = 4

    static func isEvening(_ date: Date, calendar: Calendar = .current) -> Bool {
        let h = calendar.component(.hour, from: date)
        return h >= eveningStartsAt || h < morningStartsAt
    }

    static func language() -> String {
        for id in Locale.preferredLanguages {
            let code = String(id.prefix(2))
            if WidgetTexts.table[code] != nil { return code }
        }
        return "en"
    }

    static func text(for date: Date) -> WidgetPrayerText {
        let table = WidgetTexts.table[language()] ?? WidgetTexts.table["en"]!
        return table[isEvening(date) ? "evening" : "morning"]!
    }

    /// The next time the text changes (04:00 or 15:00).
    static func nextChange(after date: Date, calendar: Calendar = .current) -> Date {
        let hours = [morningStartsAt, eveningStartsAt]
        for dayOffset in 0...1 {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: date) else { continue }
            for h in hours {
                if let t = calendar.date(bySettingHour: h, minute: 0, second: 0, of: day), t > date {
                    return t
                }
            }
        }
        return date.addingTimeInterval(6 * 3600)
    }
}

struct OfferingProvider: TimelineProvider {
    func placeholder(in context: Context) -> OfferingEntry {
        OfferingEntry(date: Date(), text: OfferingSchedule.text(for: Date()))
    }

    func getSnapshot(in context: Context, completion: @escaping (OfferingEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<OfferingEntry>) -> Void) {
        let now = Date()
        var entries = [OfferingEntry(date: now, text: OfferingSchedule.text(for: now))]
        var t = now
        for _ in 0..<4 {
            t = OfferingSchedule.nextChange(after: t)
            entries.append(OfferingEntry(date: t, text: OfferingSchedule.text(for: t)))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

private let gilt = Color(red: 0xB8 / 255, green: 0x95 / 255, blue: 0x2F / 255)
private let paper = Color(red: 0xFD / 255, green: 0xFC / 255, blue: 0xF9 / 255)
private let ink = Color(red: 0x2B / 255, green: 0x2A / 255, blue: 0x28 / 255)

struct OfferingWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: OfferingEntry

    var body: some View {
        content
            .widgetURL(OfferingWidgetView.link(for: entry.text))
            .modifier(WidgetBackground())
    }

    /// catholicprayerlife://prayer/<id>: the app opens this exact prayer
    /// (DeepLinks in lib/data/deep_links.dart); Today if the id is unknown.
    static func link(for text: WidgetPrayerText) -> URL? {
        URL(string: "catholicprayerlife://prayer/\(text.id)") ?? URL(string: "catholicprayerlife://today")
    }

    @ViewBuilder private var content: some View {
        switch family {
        case .accessoryInline:
            Text(entry.text.title)
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.text.title).font(.headline).lineLimit(1).minimumScaleFactor(0.8)
                Text(entry.text.opening).font(.caption).lineLimit(3).minimumScaleFactor(0.85)
            }
        case .systemSmall:
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.text.label.uppercased()).font(.caption2).foregroundColor(gilt)
                Text(entry.text.title).font(.system(.subheadline, design: .serif)).bold()
                    .foregroundColor(ink).lineLimit(2).minimumScaleFactor(0.8)
                Text(entry.text.opening).font(.system(.caption, design: .serif))
                    .foregroundColor(ink).lineLimit(5).minimumScaleFactor(0.85)
                Spacer(minLength: 0)
            }
        case .systemLarge:
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.text.label.uppercased()).font(.caption2).foregroundColor(gilt)
                Text(entry.text.title).font(.system(.title3, design: .serif)).bold()
                    .foregroundColor(ink).lineLimit(2).minimumScaleFactor(0.8)
                Text(entry.text.passage).font(.system(.body, design: .serif))
                    .foregroundColor(ink).minimumScaleFactor(0.75)
                Spacer(minLength: 0)
            }
        default:
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.text.label.uppercased()).font(.caption2).foregroundColor(gilt)
                Text(entry.text.title).font(.system(.headline, design: .serif))
                    .foregroundColor(ink).lineLimit(1).minimumScaleFactor(0.75)
                Text(entry.text.passage).font(.system(.footnote, design: .serif))
                    .foregroundColor(ink).lineLimit(5).minimumScaleFactor(0.8)
                Spacer(minLength: 0)
                if !entry.text.note.isEmpty {
                    Text(entry.text.note).font(.caption2).foregroundColor(.secondary)
                }
            }
        }
    }
}

struct WidgetBackground: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            content.containerBackground(for: .widget) { paper }
        } else {
            content.padding().background(paper)
        }
    }
}

struct OfferingWidget: Widget {
    /// The widget gallery's name and description in the device language.
    static var gallery: (name: String, description: String) {
        WidgetTexts.gallery[OfferingSchedule.language()] ?? WidgetTexts.gallery["en"]!
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PrayerLifeOffering", provider: OfferingProvider()) { entry in
            OfferingWidgetView(entry: entry)
        }
        .configurationDisplayName(OfferingWidget.gallery.name)
        .description(OfferingWidget.gallery.description)
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular, .accessoryInline])
    }
}

@main
struct PrayerLifeWidgetBundle: WidgetBundle {
    var body: some Widget {
        OfferingWidget()
    }
}
