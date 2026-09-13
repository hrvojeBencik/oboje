import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/util/clock.dart';
import '../../domain/entities/event.dart';
import '../../domain/usecases/delete_event_use_case.dart';
import '../../domain/usecases/set_pinned_use_case.dart';
import '../../domain/usecases/watch_event_use_case.dart';
import 'event_detail_state.dart';

/// Drives `EventDetailScreen`: the live event stream, the "Show countdown
/// on Home" pin toggle, and delete. `eventId` is a `@factoryParam`, so
/// this is resolved with `getIt<EventDetailCubit>(param1: eventId)`.
@injectable
class EventDetailCubit extends Cubit<EventDetailState> {
  EventDetailCubit(
    @factoryParam this.eventId,
    this._watchEvent,
    this._setPinned,
    this._deleteEvent,
    this._clock,
  ) : super(const EventDetailState.loading());

  final String eventId;
  final WatchEventUseCase _watchEvent;
  final SetPinnedUseCase _setPinned;
  final DeleteEventUseCase _deleteEvent;
  final Clock _clock;

  StreamSubscription<Event?>? _subscription;

  /// Subscribes to the live event stream. Safe to call again; the
  /// previous subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _watchEvent(eventId).listen(
      (Event? event) {
        emit(
          event == null
              ? const EventDetailState.missing()
              : EventDetailState.loaded(event, now: _clock.now()),
        );
      },
      onError: (Object _, StackTrace _) =>
          emit(const EventDetailState.missing()),
    );
  }

  Future<void> setPinned(bool isPinned) => _setPinned(eventId, isPinned);

  Future<void> deleteEvent() => _deleteEvent(eventId);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
