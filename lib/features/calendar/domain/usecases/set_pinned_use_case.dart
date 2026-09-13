import 'package:injectable/injectable.dart';

import '../repositories/events_repository.dart';

@injectable
class SetPinnedUseCase {
  const SetPinnedUseCase(this._repository);

  final EventsRepository _repository;

  Future<void> call(String eventId, bool isPinned) =>
      _repository.setPinned(eventId, isPinned);
}
