import 'package:injectable/injectable.dart';

import '../repositories/events_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class DeleteEventUseCase {
  const DeleteEventUseCase(this._repository);

  final EventsRepository _repository;

  Future<void> call(String eventId) async {
    await _repository.deleteEvent(eventId);
    Analytics.track(AnalyticsEvent.eventDeleted);
  }
}
