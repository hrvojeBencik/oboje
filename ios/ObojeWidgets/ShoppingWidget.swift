import SwiftUI
import WidgetKit

/// The most recently used list with its first open items.
///
/// Rows are plain on purpose: ticking an item must write to the app's
/// Drift database and its sync outbox, and the extension cannot do that
/// without the Flutter engine, so an interactive button would diverge
/// from the app and never sync. Tapping anywhere opens the list in the
/// app through `oboje://shopping?list=<id>`.
struct ShoppingWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme

    private var small: Bool { family == .systemSmall }
    private var text: Color { scheme == .dark ? Brand.textDark : Brand.textLight }
    private var muted: Color { scheme == .dark ? Brand.mutedDark : Brand.mutedLight }
    private var accent: Color { scheme == .dark ? Brand.accentTextDark : Brand.cobalt }

    var body: some View {
        let s = entry.snapshot
        ZStack(alignment: .topTrailing) {
            content(s)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            OboejeMark(color: accent).frame(width: 20)
        }
        .widgetURL(url(for: s))
        .containerBackground(for: .widget) {
            scheme == .dark ? Brand.bgDark : Brand.bgLight
        }
    }

    @ViewBuilder
    private func content(_ s: Snapshot) -> some View {
        if !s.paired {
            empty(s.strings.notPaired)
        } else if let list = s.list {
            let rows = small ? Array(list.items.prefix(4)) : list.items
            VStack(alignment: .leading, spacing: small ? 4 : 5) {
                Text(list.name)
                    .font(Brand.font(small ? 14 : 16, .bold))
                    .foregroundStyle(accent)
                    .lineLimit(1)
                    .padding(.trailing, 26)
                if list.items.isEmpty {
                    Text(s.strings.listDone)
                        .font(Brand.font(13, .medium)).foregroundStyle(muted)
                }
                ForEach(rows, id: \.self) { item in
                    HStack(spacing: 6) {
                        Circle().strokeBorder(muted, lineWidth: 1.5).frame(width: 10, height: 10)
                        Text(item).font(Brand.font(small ? 12 : 13, .medium))
                            .foregroundStyle(text).lineLimit(1)
                    }
                }
                if !small, let more = list.more {
                    Text(more).font(Brand.font(12, .medium)).foregroundStyle(muted)
                } else if list.openCount > rows.count {
                    // The small size shows fewer rows than the snapshot
                    // carries, so it counts the rest itself.
                    Text("+\(list.openCount - rows.count)").font(Brand.font(12, .medium)).foregroundStyle(muted)
                }
                Spacer(minLength: 0)
            }
        } else {
            empty(s.strings.noLists)
        }
    }

    private func empty(_ message: String) -> some View {
        VStack {
            Spacer()
            Text(message).font(Brand.font(small ? 14 : 16, .semibold)).foregroundStyle(text)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func url(for s: Snapshot) -> URL? {
        guard s.paired, let id = s.list?.id,
            let encoded = id.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        else { return nil }
        return URL(string: "oboje://shopping?list=\(encoded)")
    }
}

struct ObojeShoppingWidget: Widget {
    let kind = "ObojeShoppingWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            ShoppingWidgetView(entry: entry)
        }
        .configurationDisplayName("Shopping list")
        .description("Your most recent list, open items first.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
