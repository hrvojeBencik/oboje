import Foundation
import WidgetKit

/// The App Group the app and this extension share (entitlements on both).
let appGroupId = "group.dev.hrvojebencik.oboje"

/// Key the app writes the JSON snapshot under (`WidgetSnapshot.storageKey`
/// in lib/features/widgets/domain/widget_snapshot.dart).
private let snapshotKey = "oboje_widget_snapshot"

/// The privacy-minimal snapshot the app writes: ready-to-show, already
/// localized text. Mirrors `WidgetSnapshot.build` on the Dart side.
struct Snapshot: Codable {
    /// An upcoming occurrence of a calendar event, with ready-to-show text.
    struct Event: Codable, Identifiable {
        struct Day: Codable {
            let day: String  // yyyy-MM-dd, device-local
            let when: String
        }

        enum CodingKeys: String, CodingKey {
            case eventId = "id"
            case title, location, allDay, personal, day, endDay, date, time, when, days
        }

        let eventId: String
        let title: String
        let location: String?
        let allDay: Bool
        /// Whether this is a "Just me" personal event (older snapshots: nil -> false).
        let personal: Bool?
        /// The event's own day, yyyy-MM-dd, device-local.
        let day: String
        /// For multi-day events, the inclusive last covered day (yyyy-MM-dd).
        let endDay: String?
        let date: String
        /// "18:30", or "All day" for an all-day event.
        let time: String
        /// The countdown as written by the app ("Tomorrow").
        let when: String
        /// The countdown as it reads on each coming day, up to the event's
        /// own day, so "Tomorrow" turns into "Today" without the app.
        let days: [Day]

        /// Unique per occurrence so expanded repeating events never collide in ForEach.
        var id: String { "\(eventId)-\(day)" }
        var isPersonal: Bool { personal ?? false }
        var effectiveEndDay: String { endDay ?? day }

        /// The day this event should appear under on [todayKey]: ongoing
        /// multi-day events clamp to today instead of showing a past start day.
        func displayDay(on todayKey: String) -> String {
            day < todayKey && effectiveEndDay >= todayKey ? todayKey : day
        }

        /// The countdown for [date]'s calendar day, computed natively from
        /// calendar days between [date] and [day] so it never jumps back after 7 days.
        func when(on date: Date, strings: Strings? = nil) -> String {
            let key = Snapshot.dayKey(date)
            if let strings, let delta = Snapshot.daysBetween(key, day) {
                if delta <= 0 && effectiveEndDay >= key { return strings.todayText }
                if delta == 1 { return strings.tomorrowText }
                if delta >= 2, let formatted = strings.formatInDays(delta) {
                    return formatted
                }
            }
            if let exact = days.first(where: { $0.day == key })?.when {
                return exact
            }
            if let strings {
                if day <= key && effectiveEndDay >= key { return strings.todayText }
                if day == Snapshot.tomorrowKey(from: date) { return strings.tomorrowText }
            }
            return when
        }

        /// Relative day label on [date]: "Today", "Tomorrow", or formatted date ("Wed, 16 Dec").
        func dayLabel(on date: Date, strings: Strings) -> String {
            let todayKey = Snapshot.dayKey(date)
            let shown = displayDay(on: todayKey)
            if shown == todayKey { return strings.todayText }
            if shown == Snapshot.tomorrowKey(from: date) { return strings.tomorrowText }
            return self.date
        }

        /// Deep link opening this event in the app (`oboje://calendar?event=<id>`).
        var deepLinkURL: URL? {
            var components = URLComponents()
            components.scheme = "oboje"
            components.host = "calendar"
            components.queryItems = [URLQueryItem(name: "event", value: eventId)]
            return components.url
        }
    }

    struct DayGroup: Identifiable {
        let dayKey: String
        let label: String
        let isToday: Bool
        let events: [Event]

        var id: String { dayKey }
    }

    struct ShoppingList: Codable {
        let id: String
        let name: String
        let items: [String]
        /// All open items (older snapshots: unknown, so `items.count`).
        let total: Int?
        let more: String?

        var openCount: Int { max(total ?? items.count, items.count) }
    }

    struct Strings: Codable {
        let notPaired: String
        let noLists: String
        let listDone: String
        let noUpcoming: String
        let noUpcomingHint: String
        let addExpense: String
        let upcomingTitle: String?
        let nothingPlanned: String?
        let addDateHint: String?
        let today: String?
        let tomorrow: String?
        let justMe: String?
        let locale: String?
        let inDaysOne: String?
        let inDaysFew: String?
        let inDaysOther: String?

        var upcomingTitleText: String { upcomingTitle ?? "Upcoming" }
        var nothingPlannedText: String { nothingPlanned ?? "Nothing planned" }
        var addDateHintText: String { addDateHint ?? "Add a date" }
        var todayText: String { today ?? "Today" }
        var tomorrowText: String { tomorrow ?? "Tomorrow" }
        var justMeText: String { justMe ?? "Just me" }

