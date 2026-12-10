/// A user-facing reminder choice for `AddEventSheet`, mapped to/from
/// `Event.reminderMinutes` (entities/event.dart) — the number of minutes
/// before `Event.startsAt` a local notification fires (`ReminderScheduler`,
/// Task 2). [none] maps to a `null` `reminderMinutes`.
enum ReminderOption { none, m15, h1, d1, w1 }

/// Conversion between [ReminderOption] and `Event.reminderMinutes`.
extension ReminderOptionMinutes on ReminderOption {
  /// Minutes before the event this option represents, or `null` for
  /// [ReminderOption.none].
  int? get minutes => switch (this) {
    ReminderOption.none => null,
    ReminderOption.m15 => 15,
    ReminderOption.h1 => 60,
    ReminderOption.d1 => 60 * 24,
    ReminderOption.w1 => 60 * 24 * 7,
  };

  /// The [ReminderOption] matching [minutes] (`null` -> [ReminderOption.none]),
  /// falling back to [ReminderOption.none] for any other, non-standard
  /// value (e.g. one written by a future app version this one doesn't
  /// recognize).
  static ReminderOption fromMinutes(int? minutes) => switch (minutes) {
    null => ReminderOption.none,
    15 => ReminderOption.m15,
    60 => ReminderOption.h1,
    1440 => ReminderOption.d1,
    10080 => ReminderOption.w1,
    _ => ReminderOption.none,
  };
}

/// Local hour (09:00) at which reminders for all-day events fire.
const int allDayReminderHour = 9;

/// Computes the local wall-clock instant a reminder should fire for one
/// occurrence starting at [occurrenceStart].
///
/// - Whole-day leads (e.g. 1 day, 1 week) use calendar-day arithmetic so DST
///   transitions never shift the reminder by an hour or an extra day.
/// - All-day events anchor at [allDayReminderHour]:00 local, with the lead
///   counted in whole days before; sub-day leads ("15 min", "1 hour") fire at
///   09:00 on the event's own day.
DateTime reminderFireTime({
  required DateTime occurrenceStart,
  required bool allDay,
  required int reminderMinutes,
}) {
  final DateTime local = occurrenceStart.toLocal();
  if (allDay) {
    final int daysBefore = reminderMinutes ~/ 1440;
    return DateTime(
      local.year,
      local.month,
      local.day - daysBefore,
      allDayReminderHour,
    );
  }
  if (reminderMinutes >= 1440 && reminderMinutes % 1440 == 0) {
    final int daysBefore = reminderMinutes ~/ 1440;
    return DateTime(
      local.year,
      local.month,
      local.day - daysBefore,
      local.hour,
      local.minute,
    );
  }
  return local.subtract(Duration(minutes: reminderMinutes));
}
