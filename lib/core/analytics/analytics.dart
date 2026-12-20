import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:mightys_pulse/mightys_pulse.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import 'analytics_event.dart';

export 'analytics_event.dart';

/// One recorded signal, for tests (see [Analytics.debugRecorder]).
typedef AnalyticsRecord = ({
  String type,
  num? value,
  Map<String, Object?>? props,
});

/// Product analytics through MightyS Pulse (https://pulse.mightys.dev).
///
/// A static facade in the style of `AppLogger`, so a use case or cubit can
/// record a signal without a new constructor dependency. It is a no-op
/// until [initialize] has run with a configured `PULSE_APP_KEY`, so tests,
/// CI and the store demo build never send anything.
///
/// PRIVACY: signals carry event names and coarse, non-personal properties
/// only (a list type, a flag, a count, an enum name). Never put text the
/// user typed, names, emails, amounts, notes, ids or URLs in [track]'s
/// props. The SDK sends no device identifiers: users are counted by a
/// random install id that is deleted with the app or on opt-out.
abstract final class Analytics {
  static bool _started = false;

  /// When set, every [track] / [screen] call is also handed to it, whether
  /// or not Pulse is running. Tests use it to assert what was recorded.
  @visibleForTesting
  static void Function(AnalyticsRecord record)? debugRecorder;

  /// Where this install came from (an `InstallSource` name), set by
  /// `InstallAttribution` once it is known. Added as the `installSource`
  /// prop to the signals in [sourceTagged], so the dashboard can split
  /// them by network.
  static String? installSource;

  /// The signals that carry `installSource`: the once-per-run session
  /// signal (active users, solo vs paired, Plus share) and the pairing and
  /// Plus funnel.
  static const Set<String> sourceTagged = <String>{
    AnalyticsEvent.sessionResolved,
    AnalyticsEvent.pairingConnected,
    AnalyticsEvent.paywallViewed,
    AnalyticsEvent.purchaseStarted,
    AnalyticsEvent.purchaseResult,
    AnalyticsEvent.restoreResult,
  };

  /// Whether Pulse was started for this run.
  static bool get isEnabled => _started;

  /// Starts Pulse. Call once, early in `main` (Pulse measures launch time
  /// from here). Signals tracked while it starts are queued by the SDK.
  static Future<void> initialize() async {
    if (_started || !AppConfig.pulseEnabled) return;
    _started = true;
    // App Control's Update button opens the store page through the app.
    Pulse.control.onOpenStore = (Uri url) =>
        unawaited(launchUrl(url, mode: LaunchMode.externalApplication));
    await Pulse.initialize(
      AppConfig.pulseAppKey,
      options: const PulseOptions(
        // Crashes and errors already go to Sentry; a second global error
        // hook would only duplicate them and spend the Pulse quota.
        captureErrors: false,
      ),
    );
  }

  /// Records [type] (an [AnalyticsEvent] name) with an optional number and
  /// a few non-personal properties. Never throws.
  static void track(String type, {num? value, Map<String, Object?>? props}) {
    final String? source = installSource;
    if (source != null && sourceTagged.contains(type)) {
      props = <String, Object?>{...?props, 'installSource': source};
    }
    debugRecorder?.call((type: type, value: value, props: props));
    if (!_started) return;
    Pulse.track(type, value: value, props: props);
  }

  /// Records a screen view for a screen the navigator observer cannot see
  /// (the tabs of the home shell).
  static void screen(String name) {
    debugRecorder?.call((
      type: 'pulse.screen_view',
      value: null,
      props: <String, Object?>{'screen': name},
    ));
    if (!_started) return;
    Pulse.screen(name);
  }

  /// Reports an incoming `oboje://` or https link. Pulse keeps only the
  /// scheme, host, a normalised path and utm tags, never the query.
  static void deepLink(Uri uri) {
    if (!_started) return;
    Pulse.deepLink(uri);
  }

  /// Whether the user switched analytics off in Settings. Remembered by the
  /// SDK across launches.
  static bool get optedOut => _started && Pulse.optOut;

  /// Switches collection off (and clears the queue) or back on.
  static Future<void> setOptOut(bool value) async {
    if (!_started) return;
    await Pulse.setOptOut(value);
  }

  /// Observers for the router: screen views for pushed routes, and the
  /// active tab of an `AutoTabsRouter` (tabs are not pushed, so the
  /// navigator observer alone never sees them). Empty when Pulse is off.
  static List<NavigatorObserver> navigatorObservers() => _started
      ? <NavigatorObserver>[Pulse.navigatorObserver, _TabScreenObserver()]
      : const <NavigatorObserver>[];

  /// Wraps the app with Pulse App Control (remote required update,
  /// suggested update, maintenance, announcements). Returns [child]
  /// unchanged when Pulse is off.
  static Widget controlBuilder(BuildContext context, Widget? child) => _started
      ? Pulse.control.builder(context, child)
      : child ?? const SizedBox();
}

class _TabScreenObserver extends AutoRouterObserver {
  @override
  void didInitTabRoute(TabPageRoute route, TabPageRoute? previousRoute) =>
      Analytics.screen(route.name);

  @override
  void didChangeTabRoute(TabPageRoute route, TabPageRoute previousRoute) =>
      Analytics.screen(route.name);
}
