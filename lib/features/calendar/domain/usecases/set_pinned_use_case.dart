import 'package:injectable/injectable.dart';

import '../repositories/events_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class SetPinnedUseCase {
  const SetPinnedUseCase(this._repository);

  final EventsRepository _repository;

  Future<void> call(String eventId, bool isPinned) async {
    await _repository.setPinned(eventId, isPinned);
    Analytics.track(
      AnalyticsEvent.eventPinned,
      props: <String, Object?>{'pinned': isPinned},
    );
  }
}
