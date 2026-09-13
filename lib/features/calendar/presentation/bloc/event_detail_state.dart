import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/event.dart';

part 'event_detail_state.freezed.dart';

/// UI state for `EventDetailCubit` (event_detail_cubit.dart).
@freezed
sealed class EventDetailState with _$EventDetailState {
  const factory EventDetailState.loading() = EventDetailLoading;

  /// [now] is `Clock.now()` at the last rebuild, so the countdown-days
  /// badge is testable and consistent with the rest of the cubit's clock.
  const factory EventDetailState.loaded(Event event, {required DateTime now}) =
      EventDetailLoaded;

  /// The event was deleted (by either partner) while this screen was
  /// open; the screen pops itself.
  const factory EventDetailState.missing() = EventDetailMissing;
}
