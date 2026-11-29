import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/entities/event.dart';
import '../repeat_rule_label.dart';
import 'personal_event_marker.dart';

/// One event in the agenda (EventRow README): a 4px bar in the colour of
/// the person it belongs to (its creator: `me` or `partner`), the title in
/// bold `body`, and a `caption` line with the day, time (or "All day")
/// and location; a pin in `accent-text` when [isPinned]. A personal event
/// adds a marker line saying whose it is (`PersonalEventMarker`).
///
/// [showDateInCaption] is true for the LATER and EARLIER sections, where
/// the caption names the month too ("Fri 2 Oct · 07:45") since the
/// weekday and day alone aren't enough context that far out.
///
/// With a [deviceEvent] the row stands for an event from the phone's own
/// calendar: read-only, so it is muted, has a thin bar in that calendar's
/// colour, names the calendar, shows a phone icon, and is announced as
/// "From your phone".
class AgendaEventRow extends StatelessWidget {
  const AgendaEventRow({
    super.key,
    required this.event,
    required this.isPinned,
    this.showDateInCaption = false,
    this.showDivider = true,
    this.onTap,
    this.deviceEvent,
  });

  final Event event;
  final bool isPinned;
  final bool showDateInCaption;
  final bool showDivider;
  final VoidCallback? onTap;
  final DeviceEvent? deviceEvent;

  /// "Fri 2 Oct · 10:00 – 11:30 · Weekly", or for an event spanning days
  /// "Fri 10 – Sun 12" (all day) / "Fri 10 22:00 – Sat 11 02:00".
  String _caption(BuildContext context, AppLocalizations l10n) {
    final String locale = Localizations.localeOf(context).toString();
    final DateFormat dayFormat = DateFormat(
      showDateInCaption ? 'EEE d MMM' : 'EEE d',
      locale,
    );
    final DateFormat timeFormat = DateFormat('HH:mm', locale);
    final DateTime start = event.startsAt.toLocal();
    final DateTime? end = event.endsAt?.toLocal();
    final bool multiDay =
        end != null &&
        DateTime(
          end.year,
          end.month,
          end.day,
        ).isAfter(DateTime(start.year, start.month, start.day));

    final String when;
    if (multiDay) {
      when = event.allDay
          ? '${dayFormat.format(start)} – ${dayFormat.format(end)}'
          : '${dayFormat.format(start)} ${timeFormat.format(start)} – '
                '${dayFormat.format(end)} ${timeFormat.format(end)}';
    } else {
      final String time = event.allDay
          ? l10n.allDay
          : end == null
          ? timeFormat.format(start)
          : '${timeFormat.format(start)} – ${timeFormat.format(end)}';
      when = '${dayFormat.format(start)} · $time';
    }
    final String? location = event.location;
    return <String>[
      when,
      if (location != null && location.isNotEmpty) location,
      if (event.repeatRule != RepeatRule.never)
        repeatRuleLabel(l10n, event.repeatRule),
      if (deviceEvent != null && deviceEvent!.calendarName.isNotEmpty)
        deviceEvent!.calendarName,
    ].join(' · ');
  }

  /// The person the event belongs to: whoever created it. A creator who is
  /// neither of us (a deleted partner) gets a neutral colour.
  Color _ownerColor(AppColorTokens c) {
    final int? phoneColor = deviceEvent?.colorValue;
    if (deviceEvent != null) {
      return phoneColor == null ? c.textMuted : Color(phoneColor);
    }
    return _authorColor(c);
  }

  Color _authorColor(AppColorTokens c) =>
      switch (getIt<CurrentPartnership>().authorKind(event.createdBy)) {
        AuthorKind.me => c.me,
        AuthorKind.partner => c.partner,
        AuthorKind.former => c.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final bool fromPhone = deviceEvent != null;
    final String title = event.title.isEmpty
        ? l10n.deviceEventNoTitle
        : event.title;
    return Semantics(
      label: fromPhone
          ? '$title, ${_caption(context, l10n)}, ${l10n.fromYourPhone}'
          : null,
      excludeSemantics: fromPhone,
      button: fromPhone,
      child: Column(
        children: [
          AppPressable(
            onTap: onTap,
            pressedScale: 0.98,
            builder: (BuildContext context, AppPressState state) => Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      key: Key(
                        fromPhone ? 'agendaDeviceBar' : 'agendaEventOwnerBar',
                      ),
                      width: fromPhone ? 3 : 4,
                      decoration: BoxDecoration(
                        color: _ownerColor(c),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: context.textStyles.body.copyWith(
                              fontWeight: fromPhone
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              color: fromPhone ? c.textMuted : null,
                            ),
                          ),
                          Text(
                            _caption(context, l10n),
                            style: context.textStyles.caption,
                          ),
                          if (event.isPersonal)
                            PersonalEventMarker(event: event),
                        ],
                      ),
                    ),
                    if (fromPhone) ...[
                      const SizedBox(width: AppSpacing.space2),
                      Center(
                        child: Icon(
                          Icons.smartphone_outlined,
                          key: const Key('agendaDeviceIcon'),
                          size: AppSizing.iconSmall,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                    if (isPinned) ...[
                      const SizedBox(width: AppSpacing.space2),
                      Center(
                        child: Icon(
                          Icons.push_pin_outlined,
                          size: AppSizing.iconSmall,
                          color: c.accentText,
                          semanticLabel: l10n.pinnedLabel,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (showDivider)
            Divider(
              height: 1,
              thickness: 1,
              indent: AppSpacing.space4,
              endIndent: AppSpacing.space4,
              color: c.line,
            ),
        ],
      ),
    );
  }
}
