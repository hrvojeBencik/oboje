import 'package:sentry_flutter/sentry_flutter.dart';

import 'app_config.dart';

/// Thin wrapper around Sentry breadcrumbs so call sites don't need to know
/// whether Sentry is enabled. A no-op when [AppConfig.sentryEnabled] is
/// false (the default: no `SENTRY_DSN` configured), so this is safe to
/// call unconditionally from anywhere, including tests.
abstract class AppLogger {
  /// Records a breadcrumb, visible on the next reported Sentry event.
  /// [data] must never contain row payload content — table names and row
  /// ids only (see `SyncEngine._dropRow`, the only current caller).
  static void breadcrumb(String message, {Map<String, Object?>? data}) {
    if (!AppConfig.sentryEnabled) return;
    Sentry.addBreadcrumb(
      Breadcrumb(message: message, data: data, category: 'sync'),
    );
  }
}
