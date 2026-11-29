import SwiftUI
import WidgetKit

/// One big tap target: opens the add-expense sheet in the app through
/// `oboje://expense`. Not paired (or locked): the calm line instead, and no
/// link.
struct QuickExpenseWidgetView: View {
    let entry: SnapshotEntry

    var body: some View {
        let s = entry.snapshot
        ZStack(alignment: .topTrailing) {
            if s.paired {
                VStack(alignment: .leading, spacing: 0) {
                    Image(systemName: "plus")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(Brand.cobalt)
                        .frame(width: 52, height: 52)
                        .background(Circle().fill(.white))
                    Spacer(minLength: 0)
                    Text(s.strings.addExpense)
                        .font(Brand.font(20, .bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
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
        .supportedFamilies([.systemSmall])
    }
}
