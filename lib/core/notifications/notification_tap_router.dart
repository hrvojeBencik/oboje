import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../features/push/domain/push_gateway.dart';
import '../../features/shortcuts/domain/app_action.dart';
import '../../features/shortcuts/domain/app_action_dispatcher.dart';
import '../../features/shortcuts/domain/deep_link_parser.dart';
import '../router/app_router.dart';
import '../router/root_navigator.dart';
import 'notification_gateway.dart';
import '../analytics/analytics.dart';
import '../../features/shortcuts/domain/app_action_analytics.dart';

/// Routes notification taps.
///
/// Local reminders: pushes `EventDetailRoute` when the user taps a reminder notification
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
  NotificationTapRouter(
    this._gateway,
    this._rootNavigator,
    this._push,
    this._dispatcher,
  );

  final NotificationGateway _gateway;
  final RootNavigator _rootNavigator;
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
    Analytics.track(
      AnalyticsEvent.notificationOpened,
      props: <String, Object?>{
        'kind': payload.startsWith('${DeepLinkParser.scheme}://')
            ? 'link'
            : 'event_reminder',
      },
    );
    if (payload.startsWith('${DeepLinkParser.scheme}://')) {
      _onLink(payload);
      return;
    }
    if (_tryPush(payload)) return;
    // Cold-start tap: `taps` can replay the launch payload before
    // `RootNavigator.navigatorKey` is attached to a working `Navigator`
    // (this is subscribed to before `runApp`), so `overlayContext` isn't
    // available yet. A *single* `addPostFrameCallback` isn't enough on its
    // own: the app's very first drawn frame can still be a placeholder
    // (e.g. the router resolving its initial route asynchronously) with
    // no attached `Navigator` yet, and a post-frame callback only fires
    // once. So retry on every subsequent frame until one finds a context.
    _retryOnNextFrame(payload);
  }

  void _retryOnNextFrame(String payload) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_tryPush(payload)) return;
      _retryOnNextFrame(payload);
    });
  }

  /// Pushes `EventDetailRoute` if a usable [BuildContext] is available right
  /// now; returns whether it did.
  bool _tryPush(String payload) {
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context == null) return false;
    unawaited(context.router.push(EventDetailRoute(eventId: payload)));
    return true;
  }
}
