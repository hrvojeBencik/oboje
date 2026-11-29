import SwiftUI
import WidgetKit

/// The first upcoming event of the shared calendar: countdown, title, day,
/// time and (medium) location. The timeline has an entry at each midnight,
/// so "Tomorrow" turns into "Today" without the app. Tapping opens the event
/// through `oboje://calendar?event=<id>`, or the calendar when there is none.
struct NextDateWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme

    private var small: Bool { family == .systemSmall }
    private var text: Color { scheme == .dark ? Brand.textDark : Brand.textLight }
    private var muted: Color { scheme == .dark ? Brand.mutedDark : Brand.mutedLight }
    private var accent: Color { scheme == .dark ? Brand.accentTextDark : Brand.cobalt }

    var body: some View {
        let s = entry.snapshot
        let event = s.paired ? s.upcoming(on: entry.date) : nil
        ZStack(alignment: .topTrailing) {
            content(s, event)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            OboejeMark(color: accent).frame(width: 20)
        }
        .widgetURL(url(for: s, event))
        .containerBackground(for: .widget) {
            scheme == .dark ? Brand.bgDark : Brand.bgLight
        }
    }

    @ViewBuilder
    private func content(_ s: Snapshot, _ event: Snapshot.Event?) -> some View {
        if !s.paired {
            VStack {
                Spacer()
                Text(s.strings.notPaired)
                    .font(Brand.font(small ? 14 : 16, .semibold)).foregroundStyle(text)
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else if let event {
            VStack(alignment: .leading, spacing: small ? 4 : 6) {
                Text(event.when(on: entry.date))
                    .font(Brand.font(small ? 12 : 13, .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(Capsule().fill(Brand.cobalt))
                Spacer(minLength: 0)
                Text(event.title)
                    .font(Brand.font(small ? 17 : 22, .bold))
                    .foregroundStyle(text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                detail("calendar", "\(event.date) · \(event.time)")
                if !small, let location = event.location, !location.isEmpty {
                    detail("mappin.and.ellipse", location)
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: "calendar.badge.plus")
                    .font(.system(size: small ? 22 : 26, weight: .semibold))
                    .foregroundStyle(accent)
                Spacer(minLength: 0)
                Text(s.strings.noUpcoming)
                    .font(Brand.font(small ? 16 : 20, .bold)).foregroundStyle(text)
                    .lineLimit(2)
                Text(s.strings.noUpcomingHint)
                    .font(Brand.font(small ? 12 : 13, .medium)).foregroundStyle(muted)
                    .lineLimit(2)
            }
        }
    }

    private func detail(_ symbol: String, _ value: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: small ? 10 : 11, weight: .semibold))
            Text(value)
                .font(Brand.font(small ? 12 : 13, .medium))
                .lineLimit(1)
        }
        .foregroundStyle(muted)
    }

    private func url(for s: Snapshot, _ event: Snapshot.Event?) -> URL? {
        guard s.paired else { return nil }
        guard let event,
            let encoded = event.id.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        else { return URL(string: "oboje://calendar") }
        return URL(string: "oboje://calendar?event=\(encoded)")
    }
}

struct ObojeNextDateWidget: Widget {
    let kind = "ObojeNextDateWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            NextDateWidgetView(entry: entry)
        }
        .configurationDisplayName("Next date")
        .description("Your next shared date, counted down.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
