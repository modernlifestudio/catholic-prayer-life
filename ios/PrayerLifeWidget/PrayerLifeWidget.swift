import Security
import SwiftUI
import WidgetKit

// Home-screen and lock-screen widget: the Morning Offering until 15:00, then
// the Evening Offering. Shows the title and opening (a longer passage on medium
// and large); tapping opens that prayer in the app (1.2.4).
// Texts are bundled (WidgetTexts.swift) as the default. 1.2.6: the app may
// write the user's chosen prayer (Settings > Home Screen widget) and the texts
// in the app's language to a shared Keychain item (no App Group needed; the
// team's keychain access group is in every provisioning profile).
// UNTESTED on a device or simulator.

struct OfferingEntry: TimelineEntry {
    let date: Date
    let text: WidgetPrayerText
    /// The large size's text: the whole prayer when it is open to the user.
    let large: String
}

/// What the app last wrote for the widget (lib/data/widget_sync.dart).
struct SharedWidgetPayload {
    let fixed: (WidgetPrayerText, String)?
    let morning: (WidgetPrayerText, String)?
    let evening: (WidgetPrayerText, String)?

    static let accessGroup = "S9T6GF59C6.com.modernlife.catholicPrayer.shared"
    static let service = "com.modernlife.catholicPrayer.widget"
    static let account = "payload.v1"

    static func load() -> SharedWidgetPayload? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecAttrAccessGroup as String: accessGroup,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
            let data = item as? Data,
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        let fixed = (json["mode"] as? String) == "fixed" ? entry(json["fixed"]) : nil
        return SharedWidgetPayload(fixed: fixed, morning: entry(json["morning"]), evening: entry(json["evening"]))
    }

    private static func entry(_ value: Any?) -> (WidgetPrayerText, String)? {
        guard let d = value as? [String: Any], let id = d["id"] as? String,
            let title = d["title"] as? String, let opening = d["opening"] as? String
        else { return nil }
        let passage = d["passage"] as? String ?? opening
        let text = WidgetPrayerText(
            id: id, label: d["label"] as? String ?? "", title: title,
            opening: opening, note: "", passage: passage)
        return (text, d["large"] as? String ?? passage)
    }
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

    /// The entry for a time: the user's chosen prayer, else the app's
    /// Morning/Evening texts, else the bundled ones.
    static func entry(for date: Date, shared: SharedWidgetPayload?) -> OfferingEntry {
        if let f = shared?.fixed { return OfferingEntry(date: date, text: f.0, large: f.1) }
        if let s = isEvening(date) ? shared?.evening : shared?.morning {
            return OfferingEntry(date: date, text: s.0, large: s.1)
        }
        let t = text(for: date)
        return OfferingEntry(date: date, text: t, large: t.passage)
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
        OfferingSchedule.entry(for: Date(), shared: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (OfferingEntry) -> Void) {
        completion(OfferingSchedule.entry(for: Date(), shared: SharedWidgetPayload.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<OfferingEntry>) -> Void) {
        let now = Date()
        let shared = SharedWidgetPayload.load()
        if shared?.fixed != nil {
            // A chosen prayer does not change; the app reloads on any change.
            let entry = OfferingSchedule.entry(for: now, shared: shared)
            completion(Timeline(entries: [entry], policy: .after(now.addingTimeInterval(6 * 3600))))
            return
        }
        var entries = [OfferingSchedule.entry(for: now, shared: shared)]
        var t = now
        for _ in 0..<4 {
            t = OfferingSchedule.nextChange(after: t)
            entries.append(OfferingSchedule.entry(for: t, shared: shared))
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
                Text(entry.large)
                    .font(.system(entry.large.count > 420 ? .callout : .body, design: .serif))
                    .foregroundColor(ink).minimumScaleFactor(0.6)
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
