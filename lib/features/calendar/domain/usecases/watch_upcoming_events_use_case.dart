import 'package:injectable/injectable.dart';

import '../entities/event.dart';
import '../repositories/events_repository.dart';

@injectable
class WatchUpcomingEventsUseCase {
  const WatchUpcomingEventsUseCase(this._repository);

  final EventsRepository _repository;

  Stream<List<Event>> call(DateTime from) => _repository.watchUpcoming(from);
}
