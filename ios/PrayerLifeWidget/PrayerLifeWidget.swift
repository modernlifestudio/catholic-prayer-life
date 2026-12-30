import Security
import AppIntents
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
    /// 1.7.1: the text to fit on the widget, and the exact destination.
    var bodyText: String? = nil
    var link: String? = nil
    var incomplete: Bool = false
}

/// Extra 1.7.1 fields keyed by prayer id and title while a payload is read.
var widgetBodies: [String: (String, String, Bool)] = [:]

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
        let large = d["large"] as? String ?? passage
        widgetBodies[id + "|" + title] = (
            d["body"] as? String ?? large,
            d["link"] as? String ?? "catholicprayerlife://prayer/" + id,
            !((d["full"] as? Bool) ?? true)
        )
        return (text, large)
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
        let base: OfferingEntry
        if let f = shared?.fixed {
            base = OfferingEntry(date: date, text: f.0, large: f.1)
        } else if let s = isEvening(date) ? shared?.evening : shared?.morning {
            base = OfferingEntry(date: date, text: s.0, large: s.1)
        } else {
            let t = text(for: date)
            return OfferingEntry(date: date, text: t, large: t.passage, incomplete: t.passage.hasSuffix("…"))
        }
        let extra = widgetBodies[base.text.id + "|" + base.text.title]
        return OfferingEntry(
            date: date,
            text: base.text,
            large: extra?.0 ?? base.large,
            bodyText: extra?.0,
            link: extra?.1,
            incomplete: extra?.2 ?? base.large.hasSuffix("…")
        )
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
    @Environment(\.colorScheme) private var scheme
    let entry: OfferingEntry

    var body: some View {
        content
            .widgetURL(OfferingWidgetView.link(for: entry))
            .modifier(SeasonalWidgetBackground(date: entry.date))
    }

    /// Opens the exact prayer shown. catholicprayerlife://prayer/<id>.
    static func link(for entry: OfferingEntry) -> URL? {
        let raw = entry.link ?? ("catholicprayerlife://prayer/" + entry.text.id)
        return URL(string: raw) ?? URL(string: "catholicprayerlife://today")
    }

    private var shownText: String {
        entry.bodyText ?? entry.large
    }

    @ViewBuilder private var content: some View {
        let palette = WidgetSeasonPalette.palette(for: entry.date, dark: scheme == .dark)
        switch family {
        case .accessoryInline:
            Text(entry.text.title)
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.text.title).font(.headline).lineLimit(1).minimumScaleFactor(0.7)
                Text(shownText).font(.caption).lineLimit(3).minimumScaleFactor(0.55)
            }
        case .systemSmall:
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.text.label.uppercased()).font(.caption2).foregroundColor(palette.accent)
                Text(entry.text.title).font(.system(.subheadline, design: .serif)).bold()
                    .foregroundColor(palette.ink).lineLimit(2).minimumScaleFactor(0.7)
                FittedWidgetText(
                    text: shownText,
                    font: .system(.caption, design: .serif),
                    color: palette.ink,
                    accent: palette.accent,
                    continueLabel: WidgetContinueLabel.text(),
                    incomplete: entry.incomplete
                )
                Spacer(minLength: 0)
            }
        case .systemLarge:
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.text.label.uppercased()).font(.caption2).foregroundColor(palette.accent)
                Text(entry.text.title).font(.system(.title3, design: .serif)).bold()
                    .foregroundColor(palette.ink).lineLimit(2).minimumScaleFactor(0.7)
                FittedWidgetText(
                    text: shownText,
                    font: .system(.body, design: .serif),
                    color: palette.ink,
                    accent: palette.accent,
                    continueLabel: WidgetContinueLabel.text(),
                    incomplete: entry.incomplete
                )
                Spacer(minLength: 0)
            }
        default:
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.text.label.uppercased()).font(.caption2).foregroundColor(palette.accent)
                Text(entry.text.title).font(.system(.headline, design: .serif))
                    .foregroundColor(palette.ink).lineLimit(2).minimumScaleFactor(0.7)
                FittedWidgetText(
                    text: shownText,
                    font: .system(.footnote, design: .serif),
                    color: palette.ink,
                    accent: palette.accent,
                    continueLabel: WidgetContinueLabel.text(),
                    incomplete: entry.incomplete
                )
                Spacer(minLength: 0)
            }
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
        if #available(iOSApplicationExtension 17.0, *) {
            ConfigurablePrayerWidget()
        }
    }
}


