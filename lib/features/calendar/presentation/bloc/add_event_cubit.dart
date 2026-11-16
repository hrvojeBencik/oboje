import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../../../../core/util/clock.dart';
import '../../domain/entities/event.dart';
import '../../domain/event_occurrences.dart' show daysBetween;
import '../../domain/reminder_option.dart';
import '../../domain/usecases/add_event_use_case.dart';
import '../../domain/usecases/update_event_use_case.dart';
import 'add_event_state.dart';

/// Drives `AddEventSheet`: title, date/time, all-day, location, reminder
/// and pin fields, plus submit. [editing] is an optional `@factoryParam`
/// — when set, `submit()` updates that event instead of creating one, so
/// this is resolved with `getIt<AddEventCubit>(param1: editing)`.
@injectable
class AddEventCubit extends Cubit<AddEventState> {
  AddEventCubit(
    @factoryParam this.editing,
    this._addEvent,
    this._updateEvent,
    Clock clock,
  ) : super(
        AddEventState.editing(
          title: editing?.title ?? '',
          startsAt: editing?.startsAt ?? _defaultStart(clock.now()),
          endsAt: editing?.endsAt,
          repeatRule: editing?.repeatRule ?? RepeatRule.never,
          repeatUntil: editing?.repeatUntil,
          allDay: editing?.allDay ?? false,
          location: editing?.location ?? '',
          reminder: ReminderOptionMinutes.fromMinutes(editing?.reminderMinutes),
          isPinned: editing?.isPinned ?? false,
        ),
      );

  final Event? editing;
  final AddEventUseCase _addEvent;
  final UpdateEventUseCase _updateEvent;

  /// Whether this sheet is editing an existing event rather than creating
  /// one.
  bool get isEditing => editing != null;

