import 'package:injectable/injectable.dart';

import '../entities/event.dart';
import '../repositories/events_repository.dart';

@injectable
class WatchPastEventsUseCase {
  const WatchPastEventsUseCase(this._repository);

  final EventsRepository _repository;

  Stream<List<Event>> call(DateTime before, {int limit = 20}) =>
      _repository.watchPast(before, limit: limit);
}
