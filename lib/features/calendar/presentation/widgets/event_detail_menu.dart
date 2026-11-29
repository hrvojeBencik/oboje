import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/event.dart';
import 'add_event_sheet.dart';

/// `EventDetailHeader`'s overflow menu (shown only to whoever may change
/// the event): Edit only — Delete has its own
/// standalone danger button on the screen (`EventDetail.dc.html`), unlike
/// `FundDetailMenu`/`ListDetailMenu` which fold both into the menu.
class EventDetailMenu extends StatelessWidget {
  const EventDetailMenu({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_horiz, color: context.colors.text),
      onSelected: (String value) {
        if (value == 'edit') {
          unawaited(showAddEventSheet(context, editing: event));
        }
      },
      itemBuilder: (BuildContext _) => [
        PopupMenuItem(value: 'edit', child: Text(l10n.editEvent)),
      ],
    );
  }
}
