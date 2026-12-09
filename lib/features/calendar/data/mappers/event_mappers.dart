/// Row ↔ entity mapping for the calendar feature, kept out of
/// `DriftEventsRepository` to keep that file within its line budget.
library;

import '../../../../core/db/app_database.dart';
import '../../domain/entities/event.dart' as domain;

/// Extension on [EventRow].
extension EventRowMapper on EventRow {
  domain.Event toEntity() => domain.Event(
    id: id,
    title: title,
    startsAt: startsAt.toLocal(),
    endsAt: endsAt?.toLocal(),
    allDay: allDay,
    location: location,
    category: category,
    reminderMinutes: reminderMinutes,
    repeatRule: repeatRule,
    repeatUntil: repeatUntil,
    isPinned: isPinned,
    isPersonal: isPersonal,
    createdBy: createdBy,
    updatedAt: updatedAt,
  );
}
