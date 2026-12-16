import SwiftUI
import WidgetKit

/// One tap target: opens the add-expense sheet in the app through
/// `oboje://expense`. Not paired (or locked): the calm line instead, and no
/// link.
///
/// Besides the small Home Screen tile it comes as the smallest sizes iOS has:
/// a round Lock Screen button (just the plus) and a one-line Lock Screen
/// pill (plus and "Add expense").
struct QuickExpenseWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let s = entry.snapshot
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "plus")
                    .font(.system(size: 22, weight: .bold))
            }
            .accessibilityLabel(s.strings.addExpense)
            .widgetURL(s.paired ? URL(string: "oboje://expense") : nil)
            .containerBackground(for: .widget) { Color.clear }
        case .accessoryRectangular:
            HStack(spacing: 6) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                Text(s.paired ? s.strings.addExpense : s.strings.notPaired)
                    .font(Brand.font(15, .semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .widgetURL(s.paired ? URL(string: "oboje://expense") : nil)
            .containerBackground(for: .widget) { Color.clear }
        default:
            homeTile(s)
        }
    }

    @ViewBuilder
    private func homeTile(_ s: Snapshot) -> some View {
        ZStack(alignment: .topTrailing) {
            if s.paired {
                VStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Brand.cobalt)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(.white))
                    Text(s.strings.addExpense)
                        .font(Brand.font(15, .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Text(s.strings.notPaired)
                    .font(Brand.font(15, .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }
            OboejeMark(color: .white.opacity(0.9)).frame(width: 20)
        }
        .widgetURL(s.paired ? URL(string: "oboje://expense") : nil)
        .containerBackground(for: .widget) { Brand.cobalt }
    }
}

struct ObojeQuickExpenseWidget: Widget {
    let kind = "ObojeQuickExpenseWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            QuickExpenseWidgetView(entry: entry)
        }
        .configurationDisplayName("Quick expense")
        .description("Add an expense in one tap.")
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular])
    }
}
