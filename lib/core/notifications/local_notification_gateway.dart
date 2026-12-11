import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'notification_gateway.dart';

/// Android notification channel every reminder is posted to. A single
/// channel is enough for v1 (no per-category channels).
const String _channelId = 'event_reminders';
const String _channelName = 'Event reminders';
const String _budgetsChannelId = 'budgets';
const String _budgetsChannelName = 'Budgets';

/// [NotificationGateway] backed by `flutter_local_notifications`, for
/// [Environment.prod].
///
/// Time zones: the `timezone` package needs its IANA database loaded and a
/// local location set before [tz.TZDateTime] can be built ([_ensureInitialized]
/// does both, once). This app deliberately avoids adding `flutter_timezone`
/// just to resolve the device's IANA zone name — there's no platform-channel
/// free way to get one. Instead, [DateTime.now]'s `timeZoneName` (an
/// abbreviation like "CET" or "PST") is tried against [tz.getLocation]; that
/// almost always throws, since abbreviations aren't IANA location names, so
/// in practice [tz.local] stays [tz.UTC]. That's harmless here: [schedule]
/// always builds its [tz.TZDateTime] via `TZDateTime.from(instant, tz.local)`,
/// which converts through the *absolute instant* (`DateTime.toUtc()`)
/// regardless of what [tz.local] resolves to — so the notification still
/// fires at the right moment even though its zone metadata says UTC. Only a
/// wall-clock-recurring schedule (`matchDateTimeComponents`, unused here)
/// would need a genuinely correct local zone.
@LazySingleton(as: NotificationGateway, env: [Environment.prod])
class LocalNotificationGateway implements NotificationGateway {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _timeZoneInitialized = false;

  /// The one initialisation every caller waits for: scheduling or cancelling
  /// while the plugin is still starting up would be lost.
  Future<void>? _initialization;

  /// The payload of the notification that cold-started the app, if any;
  /// consumed (set back to `null`) the first time [taps] is listened to.
  String? _pendingLaunchPayload;

  final StreamController<String> _tapsController =
      StreamController<String>.broadcast();

  Future<void> _ensureInitialized() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    _ensureTimeZone();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    // Permissions are requested lazily via [requestPermission] — the first
    // time the user actually sets a reminder — not at launch.
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onResponse,
    );

    final NotificationAppLaunchDetails? launchDetails = await _plugin
        .getNotificationAppLaunchDetails();
    final String? payload = launchDetails?.notificationResponse?.payload;
    if (launchDetails?.didNotificationLaunchApp == true &&
        payload != null &&
        payload.isNotEmpty) {
      _pendingLaunchPayload = payload;
    }
  }

  void _ensureTimeZone() {
    if (_timeZoneInitialized) return;
    _timeZoneInitialized = true;
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation(DateTime.now().timeZoneName));
    } on Object {
      // Not a valid IANA location name (the common case — see class doc):
      // leave tz.local as tz.UTC.
    }
  }

  void _onResponse(NotificationResponse response) {
    final String? payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      _tapsController.add(payload);
    }
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    final bool? iosResult = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    if (iosResult != null) return iosResult;
    final bool? androidResult = await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    if (androidResult != null) return androidResult;
    // Other platforms (or a platform this plugin doesn't gate behind a
    // runtime permission): nothing to ask for, treat as granted.
    return true;
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  }) async {
    await _ensureInitialized();
    final tz.TZDateTime scheduledDate = tz.TZDateTime.from(at, tz.local);
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription:
              'Reminders for pinned and upcoming shared events.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        );
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: details,
      // No exact-alarm permission requested (see AndroidManifest.xml), so
      // scheduling stays inexact — a few minutes of slack is fine for an
      // event reminder and needs no extra user-granted permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String payload,
    String? channelId,
    String? channelName,
  }) async {
    await _ensureInitialized();
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          channelId ?? _budgetsChannelId,
          channelName ?? _budgetsChannelName,
          channelDescription:
              'Alerts when spending approaches or reaches a category budget.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        );
    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  @override
  Future<void> cancelAll() async {
    await _ensureInitialized();
    await _plugin.cancelAll();
  }

  @override
  Future<void> cancel(int id) async {
    await _ensureInitialized();
    await _plugin.cancel(id: id);
  }

  @override
  Future<List<int>> pendingIds() async {
    await _ensureInitialized();
    final List<PendingNotificationRequest> pending = await _plugin
        .pendingNotificationRequests();
    return [for (final request in pending) request.id];
  }

  @override
  Stream<String> get taps async* {
    await _ensureInitialized();
    final String? pending = _pendingLaunchPayload;
    if (pending != null) {
      _pendingLaunchPayload = null;
      yield pending;
    }
    yield* _tapsController.stream;
  }
}
