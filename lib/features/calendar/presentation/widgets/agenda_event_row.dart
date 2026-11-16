import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../domain/entities/event.dart';

/// One event in the agenda (EventRow README): a 4px bar in the colour of
/// the person it belongs to (its creator: `me` or `partner`), the title in
/// bold `body`, and a `caption` line with the day, time (or "All day")
/// and location; a pin in `accent-text` when [isPinned].
///
/// [showDateInCaption] is true for the LATER and EARLIER sections, where
/// the caption names the month too ("Fri 2 Oct · 07:45") since the
/// weekday and day alone aren't enough context that far out.
class AgendaEventRow extends StatelessWidget {
  const AgendaEventRow({
    super.key,
    required this.event,
    required this.isPinned,
    this.showDateInCaption = false,
    this.showDivider = true,
    this.onTap,
  });

  final Event event;
  final bool isPinned;
  final bool showDateInCaption;
  final bool showDivider;
  final VoidCallback? onTap;

  String _caption(AppLocalizations l10n) {
    final DateTime local = event.startsAt.toLocal();
    final String day = DateFormat(showDateInCaption ? 'EEE d MMM' : 'EEE d')
        .format(local);
    final String time = event.allDay
        ? l10n.allDay
        : DateFormat('HH:mm').format(local);
    final String? location = event.location;
    return <String>[
      day,
      time,
      if (location != null && location.isNotEmpty) location,
    ].join(' · ');
  }

  /// The person the event belongs to: whoever created it. A creator who is
  /// neither of us (a deleted partner) gets a neutral colour.
  Color _ownerColor(AppColorTokens c) =>
      switch (getIt<CurrentPartnership>().authorKind(event.createdBy)) {
        AuthorKind.me => c.me,
        AuthorKind.partner => c.partner,
        AuthorKind.former => c.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Column(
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
                    key: const Key('agendaEventOwnerBar'),
                    width: 4,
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
                          event.title,
                          style: context.textStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(_caption(l10n), style: context.textStyles.caption),
                      ],
                    ),
                  ),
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
    );
  }
}
