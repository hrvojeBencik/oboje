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

  /// Sends a warning as a Sentry log (and a breadcrumb). Same rule as
  /// [breadcrumb]: never put row payload or personal content in [message]
  /// or [data].
  static void warn(String message, {Map<String, Object?>? data}) {
    if (!AppConfig.sentryEnabled) return;
    breadcrumb(message, data: data);
    Sentry.logger.warn(message, attributes: _attributes(data));
  }

  /// Sends an error as a Sentry log (and a breadcrumb). See [warn].
  static void error(String message, {Map<String, Object?>? data}) {
    if (!AppConfig.sentryEnabled) return;
    breadcrumb(message, data: data);
    Sentry.logger.error(message, attributes: _attributes(data));
  }

  /// Identifies the signed-in user to Sentry by Supabase user id only: no
  /// email, no name.
  static void setUser(String id) {
    if (!AppConfig.sentryEnabled) return;
    Sentry.configureScope((scope) => scope.setUser(SentryUser(id: id)));
  }

  /// Clears the Sentry user on sign-out.
  static void clearUser() {
    if (!AppConfig.sentryEnabled) return;
    Sentry.configureScope((scope) => scope.setUser(null));
  }

  static Map<String, SentryAttribute>? _attributes(Map<String, Object?>? data) {
    if (data == null) return null;
    return {
      for (final MapEntry<String, Object?> e in data.entries)
        e.key: SentryAttribute.string('${e.value}'),
    };
  }
}
