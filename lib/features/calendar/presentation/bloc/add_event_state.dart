import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../../domain/entities/event.dart';
import '../../domain/reminder_option.dart';

part 'add_event_state.freezed.dart';

/// UI state for `AddEventCubit` (add_event_cubit.dart), matching
/// `AddEvent.dc.html`.
@freezed
sealed class AddEventState with _$AddEventState {
  const factory AddEventState.editing({
    required String title,
    required DateTime startsAt,

    /// `null` when the event has no end. For an all-day event this is the
    /// last covered day (date-only, inclusive).
    DateTime? endsAt,
    @Default(RepeatRule.never) RepeatRule repeatRule,

    /// Date-only; `null` repeats forever. Only set when [repeatRule] repeats.
    DateTime? repeatUntil,
    @Default(false) bool allDay,
    @Default('') String location,
    @Default(ReminderOption.none) ReminderOption reminder,
    @Default(false) bool isPinned,

    /// "Just me": visible to the partner, but only the creator can change it.
    @Default(false) bool isPersonal,
    @Default(false) bool submitting,
  }) = AddEventEditing;

  const factory AddEventState.saved(Event event) = AddEventSaved;

  /// [code] is `'unknown'` — `EventsRepository` has no domain-level
  /// failures of its own (unlike `FinanceFailure`), but `submit()` still
  /// guards against anything unexpected `addEvent`/`updateEvent` throws.
  const factory AddEventState.failure(String code) = AddEventFailure;
}

/// Validation of the optional end and repeat-until fields.
extension AddEventEditingValidation on AddEventEditing {
  /// The end is not after the start (all-day: before the start day).
  bool get endInvalid {
    final DateTime? end = endsAt;
    if (end == null) return false;
    return allDay
        ? dateOnly(end).isBefore(dateOnly(startsAt))
        : !end.isAfter(startsAt);
  }

  /// The repeat-until day is before the first occurrence.
  bool get untilInvalid {
    final DateTime? until = repeatUntil;
    return until != null && dateOnly(until).isBefore(dateOnly(startsAt));
  }
}
