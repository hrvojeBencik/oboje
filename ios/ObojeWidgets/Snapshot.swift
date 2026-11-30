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
    /// An upcoming occurrence of a shared event, with ready-to-show text.
    struct Event: Codable {
        struct Day: Codable {
            let day: String  // yyyy-MM-dd, device-local
            let when: String
        }

        let id: String
        let title: String
        let location: String?
        let allDay: Bool
        /// The event's own day, yyyy-MM-dd, device-local.
        let day: String
        let date: String
        /// "18:30", or "All day" for an all-day event.
        let time: String
        /// The countdown as written by the app ("Tomorrow").
        let when: String
        /// The countdown as it reads on each coming day, up to the event's
        /// own day, so "Tomorrow" turns into "Today" without the app.
        let days: [Day]

        /// The countdown for [date]'s calendar day.
        func when(on date: Date) -> String {
            let key = Snapshot.dayKey(date)
            return days.first(where: { $0.day == key })?.when ?? when
        }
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
    }

    let paired: Bool
    /// The next occurrences, soonest first.
    let events: [Event]
    let list: ShoppingList?
    let strings: Strings

    /// The first event whose day has not passed on [date]'s calendar day,
    /// so the widget moves on to the following one by itself.
    func upcoming(on date: Date) -> Event? {
        let key = Snapshot.dayKey(date)
        return events.first(where: { $0.day >= key })
    }

    static func dayKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// Shown before the app has ever written (or after sign-out).
    static let placeholder = Snapshot(
        paired: false, events: [], list: nil,
        strings: Strings(
            notPaired: "Not paired yet", noLists: "No lists yet",
            listDone: "Nothing left to get", noUpcoming: "No upcoming dates",
            noUpcomingHint: "Add a date to see it here.", addExpense: "Add expense"))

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
        let extraDays = snapshot.events.map { $0.days.count }.max() ?? 0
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
