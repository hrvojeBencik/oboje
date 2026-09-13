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
