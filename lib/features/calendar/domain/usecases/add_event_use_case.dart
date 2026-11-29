import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../entities/event.dart';
import '../repositories/events_repository.dart';
import '../../../../core/analytics/analytics.dart';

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
    RepeatRule repeatRule = RepeatRule.never,
    DateTime? repeatUntil,
    bool isPinned = false,
    bool isPersonal = false,
  }) async {
    final Event result = await _repository.addEvent(
      title: title,
      startsAt: startsAt,
      endsAt: endsAt,
      allDay: allDay,
      location: location,
      category: category,
      reminderMinutes: reminderMinutes,
      repeatRule: repeatRule,
      repeatUntil: repeatUntil,
      isPinned: isPinned,
      isPersonal: isPersonal,
    );
    Analytics.track(
      AnalyticsEvent.eventCreated,
      props: <String, Object?>{
        'allDay': allDay,
        'end': endsAt != null,
        'repeat': repeatRule.name,
        'reminder': reminderMinutes != null,
        'location': location != null && location.isNotEmpty,
        'category': category != null,
        'pinned': isPinned,
        'personal': isPersonal,
      },
    );
    return result;
  }
}
