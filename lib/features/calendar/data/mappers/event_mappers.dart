/// Row ↔ entity mapping for the calendar feature, kept out of
/// `DriftEventsRepository` to keep that file within its line budget.
library;

import '../../../../core/db/app_database.dart';
import '../../../../core/db/date_only.dart';
import '../../domain/entities/event.dart' as domain;

/// Extension on [EventRow].
extension EventRowMapper on EventRow {
  domain.Event toEntity() => domain.Event(
    id: id,
    title: title,
    startsAt: allDay ? calendarDateFromStorage(startsAt) : startsAt.toLocal(),
    endsAt: endsAt == null
        ? null
        : (allDay ? calendarDateFromStorage(endsAt!) : endsAt!.toLocal()),
    allDay: allDay,
    location: location,
    category: category,
    reminderMinutes: reminderMinutes,
    repeatRule: repeatRule,
    repeatUntil: repeatUntil == null
        ? null
        : calendarDateFromStorage(repeatUntil!),
    isPinned: isPinned,
    isPersonal: isPersonal,
    createdBy: createdBy,
    updatedAt: updatedAt,
  );
}
