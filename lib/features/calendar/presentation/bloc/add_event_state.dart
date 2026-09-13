import 'package:freezed_annotation/freezed_annotation.dart';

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
    @Default(false) bool allDay,
    @Default('') String location,
    @Default(ReminderOption.none) ReminderOption reminder,
    @Default(false) bool isPinned,
    @Default(false) bool submitting,
  }) = AddEventEditing;

  const factory AddEventState.saved(Event event) = AddEventSaved;

  /// [code] is `'unknown'` — `EventsRepository` has no domain-level
  /// failures of its own (unlike `FinanceFailure`), but `submit()` still
  /// guards against anything unexpected `addEvent`/`updateEvent` throws.
  const factory AddEventState.failure(String code) = AddEventFailure;
}