// 1.7.1: seasonal colours, full prayer text, and configurable widgets.

struct WidgetDisplayText {
    let id: String
    let label: String
    let title: String
    let body: String
    let link: String
    let incomplete: Bool
}

extension OfferingEntry {
    var display: WidgetDisplayText {
        WidgetDisplayText(
            id: text.id,
            label: text.label,
            title: text.title,
            body: bodyText ?? large,
            link: link ?? ("catholicprayerlife://prayer/" + text.id),
            incomplete: incomplete || (bodyText ?? large).hasSuffix("…")
        )
    }
}

struct WidgetSeasonPalette {
    let background: Color
    let ink: Color
    let accent: Color
    let line: Color

    static func rgb(_ hex: UInt32) -> Color {
        Color(
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }

    static func easter(year: Int, calendar: Calendar) -> Date {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let month = (h + l - 7 * m + 114) / 31
        let day = ((h + l - 7 * m + 114) % 31) + 1
        return calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    /// Matches LiturgicalTheme.lookFor in the app.
    static func look(for date: Date, calendar: Calendar = .current) -> String {
        let day = calendar.startOfDay(for: date)
        let year = calendar.component(.year, from: day)
        let month = calendar.component(.month, from: day)
        let dom = calendar.component(.day, from: day)
        if month == 12 && dom >= 25 { return "gold" }
        if month == 1 && dom <= 6 { return "gold" }

        let christmas = calendar.date(from: DateComponents(year: year, month: 12, day: 25))!
        let weekday = calendar.component(.weekday, from: christmas) // Sunday = 1
        let back = weekday == 1 ? 7 : weekday - 1
        let advent = calendar.date(byAdding: .day, value: -(back + 21), to: christmas)!
        if day >= advent {
            let gaudete = calendar.date(byAdding: .day, value: 14, to: advent)!
            return calendar.isDate(day, inSameDayAs: gaudete) ? "rose" : "violet"
        }

        let easterDay = easter(year: year, calendar: calendar)
        let ash = calendar.date(byAdding: .day, value: -46, to: easterDay)!
        let pentecost = calendar.date(byAdding: .day, value: 49, to: easterDay)!
        if day >= ash && day < easterDay {
            let laetare = calendar.date(byAdding: .day, value: -21, to: easterDay)!
            return calendar.isDate(day, inSameDayAs: laetare) ? "rose" : "violet"
        }
        if calendar.isDate(day, inSameDayAs: pentecost) { return "red" }
        if day >= easterDay && day < pentecost { return "gold" }
        return "green"
    }

    static func palette(for date: Date, dark: Bool) -> WidgetSeasonPalette {
        let look = look(for: date)
        if dark {
            let accent: UInt32
            let line: UInt32
            switch look {
            case "gold": accent = 0xE0C36A; line = 0x4A4030
            case "violet": accent = 0xB9A9DC; line = 0x443D52
            case "red": accent = 0xE39A92; line = 0x523734
            case "rose": accent = 0xE3A6B4; line = 0x523A41
            default: accent = 0x9DBF9F; line = 0x3A4A3C
            }
            return WidgetSeasonPalette(
                background: rgb(0x1C1A17),
                ink: rgb(0xF4F0E6),
                accent: rgb(accent),
                line: rgb(line)
            )
        }
        let accent: UInt32
        let line: UInt32
        switch look {
        case "gold": accent = 0x7A5A12; line = 0xEADDB9
        case "violet": accent = 0x6B5E85; line = 0xDDD6E8
        case "red": accent = 0x9A4E47; line = 0xECD8D4
        case "rose": accent = 0x8E5262; line = 0xEEDCDF
        default: accent = 0x4F6B52; line = 0xD6E2D4
        }
        return WidgetSeasonPalette(
            background: rgb(0xFFFDF7),
            ink: rgb(0x302A1C),
            accent: rgb(accent),
            line: rgb(line)
        )
    }
}

enum WidgetContinueLabel {
    static func text(_ language: String = OfferingSchedule.language()) -> String {
        switch language {
        case "es": return "Continuar en la app"
        case "fr": return "Continuer dans l’app"
        case "pt": return "Continuar na app"
        case "it": return "Continua nell’app"
        default: return "Continue in app"
        }
    }
}

/// Shows the whole text when it fits, otherwise scales it down and adds
/// "Continue in app". Widgets cannot scroll, so very long prayers still
/// need the app.
struct FittedWidgetText: View {
    let text: String
    let font: Font
    let color: Color
    let accent: Color
    let continueLabel: String
    let incomplete: Bool
    var minimumScale: CGFloat = 0.62

    var body: some View {
        if incomplete {
            scaled
        } else {
            ViewThatFits(in: .vertical) {
                Text(text)
                    .font(font)
                    .foregroundColor(color)
                    .fixedSize(horizontal: false, vertical: true)
                scaled
            }
        }
    }

    private var scaled: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(text)
                .font(font)
                .foregroundColor(color)
                .lineLimit(18)
                .minimumScaleFactor(minimumScale)
                .allowsTightening(true)
            Text(continueLabel)
                .font(.caption2.weight(.semibold))
                .foregroundColor(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

struct SeasonalWidgetBackground: ViewModifier {
    let date: Date
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let palette = WidgetSeasonPalette.palette(for: date, dark: scheme == .dark)
        if #available(iOSApplicationExtension 17.0, *) {
            content.containerBackground(for: .widget) { palette.background }
        } else {
            content.padding().background(palette.background)
        }
    }
}

struct ConfigurableWidgetEntry: TimelineEntry {
    let date: Date
    let content: WidgetDisplayText
    let continueLabel: String
}

enum ConfigurableWidgetContent {
    static func dayKey(_ date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func item(_ value: Any?) -> WidgetDisplayText? {
        guard let d = value as? [String: Any],
              let id = d["id"] as? String,
              let title = d["title"] as? String
        else { return nil }
        let body = (d["body"] as? String) ?? (d["large"] as? String) ?? (d["passage"] as? String) ?? ""
        let link = (d["link"] as? String) ?? "catholicprayerlife://prayer/" + id
        let full = (d["full"] as? Bool) ?? true
        return WidgetDisplayText(
            id: id,
            label: d["label"] as? String ?? "",
            title: title,
            body: body,
            link: link,
            incomplete: !full || body.hasSuffix("…")
        )
    }

    static func dated(_ list: Any?, on date: Date) -> WidgetDisplayText? {
        guard let rows = list as? [Any] else { return nil }
        let key = dayKey(date)
        for row in rows {
            guard let d = row as? [String: Any], (d["day"] as? String) == key else { continue }
            return item(d)
        }
        return nil
    }

    static func label(_ labels: Any?, _ key: String, language: String) -> String? {
        guard let all = labels as? [String: Any], let map = all[key] as? [String: String] else { return nil }
        return map[language] ?? map["en"]
    }

    static func loadJSON() -> [String: Any]? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: SharedWidgetPayload.service,
            kSecAttrAccount as String: SharedWidgetPayload.account,
            kSecAttrAccessGroup as String: SharedWidgetPayload.accessGroup,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var found: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &found) == errSecSuccess,
              let data = found as? Data,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        return json
    }

    static func entry(for date: Date, choice: String) -> ConfigurableWidgetEntry {
        let json = loadJSON()
        let language = (json?["lang"] as? String) ?? OfferingSchedule.language()
        let continueLabel = label(json?["labels"], "continue", language: language) ?? WidgetContinueLabel.text(language)
        let fallback = OfferingSchedule.entry(for: date, shared: SharedWidgetPayload.load()).display

        let content: WidgetDisplayText
        switch choice {
        case "daily":
            if var daily = dated(json?["daily"], on: date) {
                let titleLabel = label(json?["labels"], "daily", language: language) ?? daily.label
                daily = WidgetDisplayText(id: daily.id, label: titleLabel, title: daily.title, body: daily.body, link: daily.link, incomplete: daily.incomplete)
                content = daily
            } else {
                content = fallback
            }
        case "saint":
            if var saint = dated(json?["saints"], on: date) {
                let titleLabel = label(json?["labels"], "saint", language: language) ?? saint.label
                saint = WidgetDisplayText(id: saint.id, label: titleLabel, title: saint.title, body: saint.body, link: saint.link, incomplete: false)
                content = saint
            } else {
                content = WidgetDisplayText(
                    id: "saint",
                    label: label(json?["labels"], "saint", language: language) ?? "Saint of the day",
                    title: label(json?["labels"], "saint", language: language) ?? "Saint of the day",
                    body: "",
                    link: "catholicprayerlife://saint",
                    incomplete: true
                )
            }
        case "app":
            content = fallback
        default:
            var picked: WidgetDisplayText?
            if let prayers = json?["prayers"] as? [Any] {
                for row in prayers {
                    guard let d = row as? [String: Any], (d["key"] as? String) == choice else { continue }
                    picked = item(d)
                    break
                }
            }
            content = picked ?? fallback
        }
        return ConfigurableWidgetEntry(date: date, content: content, continueLabel: continueLabel)
    }
}

@available(iOSApplicationExtension 17.0, *)
enum PrayerWidgetChoice: String, AppEnum {
    case app
    case daily
    case saint
    case ourFather = "our-father"
    case hailMary = "hail-mary"
    case gloryBe = "glory-be"
    case morning
    case evening
    case stMichael = "st-michael"
    case memorare
    case guardianAngel = "guardian-angel"
    case hailHolyQueen = "hail-holy-queen"

    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "Content")

