import 'package:freezed_annotation/freezed_annotation.dart';

part 'event.freezed.dart';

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
    @Default(false) bool isPinned,
    required String createdBy,
    required DateTime updatedAt,
  }) = _Event;
}
