import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../../../../core/util/calendar_days.dart';
import '../../../../core/util/clock.dart';
import '../../domain/entities/event.dart';
import '../../domain/reminder_option.dart';
import '../../domain/usecases/add_event_use_case.dart';
import '../../domain/usecases/delete_event_use_case.dart';
import '../../domain/usecases/update_event_use_case.dart';
import 'add_event_state.dart';

/// Drives `AddEventSheet`: title, date/time, all-day, repeat, location,
/// reminder, pin and audience (together / just me) fields, plus submit and delete. [editing] is an
/// optional `@factoryParam`: when set, `submit()` updates that event
/// instead of creating one. [initialDay] (second `@factoryParam`) is the
/// day a new event starts on (the calendar's selected day); it defaults to
/// today. Resolved with
/// `getIt<AddEventCubit>(param1: editing, param2: initialDay)`.
@injectable
class AddEventCubit extends Cubit<AddEventState> {
  AddEventCubit(
    @factoryParam this.editing,
    @factoryParam DateTime? initialDay,
    this._addEvent,
    this._updateEvent,
    this._deleteEvent,
    this._clock,
  ) : super(
        AddEventState.editing(
          title: editing?.title ?? '',
          startsAt:
              editing?.startsAt.toLocal() ??
              _defaultStart(_clock.now(), initialDay),
          endsAt: editing != null
              ? editing.endsAt?.toLocal()
              : _defaultStart(
                  _clock.now(),
                  initialDay,
                ).add(const Duration(hours: 1)),
          repeatRule: editing?.repeatRule ?? RepeatRule.never,
          repeatUntil: editing?.repeatUntil,
          allDay: editing?.allDay ?? false,
          location: editing?.location ?? '',
          reminder: ReminderOptionMinutes.fromMinutes(editing?.reminderMinutes),
          isPinned: editing?.isPinned ?? false,
          isPersonal: editing?.isPersonal ?? false,
        ),
      ) {
    _initial = state;
  }

  /// The state the sheet opened with, for [isDirty].
  late final AddEventState _initial;

  /// Whether closing the sheet now would lose something the user entered:
  /// any field differs from how the sheet opened and nothing was saved.
  /// The sheet's dismiss guard asks before throwing that away.
  bool get isDirty {
    final AddEventState current = state;
    final AddEventState initial = _initial;
    if (current is! AddEventEditing || initial is! AddEventEditing) {
      return false;
    }
    return current.copyWith(submitting: false) !=
        initial.copyWith(submitting: false);
  }

  final Event? editing;
  final AddEventUseCase _addEvent;
  final UpdateEventUseCase _updateEvent;
  final DeleteEventUseCase _deleteEvent;
  final Clock _clock;

  /// Local wall-clock "now" from the injected [Clock], so the sheet and its
  /// pickers agree with the cubit on what day today is.
  DateTime get now => _clock.now().toLocal();

  /// Time of day and length remembered while all-day is on, so turning it
  /// off again gives the event its old slot back.
  (int, int)? _clockBeforeAllDay;
  Duration? _lengthBeforeAllDay;

  /// Whether this sheet is editing an existing event rather than creating
  /// one.
  bool get isEditing => editing != null;

  /// The next full hour after [now] on [day] (default: today), the default
  /// start for a new event. Capped at 23:00 so opening the sheet between
  /// 23:00 and 23:59 never silently rolls over to tomorrow 00:00.
  static DateTime _defaultStart(DateTime now, DateTime? day) {
    final DateTime localNow = now.toLocal();
    final DateTime base = day == null ? localNow : dateOnly(day);
    return DateTime(
      base.year,
      base.month,
      base.day,
      math.min(localNow.hour + 1, 23),
    );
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
              end.day + calendarDaysBetween(current.startsAt, newStart),
            )
          : end.add(newStart.difference(current.startsAt));
    }
    emit(current.copyWith(startsAt: newStart, endsAt: newEnd));
  }

  /// Replaces the end date (all-day: the last covered day), keeping the
  /// end's time of day.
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

  /// Sets the end's time of day on the start's day, or on the next day
  /// when that would not be after the start (an overnight event).
  void selectEndTime(int hour, int minute) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime s = current.startsAt;
    DateTime end = DateTime(s.year, s.month, s.day, hour, minute);
    if (!end.isAfter(s)) {
      end = DateTime(s.year, s.month, s.day + 1, hour, minute);
    }
    emit(current.copyWith(endsAt: end));
  }

  /// Ends the event [length] after its start.
  void selectDuration(Duration length) {
    final AddEventState current = state;
    if (current is! AddEventEditing || current.allDay) return;
    emit(current.copyWith(endsAt: current.startsAt.add(length)));
  }

  /// Ends the event at 23:00 that evening; an event starting at or after
  /// 22:00 gets an hour instead.
  void selectEndOfEvening() {
    final AddEventState current = state;
    if (current is! AddEventEditing || current.allDay) return;
    final DateTime s = current.startsAt;
    final DateTime night = DateTime(s.year, s.month, s.day, 23);
    selectDuration(
      night.isAfter(s) && s.hour < 22
          ? night.difference(s)
          : const Duration(hours: 1),
    );
  }

  /// Drops the end (an event with only a start time).
  void clearEnd() {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(current.copyWith(endsAt: null));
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
  /// local midnight, remembering the time slot; toggling it off restores
  /// that slot (9:00 for one hour when there is none).
  void toggleAllDay(bool allDay) {
    final AddEventState current = state;
    if (current is! AddEventEditing || current.allDay == allDay) return;
    final DateTime s = current.startsAt;
    final DateTime? end = current.endsAt;
    if (allDay) {
      _clockBeforeAllDay = (s.hour, s.minute);
      _lengthBeforeAllDay = end?.difference(s);
      // A timed event ending at exact midnight (e.g. 23:00 – 00:00) does not
      // cover the next day.
      final DateTime? allDayEnd;
      if (end == null) {
        allDayEnd = null;
      } else if (end.isAfter(s) &&
          end.hour == 0 &&
          end.minute == 0 &&
          end.second == 0 &&
          end.millisecond == 0 &&
          end.microsecond == 0) {
        allDayEnd = addCalendarDays(end, -1);
      } else {
        allDayEnd = _midnight(end);
      }
      emit(
        current.copyWith(
          allDay: true,
          startsAt: _midnight(s),
          endsAt: allDayEnd,
        ),
      );
      return;
    }
    final (int, int) clock = _clockBeforeAllDay ?? (9, 0);
    final DateTime start = DateTime(s.year, s.month, s.day, clock.$1, clock.$2);
    emit(
      current.copyWith(
        allDay: false,
        startsAt: start,
        endsAt: start.add(_lengthBeforeAllDay ?? const Duration(hours: 1)),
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

  void selectPersonal(bool isPersonal) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(current.copyWith(isPersonal: isPersonal));
  }

  /// Deletes [editing] (the whole series for a repeating event). Returns
  /// whether it worked.
  Future<bool> delete() async {
    final Event? existing = editing;
    final AddEventState current = state;
    if (existing == null || current is! AddEventEditing) return false;
    emit(current.copyWith(submitting: true));
    try {
      await _deleteEvent(existing.id);
      return true;
    } catch (_) {
      emit(current.copyWith(submitting: false));
      return false;
    }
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
          isPersonal: current.isPersonal,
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
              isPersonal: current.isPersonal,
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
        isPersonal: current.isPersonal,
      );
      emit(AddEventState.saved(event));
    } catch (_) {
      emit(const AddEventState.failure('unknown'));
    }
  }
}