        /// Formats "In N days" using the shipped localized plural templates.
        func formatInDays(_ count: Int) -> String? {
            let lang = (locale ?? "").split(whereSeparator: { $0 == "_" || $0 == "-" }).first?.lowercased() ?? ""
            let template: String?
            if ["hr", "bs", "sr", "ru", "uk", "be"].contains(lang) {
                let mod10 = count % 10
                let mod100 = count % 100
                if mod10 == 1 && mod100 != 11 {
                    template = inDaysOne ?? inDaysOther
                } else if (2...4).contains(mod10) && !(12...14).contains(mod100) {
                    template = inDaysFew ?? inDaysOther
                } else {
                    template = inDaysOther
                }
            } else {
                template = (count == 1 ? inDaysOne : nil) ?? inDaysOther
            }
            return template?.replacingOccurrences(of: "{n}", with: "\(count)")
        }
    }

    let paired: Bool
    /// The next occurrences, soonest first.
    let events: [Event]
    let list: ShoppingList?
    let strings: Strings

    /// The first event whose last day has not passed on [date]'s calendar day,
    /// so the widget moves on to the following one by itself.
    func upcoming(on date: Date) -> Event? {
        let key = Snapshot.dayKey(date)
        return events.first(where: { $0.effectiveEndDay >= key })
    }

    /// Up to [limit] events whose last day has not passed on [date]'s calendar day.
    func upcomingEvents(on date: Date, limit: Int) -> [Event] {
        let key = Snapshot.dayKey(date)
        return Array(events.filter { $0.effectiveEndDay >= key }.prefix(limit))
    }

    /// Up to [limit] upcoming events grouped in order by calendar day.
    func groupedUpcoming(on date: Date, limit: Int) -> [DayGroup] {
        let todayKey = Snapshot.dayKey(date)
        let list = upcomingEvents(on: date, limit: limit)
        var groups: [DayGroup] = []
        for event in list {
            let eventDay = event.displayDay(on: todayKey)
            if let last = groups.last, last.dayKey == eventDay {
                groups[groups.count - 1] = DayGroup(
                    dayKey: last.dayKey,
                    label: last.label,
                    isToday: last.isToday,
                    events: last.events + [event]
                )
            } else {
                groups.append(
                    DayGroup(
                        dayKey: eventDay,
                        label: event.dayLabel(on: date, strings: strings),
                        isToday: eventDay == todayKey,
                        events: [event]
                    )
                )
            }
        }
        return groups
    }

    static func dayKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func tomorrowKey(from date: Date) -> String {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: date) ?? date
        return dayKey(tomorrow)
    }

    /// DST-safe whole calendar days from [fromKey] to [toKey] (`yyyy-MM-dd`).
    static func daysBetween(_ fromKey: String, _ toKey: String) -> Int? {
        guard let from = parseUtcNoon(fromKey), let to = parseUtcNoon(toKey) else { return nil }
        return Int((to.timeIntervalSince(from) / 86_400.0).rounded())
    }

    private static func parseUtcNoon(_ key: String) -> Date? {
        let parts = key.split(separator: "-")
        guard parts.count == 3,
              let year = Int(parts[0]),
              let month = Int(parts[1]),
              let day = Int(parts[2])
        else { return nil }
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal.date(from: DateComponents(year: year, month: month, day: day, hour: 12))
    }

    /// Shown before the app has ever written (or after sign-out).
    static let placeholder = Snapshot(
        paired: false, events: [], list: nil,
        strings: Strings(
            notPaired: "Not paired yet", noLists: "No lists yet",
            listDone: "Nothing left to get", noUpcoming: "No upcoming dates",
            noUpcomingHint: "Add a date to see it here.", addExpense: "Add expense",
            upcomingTitle: "Upcoming", nothingPlanned: "Nothing planned",
            addDateHint: "Add a date", today: "Today", tomorrow: "Tomorrow",
            justMe: "Just me", locale: "en",
            inDaysOne: "In {n} day", inDaysFew: "In {n} days", inDaysOther: "In {n} days"))

    static func load() -> Snapshot {
        guard
            let json = UserDefaults(suiteName: appGroupId)?.string(forKey: snapshotKey),
            let data = json.data(using: .utf8),
            let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data)
        else { return placeholder }
        return snapshot
    }
}

struct SnapshotEntry: TimelineEntry {
    let date: Date
    let snapshot: Snapshot
}

/// One entry now plus one at the start of each coming day the snapshot has
/// a countdown text for, so "tomorrow" turns into "today" on its own. The
/// app also asks WidgetKit to reload whenever it writes a new snapshot.
struct SnapshotProvider: TimelineProvider {
    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        completion(SnapshotEntry(date: Date(), snapshot: Snapshot.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let now = Date()
        let snapshot = Snapshot.load()
        let calendar = Calendar.current
        var entries = [SnapshotEntry(date: now, snapshot: snapshot)]
        let extraDays = snapshot.events.isEmpty
            ? 0
            : max(snapshot.events.map { $0.days.count }.max() ?? 0, 7)
        var day = calendar.startOfDay(for: now)
        for _ in 0..<extraDays {
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
            entries.append(SnapshotEntry(date: day, snapshot: snapshot))
        }
        let refresh = calendar.date(byAdding: .day, value: 1, to: day) ?? now.addingTimeInterval(6 * 3600)
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }
}
