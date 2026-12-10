import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/notifications/notification_tap_router.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/testing/fake_push_gateway.dart';
import 'package:oboje_app/features/checkin/domain/checkin_notification.dart';

import '../shortcuts/shortcuts_fakes.dart';

void main() {
  late FakePushGateway push;
  late FakeNotificationGateway local;
  late DispatcherHarness h;
  late NotificationTapRouter router;

  setUp(() {
    push = FakePushGateway();
    local = FakeNotificationGateway();
    h = DispatcherHarness();
    h.ready();
    router = NotificationTapRouter(local, push, h.dispatcher)..start();
  });

  tearDown(() async => router.stop());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('a tapped push opens the list in its link', () async {
    push.simulateTap('oboje://list?id=L1');
    await settle();
    expect(h.ui.calls, ['list:L1']);
  });

  test('money and calendar links open their tabs', () async {
    push.simulateTap('oboje://expenses');
    push.simulateTap('oboje://settle');
    push.simulateTap('oboje://calendar');
    await settle();
    expect(h.ui.calls, ['financeTab', 'financeTab', 'calendarTab']);
  });

  test('an event link opens the event', () async {
    push.simulateTap('oboje://calendar?event=E1');
    await settle();
    expect(h.ui.calls, ['event:E1']);
  });

  test('a link the app does not know is ignored', () async {
    push.simulateTap('oboje://nope');
    push.simulateTap('https://example.com');
    await settle();
    expect(h.ui.calls, isEmpty);
  });

  test('a tap that cold-starts the app waits for the session', () async {
    final DispatcherHarness cold = DispatcherHarness();
    final NotificationTapRouter coldRouter = NotificationTapRouter(
      local,
      push,
      cold.dispatcher,
    )..start();
    push.simulateTap('oboje://list?id=L9');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(cold.ui.calls, isEmpty);
    cold.ready();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(cold.ui.calls, ['list:L9']);
    await coldRouter.stop();
  });

  test('a local notification whose payload is a link is routed too', () async {
    local.simulateTap('oboje://list?id=L2');
    await settle();
    expect(h.ui.calls, ['list:L2']);
  });

  test('tapping an event reminder opens the event', () async {
    local.simulateTap('E7');
    await settle();
    expect(h.ui.calls, ['event:E7']);
  });

  test('tapping the weekly check-in notification opens the check-in', () async {
    final List<AnalyticsRecord> records = <AnalyticsRecord>[];
    Analytics.debugRecorder = records.add;
    addTearDown(() => Analytics.debugRecorder = null);

    local.simulateTap(checkinNotificationPayload);
    await settle();
    expect(h.ui.calls, ['checkin']);
    expect(
      records
          .singleWhere(
            (AnalyticsRecord r) => r.type == AnalyticsEvent.notificationOpened,
          )
          .props,
      <String, Object?>{'kind': 'checkin'},
    );
  });
}