    static var caseDisplayRepresentations: [PrayerWidgetChoice: DisplayRepresentation] = [
        .app: "App setting",
        .daily: "Prayer of the day",
        .saint: "Saint of the day",
        .ourFather: "Our Father",
        .hailMary: "Hail Mary",
        .gloryBe: "Glory Be",
        .morning: "Morning Offering",
        .evening: "Evening Offering",
        .stMichael: "St Michael",
        .memorare: "Memorare",
        .guardianAngel: "Guardian Angel",
        .hailHolyQueen: "Hail Holy Queen",
    ]
}

@available(iOSApplicationExtension 17.0, *)
struct PrayerWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Prayer Life widget"
    static var description = IntentDescription("Choose the prayer, the prayer of the day, or the saint of the day.")

    @Parameter(title: "Show", default: .app)
    var choice: PrayerWidgetChoice
}

@available(iOSApplicationExtension 17.0, *)
struct ConfigurablePrayerProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ConfigurableWidgetEntry {
        ConfigurableWidgetContent.entry(for: Date(), choice: "daily")
    }

    func snapshot(for configuration: PrayerWidgetIntent, in context: Context) async -> ConfigurableWidgetEntry {
        ConfigurableWidgetContent.entry(for: Date(), choice: configuration.choice.rawValue)
    }

    func timeline(for configuration: PrayerWidgetIntent, in context: Context) async -> Timeline<ConfigurableWidgetEntry> {
        let now = Date()
        let choice = configuration.choice.rawValue
        var dates = [now]
        let calendar = Calendar.current
        var day = calendar.startOfDay(for: now)
        for _ in 0..<14 {
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
            dates.append(day)
            if choice == "app" {
                for hour in [OfferingSchedule.morningStartsAt, OfferingSchedule.eveningStartsAt] {
                    if let t = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day), t > now {
                        dates.append(t)
                    }
                }
            }
        }
        dates.sort()
        let entries = dates.map { ConfigurableWidgetContent.entry(for: $0, choice: choice) }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct ConfigurablePrayerView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    let entry: ConfigurableWidgetEntry

    var body: some View {
        let palette = WidgetSeasonPalette.palette(for: entry.date, dark: scheme == .dark)
        let large = family == .systemLarge
        VStack(alignment: .leading, spacing: large ? 7 : 4) {
            Text(entry.content.label.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundColor(palette.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(entry.content.title)
                .font(.system(large ? .title2 : .headline, design: .serif).weight(.semibold))
                .foregroundColor(palette.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            FittedWidgetText(
                text: entry.content.body,
                font: .system(large ? .body : .footnote, design: .serif),
                color: palette.ink,
                accent: palette.accent,
                continueLabel: entry.continueLabel,
                incomplete: entry.content.incomplete
            )
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(URL(string: entry.content.link) ?? URL(string: "catholicprayerlife://today"))
        .modifier(SeasonalWidgetBackground(date: entry.date))
    }
}

@available(iOSApplicationExtension 17.0, *)
struct ConfigurablePrayerWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: "PrayerLifeConfigurable",
            intent: PrayerWidgetIntent.self,
            provider: ConfigurablePrayerProvider()
        ) { entry in
            ConfigurablePrayerView(entry: entry)
        }
        .configurationDisplayName("Prayer Life")
        .description("Choose a prayer, the prayer of the day, or the saint of the day.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
