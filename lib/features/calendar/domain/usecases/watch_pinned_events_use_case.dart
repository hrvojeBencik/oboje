import 'package:injectable/injectable.dart';

import '../entities/event.dart';
import '../repositories/events_repository.dart';

@injectable
class WatchPinnedEventsUseCase {
  const WatchPinnedEventsUseCase(this._repository);

  final EventsRepository _repository;

  Stream<List<Event>> call() => _repository.watchPinned();
}
