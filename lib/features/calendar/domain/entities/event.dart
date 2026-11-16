import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show RepeatRule;

part 'event.freezed.dart';

/// [endsAt] is the end instant of a timed event; for an all-day event it is
/// the LAST covered day at local midnight (end date inclusive). [repeatRule]
/// and [repeatUntil] (a date-only value, inclusive) describe the whole
/// series; occurrences are computed by `occurrencesInRange`.
///
/// A shared calendar event (spec §4.1 `events`). [reminderMinutes] is how
/// long before [startsAt] a local notification fires (`ReminderScheduler`,
/// Task 2), `null` meaning no reminder. A pinned ([isPinned]) event shows
/// a countdown on Home (`HomeCubit`, Task 3) and on `EventDetailScreen`.
@freezed
abstract class Event with _$Event {
  const factory Event({
    required String id,
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    @Default(false) bool allDay,
    String? location,
    String? category,
    int? reminderMinutes,
    @Default(RepeatRule.never) RepeatRule repeatRule,
    DateTime? repeatUntil,
    @Default(false) bool isPinned,
    required String createdBy,
    required DateTime updatedAt,
  }) = _Event;
}
