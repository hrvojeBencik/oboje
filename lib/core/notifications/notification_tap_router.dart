import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../features/checkin/domain/checkin_notification.dart';
import '../../features/push/domain/push_gateway.dart';
import '../../features/receipts/domain/warranty_notification.dart';
import '../../features/shortcuts/domain/app_action.dart';
import '../../features/shortcuts/domain/app_action_dispatcher.dart';
import '../../features/shortcuts/domain/deep_link_parser.dart';
import 'notification_gateway.dart';
import '../analytics/analytics.dart';
import '../../features/shortcuts/domain/app_action_analytics.dart';

/// Routes notification taps.
///
/// Local reminders: opens the event when the user taps a reminder notification
/// (`ReminderScheduler`, `features/calendar/data/reminder_scheduler.dart`
/// schedules them with the event id as payload). Started once from
/// `main.dart`, right alongside `SessionCubit.start()` — unlike the
/// scheduler itself, this has nothing to do with an active partnership
/// (there's nothing to navigate to until a notification is tapped, so
/// subscribing early is harmless) and must be listening before any
/// cold-start tap payload is replayed on [NotificationGateway.taps].
///
/// Partner push notifications (`PushGateway.taps`) carry an `oboje://`
/// link; it is parsed by [DeepLinkParser] and performed by
/// [AppActionDispatcher], which waits for a signed-in, paired session and a
/// visible home shell, so a tap that cold-starts the app still lands on
/// the right screen. A local notification whose payload is such a link is
/// treated the same way.
@lazySingleton
class NotificationTapRouter {
  NotificationTapRouter(this._gateway, this._push, this._dispatcher);

  final NotificationGateway _gateway;
  final PushGateway _push;
  final AppActionDispatcher _dispatcher;

  StreamSubscription<String>? _sub;
  StreamSubscription<String>? _pushSub;

  /// Subscribes to [NotificationGateway.taps]. Idempotent: a second call
  /// while already started does nothing.
  void start() {
    if (_sub != null) return;
    _sub = _gateway.taps.listen(_onTap);
    _pushSub = _push.taps.listen((String link) {
      Analytics.track(
        AnalyticsEvent.notificationOpened,
        props: const <String, Object?>{'kind': 'push'},
      );
      _onLink(link);
    });
  }

  /// Stops listening (tests).
  Future<void> stop() async {
    await _sub?.cancel();
    await _pushSub?.cancel();
    _sub = null;
    _pushSub = null;
  }

  void _onLink(String link) {
    final Uri? uri = Uri.tryParse(link);
    final AppAction? action = uri == null ? null : DeepLinkParser.parse(uri);
    if (action == null) return;
    trackAppAction(action, source: 'notification');
    unawaited(_dispatcher.dispatch(action));
  }

  void _onTap(String payload) {
    final bool isLink = payload.startsWith('${DeepLinkParser.scheme}://');
    final bool isWarranty = isWarrantyNotificationPayload(payload);
    final String kind = payload == checkinNotificationPayload
        ? 'checkin'
        : isWarranty
        ? 'warranty'
        : isLink
        ? 'link'
        : 'event_reminder';
    Analytics.track(
      AnalyticsEvent.notificationOpened,
      props: <String, Object?>{'kind': kind},
    );
    if (isWarranty) {
      Analytics.track(AnalyticsEvent.warrantyReminderOpened);
    }
    if (isLink) {
      _onLink(payload);
      return;
    }
    // An event reminder: the dispatcher waits for a signed-in session and the
    // home shell, so a cold start works and nothing opens while signed out.
    unawaited(_dispatcher.dispatch(OpenCalendarAction(eventId: payload)));
  }
}