  /// The next half-hour after [now], the default start time for a new
  /// event.
  static DateTime _defaultStart(DateTime now) {
    final DateTime rounded = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
    ).add(const Duration(hours: 1));
    return rounded;
  }

  void titleChanged(String title) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(current.copyWith(title: title));
  }

  /// Replaces the calendar date of `startsAt`, keeping its time of day and
  /// the event's length.
  void selectDate(DateTime date) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime s = current.startsAt;
    _moveStart(
      current,
      DateTime(date.year, date.month, date.day, s.hour, s.minute),
    );
  }

  /// Replaces the time of day of `startsAt`, keeping its calendar date and
  /// the event's length.
  void selectTime(int hour, int minute) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime s = current.startsAt;
    _moveStart(current, DateTime(s.year, s.month, s.day, hour, minute));
  }

  void _moveStart(AddEventEditing current, DateTime newStart) {
    final DateTime? end = current.endsAt;
    DateTime? newEnd;
    if (end != null) {
      newEnd = current.allDay
          ? DateTime(
              end.year,
              end.month,
              end.day + daysBetween(current.startsAt, newStart),
            )
          : end.add(newStart.difference(current.startsAt));
    }
    emit(current.copyWith(startsAt: newStart, endsAt: newEnd));
  }

  /// Turns the end on (defaulting to start + 1 hour, or the start day for
  /// an all-day event) or off.
  void toggleEnd(bool on) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(
      current.copyWith(
        endsAt: !on
            ? null
            : current.allDay
            ? _midnight(current.startsAt)
            : current.startsAt.add(const Duration(hours: 1)),
      ),
    );
  }

  /// Replaces the end date, keeping the end's time of day.
  void selectEndDate(DateTime date) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime e = current.endsAt ?? current.startsAt;
    emit(
      current.copyWith(
        endsAt: current.allDay
            ? _midnight(date)
            : DateTime(date.year, date.month, date.day, e.hour, e.minute),
      ),
    );
  }

  /// Replaces the end time of day, keeping the end date.
  void selectEndTime(int hour, int minute) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime e = current.endsAt ?? current.startsAt;
    emit(
      current.copyWith(endsAt: DateTime(e.year, e.month, e.day, hour, minute)),
    );
  }

  void selectRepeat(RepeatRule rule) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(
      current.copyWith(
        repeatRule: rule,
        repeatUntil: rule == RepeatRule.never ? null : current.repeatUntil,
      ),
    );
  }

  /// Turns the "until" date on (defaulting to a year after the start) or
  /// off (repeat forever).
  void toggleRepeatUntil(bool on) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime s = current.startsAt;
    emit(
      current.copyWith(
        repeatUntil: on ? DateTime(s.year + 1, s.month, s.day) : null,
      ),
    );
  }

  void selectRepeatUntil(DateTime date) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(current.copyWith(repeatUntil: dateOnly(date)));
  }

  /// Toggling all-day on normalises `startsAt` (and an end, if set) to
  /// local midnight, so the event has no time-of-day component; toggling it
  /// off gives a set end back its one-hour default.
  void toggleAllDay(bool allDay) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime? end = current.endsAt;
    emit(
      current.copyWith(
        allDay: allDay,
        startsAt: allDay ? _midnight(current.startsAt) : current.startsAt,
        endsAt: end == null
            ? null
            : allDay
            ? _midnight(end)
            : current.startsAt.add(const Duration(hours: 1)),
      ),
    );
  }

  /// Local midnight of [date]'s calendar day.
  static DateTime _midnight(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  void locationChanged(String location) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(current.copyWith(location: location));
  }

  void selectReminder(ReminderOption reminder) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(current.copyWith(reminder: reminder));
  }

  void togglePinned(bool isPinned) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(current.copyWith(isPinned: isPinned));
  }

  /// Validates, then either updates [editing] or creates a new event.
  /// Does nothing (no state change) if the title is blank — the sheet's
  /// Save button is disabled in that case, so this is a defensive no-op,
  /// not the primary guard.
  Future<void> submit() async {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final String title = current.title.trim();
    if (title.isEmpty || current.endInvalid || current.untilInvalid) return;

    emit(current.copyWith(submitting: true));
    final String? location = current.location.trim().isEmpty
        ? null
        : current.location.trim();
    final int? reminderMinutes = current.reminder.minutes;
    // All-day events never carry a time-of-day or an end time, so
    // re-normalise defensively even though `toggleAllDay` already does.
    final DateTime startsAt = current.allDay
        ? _midnight(current.startsAt)
        : current.startsAt;
    // An all-day end on the start day is the same as no end.
    final DateTime? rawEnd = current.endsAt;
    final DateTime? endsAt = rawEnd == null
        ? null
        : current.allDay
        ? (dateOnly(rawEnd).isAfter(dateOnly(startsAt))
              ? dateOnly(rawEnd)
              : null)
        : rawEnd;
    final RepeatRule rule = current.repeatRule;
    final DateTime? until = rule == RepeatRule.never
        ? null
        : current.repeatUntil == null
        ? null
        : dateOnly(current.repeatUntil!);
    try {
      final Event? existing = editing;
      if (existing != null) {
        await _updateEvent(
          existing.id,
          title: title,
          startsAt: startsAt,
          allDay: current.allDay,
          location: location,
          clearLocation: location == null,
          reminderMinutes: reminderMinutes,
          clearReminderMinutes: reminderMinutes == null,
          isPinned: current.isPinned,
          endsAt: endsAt,
          clearEndsAt: endsAt == null,
          repeatRule: rule,
          repeatUntil: until,
          clearRepeatUntil: until == null,
        );
        emit(
          AddEventState.saved(
            existing.copyWith(
              title: title,
              startsAt: startsAt,
              allDay: current.allDay,
              location: location,
              reminderMinutes: reminderMinutes,
              isPinned: current.isPinned,
              endsAt: endsAt,
              repeatRule: rule,
              repeatUntil: until,
            ),
          ),
        );
        return;
      }
      final Event event = await _addEvent(
        title: title,
        startsAt: startsAt,
        allDay: current.allDay,
        location: location,
        endsAt: endsAt,
        repeatRule: rule,
        repeatUntil: until,
        reminderMinutes: reminderMinutes,
        isPinned: current.isPinned,
      );
      emit(AddEventState.saved(event));
    } catch (_) {
      emit(const AddEventState.failure('unknown'));
    }
  }
}
