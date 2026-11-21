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
    /// This month's "€… spent together in …" line.
    struct Spend: Codable {
        let text: String
    }

    struct Next: Codable {
        struct Day: Codable {
            let day: String  // yyyy-MM-dd, device-local
            let text: String
        }

        let title: String
        let when: String
        let text: String
        /// The sentence as it reads on each coming day, up to the event's
        /// own day (older snapshots have none).
        let days: [Day]?

        /// The text for [date]'s calendar day; `nil` once the event's day
        /// has passed.
        func text(on date: Date) -> String? {
            guard let days, !days.isEmpty else { return text }
            let key = Next.dayKey(date)
            if let match = days.first(where: { $0.day == key }) { return match.text }
            if let last = days.last?.day, key > last { return nil }
            return text
        }

        static func dayKey(_ date: Date) -> String {
            let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
            return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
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
        let nothingPlanned: String
        let listDone: String
    }

    let paired: Bool
    /// `nil` in a 1.0 snapshot (it wrote `balance`, now ignored) until the
    /// app rewrites it.
    let spend: Spend?
    let next: Next?
    let list: ShoppingList?
    let strings: Strings

    /// Shown before the app has ever written (or after sign-out).
    static let placeholder = Snapshot(
        paired: false, spend: nil, next: nil, list: nil,
        strings: Strings(
            notPaired: "Not paired yet", noLists: "No lists yet",
            nothingPlanned: "Nothing planned yet", listDone: "Nothing left to get"))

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
        let extraDays = max(0, (snapshot.next?.days?.count ?? 0))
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
