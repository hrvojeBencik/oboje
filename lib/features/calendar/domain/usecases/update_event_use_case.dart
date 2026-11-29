import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../repositories/events_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class UpdateEventUseCase {
  const UpdateEventUseCase(this._repository);

  final EventsRepository _repository;

  Future<void> call(
    String eventId, {
    String? title,
    DateTime? startsAt,
    DateTime? endsAt,
    bool clearEndsAt = false,
    bool? allDay,
    String? location,
    bool clearLocation = false,
    String? category,
    bool clearCategory = false,
    int? reminderMinutes,
    bool clearReminderMinutes = false,
    RepeatRule? repeatRule,
    DateTime? repeatUntil,
    bool clearRepeatUntil = false,
    bool? isPinned,
    bool? isPersonal,
  }) async {
    await _repository.updateEvent(
      eventId,
      title: title,
      startsAt: startsAt,
      endsAt: endsAt,
      clearEndsAt: clearEndsAt,
      allDay: allDay,
      location: location,
      clearLocation: clearLocation,
      category: category,
      clearCategory: clearCategory,
      reminderMinutes: reminderMinutes,
      clearReminderMinutes: clearReminderMinutes,
      repeatRule: repeatRule,
      repeatUntil: repeatUntil,
      clearRepeatUntil: clearRepeatUntil,
      isPinned: isPinned,
      isPersonal: isPersonal,
    );
    Analytics.track(AnalyticsEvent.eventUpdated);
  }
}
