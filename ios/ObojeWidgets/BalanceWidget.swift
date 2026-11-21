import SwiftUI
import WidgetKit

/// Balance sentence and the next shared date. Tap opens the app.
struct BalanceWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family

    private var small: Bool { family == .systemSmall }

    var body: some View {
        let s = entry.snapshot
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .leading, spacing: 6) {
                if !s.paired {
                    Spacer(minLength: 0)
                    Text(s.strings.notPaired)
                        .font(Brand.font(small ? 15 : 17, .semibold))
                } else {
                    Spacer(minLength: 0)
                    Text(s.balance?.text ?? "")
                        .font(Brand.font(small ? 17 : 22, .bold))
                        .minimumScaleFactor(0.7)
                        .lineLimit(small ? 3 : 2)
                    Rectangle().fill(.white.opacity(0.25)).frame(height: 1)
                    Text(s.next?.text(on: entry.date) ?? s.strings.nothingPlanned)
                        .font(Brand.font(small ? 12 : 14, .medium))
                        .foregroundStyle(.white.opacity(0.85))
                        .lineLimit(2)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)

            OboejeMark(color: .white.opacity(0.9)).frame(width: 22)
        }
        .containerBackground(for: .widget) { Brand.cobalt }
    }
}

struct ObojeBalanceWidget: Widget {
    let kind = "ObojeBalanceWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            BalanceWidgetView(entry: entry)
        }
        .configurationDisplayName("Balance and next date")
        .description("Who owes whom, and your next shared date.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
