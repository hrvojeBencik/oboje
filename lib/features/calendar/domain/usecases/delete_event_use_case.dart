import 'package:injectable/injectable.dart';

import '../repositories/events_repository.dart';

@injectable
class DeleteEventUseCase {
  const DeleteEventUseCase(this._repository);

  final EventsRepository _repository;

  Future<void> call(String eventId) => _repository.deleteEvent(eventId);
}
