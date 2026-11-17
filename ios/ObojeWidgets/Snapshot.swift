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
    struct Balance: Codable {
        let state: String  // "owed" | "owe" | "square"
        let text: String
    }

    struct Next: Codable {
        let title: String
        let when: String
        let text: String
    }

    struct ShoppingList: Codable {
        let id: String
        let name: String
        let items: [String]
        let more: String?
    }

    struct Strings: Codable {
        let notPaired: String
        let noLists: String
        let nothingPlanned: String
        let listDone: String
    }

    let paired: Bool
    let balance: Balance?
    let next: Next?
    let list: ShoppingList?
    let strings: Strings

    /// Shown before the app has ever written (or after sign-out).
    static let placeholder = Snapshot(
        paired: false, balance: nil, next: nil, list: nil,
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

/// One entry, re-read at the next midnight at the latest. The app also
/// asks WidgetKit to reload whenever it writes a new snapshot.
struct SnapshotProvider: TimelineProvider {
    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        completion(SnapshotEntry(date: Date(), snapshot: Snapshot.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let now = Date()
        let midnight = Calendar.current.nextDate(
            after: now, matching: DateComponents(hour: 0, minute: 5), matchingPolicy: .nextTime
        ) ?? now.addingTimeInterval(6 * 3600)
        let entry = SnapshotEntry(date: now, snapshot: Snapshot.load())
        completion(Timeline(entries: [entry], policy: .after(midnight)))
    }
}
