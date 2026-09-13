import 'package:injectable/injectable.dart';

import '../entities/event.dart';
import '../repositories/events_repository.dart';

@injectable
class WatchEventUseCase {
  const WatchEventUseCase(this._repository);

  final EventsRepository _repository;

  Stream<Event?> call(String eventId) => _repository.watchEvent(eventId);
}
