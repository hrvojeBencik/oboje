import SwiftUI
import WidgetKit

/// The first upcoming event of the calendar: countdown, title, day, time and
/// (medium) location. The timeline has an entry at each midnight, so
/// "Tomorrow" turns into "Today" without the app. Tapping opens the event
/// through `oboje://calendar?event=<id>`, or the calendar when there is none.
struct NextDateWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme

    private var small: Bool { family == .systemSmall }
    private var text: Color { scheme == .dark ? Brand.textDark : Brand.textLight }
    private var muted: Color { scheme == .dark ? Brand.mutedDark : Brand.mutedLight }
    private var accent: Color { scheme == .dark ? Brand.accentTextDark : Brand.cobalt }
    private var accentSoft: Color { scheme == .dark ? Brand.accentSoftDark : Brand.accentSoftLight }

    var body: some View {
        let s = entry.snapshot
        let event = s.paired ? s.upcoming(on: entry.date) : nil
        ZStack(alignment: .topTrailing) {
            content(s, event)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            OboejeMark(color: accent).frame(width: small ? 18 : 20)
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
                HStack(spacing: 6) {
                    Text(event.when(on: entry.date, strings: s.strings))
                        .font(Brand.font(small ? 11.5 : 13, .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .padding(.horizontal, small ? 9 : 10)
                        .padding(.vertical, small ? 3.5 : 4)
                        .background(Capsule().fill(Brand.cobalt))
                    if !small && event.isPersonal {
                        personalBadge(label: s.strings.justMeText)
                    }
                }
                .padding(.trailing, 24)
                Spacer(minLength: 4)
                Text(event.title)
                    .font(Brand.font(small ? 16.5 : 22, .bold))
                    .foregroundStyle(text)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                if small {
                    VStack(alignment: .leading, spacing: 2) {
                        detail("calendar", event.date)
                        HStack(spacing: 5) {
                            detail("clock", event.time)
                            if event.isPersonal {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundStyle(accent)
                                    .accessibilityLabel(s.strings.justMeText)
                            }
                        }
                    }
                } else {
                    detail("calendar", "\(event.date) · \(event.time)")
                    if let location = event.location, !location.isEmpty {
                        detail("mappin.and.ellipse", location)
                    }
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

    private func personalBadge(label: String) -> some View {
        HStack(spacing: 3) {
            Image(systemName: "person.fill")
                .font(.system(size: 9, weight: .semibold))
            Text(label)
                .font(Brand.font(10.5, .semibold))
                .lineLimit(1)
        }
        .foregroundStyle(accent)
        .padding(.horizontal, 7)
        .padding(.vertical, 3.5)
        .background(Capsule().fill(accentSoft))
    }

    private func detail(_ symbol: String, _ value: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: small ? 10 : 11, weight: .semibold))
            Text(value)
                .font(Brand.font(small ? 11.5 : 13, .medium))
                .lineLimit(1)
        }
        .foregroundStyle(muted)
    }

    private func url(for s: Snapshot, _ event: Snapshot.Event?) -> URL? {
        guard s.paired else { return nil }
        return event?.deepLinkURL ?? URL(string: "oboje://calendar")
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
