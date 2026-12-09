import SwiftUI
import WidgetKit

/// Upcoming calendar events grouped by day: 3 events in systemMedium and up to
/// 6 in systemLarge. Each row opens its event via `oboje://calendar?event=<id>`,
/// the header opens `oboje://calendar`, and the empty state opens `oboje://event`.
struct UpcomingWidgetView: View {
    let entry: SnapshotEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme

    private var isLarge: Bool { family == .systemLarge }
    private var maxEvents: Int { isLarge ? 6 : 3 }
    private var text: Color { scheme == .dark ? Brand.textDark : Brand.textLight }
    private var muted: Color { scheme == .dark ? Brand.mutedDark : Brand.mutedLight }
    private var accent: Color { scheme == .dark ? Brand.accentTextDark : Brand.cobalt }
    private var accentSoft: Color { scheme == .dark ? Brand.accentSoftDark : Brand.accentSoftLight }
    private var calendarURL: URL { URL(string: "oboje://calendar")! }
    private var addEventURL: URL { URL(string: "oboje://event")! }

    var body: some View {
        let s = entry.snapshot
        let groups = s.paired ? s.groupedUpcoming(on: entry.date, limit: maxEvents) : []
        let totalEvents = groups.reduce(0) { $0 + $1.events.count }
        let widgetTapURL: URL? = {
            guard s.paired else { return nil }
            return groups.isEmpty ? addEventURL : calendarURL
        }()

        ZStack(alignment: .topTrailing) {
            if !s.paired {
                lockedContent(s)
            } else if groups.isEmpty {
                emptyContent(s)
            } else {
                listContent(s, groups: groups, showLocationSubline: isLarge && (groups.count + totalEvents <= 9))
            }
            if !s.paired {
                OboejeMark(color: accent).frame(width: 20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(widgetTapURL)
        .containerBackground(for: .widget) {
            scheme == .dark ? Brand.bgDark : Brand.bgLight
        }
    }

    private func lockedContent(_ s: Snapshot) -> some View {
        VStack {
            Spacer()
            Text(s.strings.notPaired)
                .font(Brand.font(16, .semibold))
                .foregroundStyle(text)
            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func emptyContent(_ s: Snapshot) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            headerBar(title: s.strings.upcomingTitleText)
            Spacer(minLength: 6)
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: isLarge ? 28 : 22, weight: .semibold))
                .foregroundStyle(accent)
                .padding(.bottom, 6)
            Text(s.strings.nothingPlannedText)
                .font(Brand.font(isLarge ? 20 : 17, .bold))
                .foregroundStyle(text)
                .lineLimit(1)
            HStack(spacing: 4) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 11, weight: .semibold))
                Text(s.strings.addDateHintText)
                    .font(Brand.font(13, .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(accent)
            .padding(.top, 2)
            if isLarge {
                Spacer(minLength: 0)
            }
        }
    }

    private func listContent(
        _ s: Snapshot,
        groups: [Snapshot.DayGroup],
        showLocationSubline: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: isLarge ? 7 : 4) {
            Link(destination: calendarURL) {
                headerBar(title: s.strings.upcomingTitleText)
            }
            VStack(alignment: .leading, spacing: isLarge ? 8 : 5) {
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: isLarge ? 4 : 2.5) {
                        Text(group.label)
                            .font(Brand.font(isLarge ? 11.5 : 10.5, .semibold))
                            .foregroundStyle(group.isToday ? accent : muted)
                            .lineLimit(1)
                        ForEach(group.events) { event in
                            Link(destination: event.deepLinkURL ?? calendarURL) {
                                eventRow(
                                    event,
                                    justMeLabel: s.strings.justMeText,
                                    showLocationSubline: showLocationSubline
                                )
                            }
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func headerBar(title: String) -> some View {
        HStack(alignment: .center) {
            Text(title)
                .font(Brand.font(isLarge ? 15 : 13.5, .bold))
                .foregroundStyle(accent)
                .lineLimit(1)
            Spacer(minLength: 8)
            OboejeMark(color: accent).frame(width: 18)
        }
    }

    private func eventRow(
        _ event: Snapshot.Event,
        justMeLabel: String,
        showLocationSubline: Bool
    ) -> some View {
        let hasLocation = !(event.location?.isEmpty ?? true)
        let sublineLocation = showLocationSubline && hasLocation
        return HStack(alignment: sublineLocation ? .top : .center, spacing: 7) {
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(event.isPersonal ? accent.opacity(0.6) : Brand.cobalt)
                .frame(width: 3, height: sublineLocation ? 28 : (isLarge ? 16 : 14))
                .padding(.top, sublineLocation ? 2 : 0)

            Text(event.time)
                .font(Brand.font(isLarge ? 12 : 11, .semibold))
                .monospacedDigit()
                .foregroundStyle(muted)
                .lineLimit(1)
                .frame(minWidth: event.allDay ? nil : (isLarge ? 38 : 34), alignment: .leading)
                .padding(.top, sublineLocation ? 1 : 0)

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 4) {
                    Text(event.title)
                        .font(Brand.font(isLarge ? 13.5 : 12.5, .semibold))
                        .foregroundStyle(text)
                        .lineLimit(1)
                        .layoutPriority(1)
                    if !sublineLocation, let location = event.location, !location.isEmpty {
                        Text("· \(location)")
                            .font(Brand.font(isLarge ? 11.5 : 11, .medium))
                            .foregroundStyle(muted)
                            .lineLimit(1)
                    }
                }
                if sublineLocation, let location = event.location, !location.isEmpty {
                    HStack(spacing: 3) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 8.5, weight: .semibold))
                        Text(location)
                            .font(Brand.font(11, .medium))
                            .lineLimit(1)
                    }
                    .foregroundStyle(muted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if event.isPersonal {
                personalMarker(justMeLabel)
            }
        }
    }

    private func personalMarker(_ label: String) -> some View {
        HStack(spacing: 3) {
            Image(systemName: "person.fill")
                .font(.system(size: 8.5, weight: .semibold))
            if isLarge {
                Text(label)
                    .font(Brand.font(9.5, .semibold))
                    .lineLimit(1)
            }
        }
        .foregroundStyle(accent)
        .padding(.horizontal, isLarge ? 6 : 5)
        .padding(.vertical, 2)
        .background(Capsule().fill(accentSoft))
        .accessibilityLabel(label)
    }
}

struct ObojeUpcomingWidget: Widget {
    let kind = "ObojeUpcomingWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SnapshotProvider()) { entry in
            UpcomingWidgetView(entry: entry)
        }
        .configurationDisplayName("Upcoming")
        .description("Your next calendar dates, grouped by day.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
