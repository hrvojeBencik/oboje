import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:home_widget/home_widget.dart';

import '../domain/widget_snapshot.dart';

/// The App Group the iOS widget extension shares with the app (entitlements
/// on `Runner` and `ObojeWidgets`).
const String widgetAppGroupId = 'group.dev.hrvojebencik.oboje';

/// One home-screen widget the app refreshes: the iOS WidgetKit `kind` and
/// the Android `AppWidgetProvider` class (fully qualified).
typedef WidgetTarget = ({String iosKind, String androidClass});

const List<WidgetTarget> widgetTargets = <WidgetTarget>[
  (
    iosKind: 'ObojeShoppingWidget',
    androidClass: 'dev.hrvojebencik.oboje.ShoppingWidgetProvider',
  ),
  (
    iosKind: 'ObojeNextDateWidget',
    androidClass: 'dev.hrvojebencik.oboje.NextDateWidgetProvider',
  ),
  (
    iosKind: 'ObojeUpcomingWidget',
    androidClass: 'dev.hrvojebencik.oboje.UpcomingWidgetProvider',
  ),
  (
    iosKind: 'ObojeQuickExpenseWidget',
    androidClass: 'dev.hrvojebencik.oboje.QuickExpenseWidgetProvider',
  ),
];

/// Writes the widget snapshot through the `home_widget` plugin, debounced,
/// and tells the platform to redraw. Skips a write whose JSON equals the
/// last one written, so streams that re-emit the same data cost nothing.
class HomeWidgetWriter {
  HomeWidgetWriter({this.debounce = const Duration(milliseconds: 800)});

  final Duration debounce;

  Timer? _timer;
  String Function()? _pending;
  String? _lastWritten;
  bool _initialised = false;

  /// Points the plugin at the shared App Group (a no-op on Android).
  Future<void> init() async {
    if (_initialised) return;
    _initialised = true;
    try {
      await HomeWidget.setAppGroupId(widgetAppGroupId);
    } catch (error) {
      debugPrint('HomeWidgetWriter: setAppGroupId failed: $error');
    }
  }

  /// Queues a write of what [build] returns when the debounce elapses. A
  /// newer call replaces the queued one.
  void schedule(String Function() build) {
    _pending = build;
    _timer?.cancel();
    _timer = Timer(debounce, () => unawaited(flush()));
  }

  /// Writes the queued snapshot now (e.g. when the app is paused). No-op
  /// when nothing is queued.
  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    final String Function()? build = _pending;
    _pending = null;
    if (build == null) return;
    final String json = build();
    if (json == _lastWritten) return;
    await init();
    try {
      await HomeWidget.saveWidgetData<String>(WidgetSnapshot.storageKey, json);
      _lastWritten = json;
      await _refresh();
    } catch (error) {
      debugPrint('HomeWidgetWriter: write failed: $error');
    }
  }

  /// Removes the snapshot (sign-out, account deletion) and redraws, so no
  /// data of the previous account stays on the home screen. Drops any
  /// queued write.
  Future<void> clear() async {
    _timer?.cancel();
    _timer = null;
    _pending = null;
    _lastWritten = null;
    await init();
    try {
      await HomeWidget.saveWidgetData<String>(WidgetSnapshot.storageKey, null);
      await _refresh();
    } catch (error) {
      debugPrint('HomeWidgetWriter: clear failed: $error');
    }
  }

  Future<void> _refresh() async {
    for (final WidgetTarget target in widgetTargets) {
      try {
        await HomeWidget.updateWidget(
          iOSName: target.iosKind,
          qualifiedAndroidName: target.androidClass,
        );
      } catch (error) {
        debugPrint('HomeWidgetWriter: update ${target.iosKind} failed: $error');
      }
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _pending = null;
  }
}
