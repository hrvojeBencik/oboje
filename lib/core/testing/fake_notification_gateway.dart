import 'dart:async';

import 'package:injectable/injectable.dart';

import '../notifications/notification_gateway.dart';

/// One `NotificationGateway.schedule` call, recorded verbatim.
class ScheduledNotification {
  const ScheduledNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final DateTime at;
  final String payload;
}

/// One `NotificationGateway.show` call, recorded verbatim.
class ShownNotification {
  const ShownNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
    this.channelId,
    this.channelName,
  });

  final int id;
  final String title;
  final String body;
  final String payload;
  final String? channelId;
  final String? channelName;
}

/// In-memory [NotificationGateway] for [Environment.test]: records what
/// `ReminderScheduler` (`features/calendar/data/reminder_scheduler.dart`)
/// schedules instead of talking to a platform channel, and lets a test
/// simulate the user tapping one via [simulateTap]. `prod` uses
/// `LocalNotificationGateway` instead (see
/// `core/notifications/local_notification_gateway.dart`).
@LazySingleton(as: NotificationGateway, env: [Environment.test])
class FakeNotificationGateway implements NotificationGateway {
  /// One entry per [schedule] call still pending (i.e. not cleared by a
  /// later [cancelAll]), in call order. Never mutated after a
  /// [cancelAll]; that clears it instead.
  final List<ScheduledNotification> scheduled = [];

  /// One entry per [show] call, in call order.
  final List<ShownNotification> shown = [];

  /// Number of times [requestPermission] has been called.
  int requestPermissionCallCount = 0;

  /// What [requestPermission] resolves to. `true` (granted) by default.
  bool permissionGranted = true;

  final StreamController<String> _tapsController =
      StreamController<String>.broadcast();

  @override
  Future<bool> requestPermission() async {
    requestPermissionCallCount++;
    return permissionGranted;
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String payload,
  }) async {
    scheduled.add(
      ScheduledNotification(
        id: id,
        title: title,
        body: body,
        at: at,
        payload: payload,
      ),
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
    shown.add(
      ShownNotification(
        id: id,
        title: title,
        body: body,
        payload: payload,
        channelId: channelId,
        channelName: channelName,
      ),
    );
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.removeWhere((ScheduledNotification s) => s.id == id);
  }

  @override
  Future<List<int>> pendingIds() async => [for (final s in scheduled) s.id];

  @override
  Stream<String> get taps => _tapsController.stream;

  /// Simulates the user tapping a delivered notification whose payload is
  /// [payload].
  void simulateTap(String payload) => _tapsController.add(payload);
}
