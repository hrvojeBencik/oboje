import 'package:injectable/injectable.dart';

import '../entities/event.dart';
import '../repositories/events_repository.dart';

@injectable
class AddEventUseCase {
  const AddEventUseCase(this._repository);

  final EventsRepository _repository;

  Future<Event> call({
    required String title,
    required DateTime startsAt,
    DateTime? endsAt,
    bool allDay = false,
    String? location,
    String? category,
    int? reminderMinutes,
    bool isPinned = false,
  }) => _repository.addEvent(
    title: title,
    startsAt: startsAt,
    endsAt: endsAt,
    allDay: allDay,
    location: location,
    category: category,
    reminderMinutes: reminderMinutes,
    isPinned: isPinned,
  );
}
