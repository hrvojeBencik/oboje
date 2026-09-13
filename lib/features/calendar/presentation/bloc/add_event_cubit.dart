import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/util/clock.dart';
import '../../domain/entities/event.dart';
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

  /// Replaces the calendar date of `startsAt`, keeping its time of day.
  void selectDate(DateTime date) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime s = current.startsAt;
    emit(
      current.copyWith(
        startsAt: DateTime(date.year, date.month, date.day, s.hour, s.minute),
      ),
    );
  }

  /// Replaces the time of day of `startsAt`, keeping its calendar date.
  void selectTime(int hour, int minute) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    final DateTime s = current.startsAt;
    emit(
      current.copyWith(
        startsAt: DateTime(s.year, s.month, s.day, hour, minute),
      ),
    );
  }

  /// Toggling all-day on normalises `startsAt` to local midnight of the
  /// currently chosen date, so the event has no time-of-day component.
  void toggleAllDay(bool allDay) {
    final AddEventState current = state;
    if (current is! AddEventEditing) return;
    emit(
      current.copyWith(
        allDay: allDay,
        startsAt: allDay ? _midnight(current.startsAt) : current.startsAt,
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
    if (title.isEmpty) return;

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
          clearEndsAt: current.allDay,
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
              endsAt: current.allDay ? null : existing.endsAt,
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
        reminderMinutes: reminderMinutes,
        isPinned: current.isPinned,
      );
      emit(AddEventState.saved(event));
    } catch (_) {
      emit(const AddEventState.failure('unknown'));
    }
  }
}
