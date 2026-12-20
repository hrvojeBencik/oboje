import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';

void main() {
  test(
    'show records every call verbatim, in order, without scheduling',
    () async {
      final FakeNotificationGateway gateway = FakeNotificationGateway();

      await gateway.show(id: 1, title: 'T1', body: 'B1', payload: 'p1');
      await gateway.show(
        id: 2,
        title: 'T2',
        body: 'B2',
        payload: 'p2',
        channelId: 'chan',
        channelName: 'Channel',
      );

      expect(gateway.shown, hasLength(2));
      expect(gateway.shown[0].id, 1);
      expect(gateway.shown[0].title, 'T1');
      expect(gateway.shown[0].body, 'B1');
      expect(gateway.shown[0].payload, 'p1');
      expect(gateway.shown[0].channelId, isNull);
      expect(gateway.shown[1].channelId, 'chan');
      expect(gateway.shown[1].channelName, 'Channel');
      expect(gateway.scheduled, isEmpty);
      expect(await gateway.pendingIds(), isEmpty);
    },
  );

  test('cancelAll and cancel only touch scheduled notifications, never the '
      'shown log', () async {
    final FakeNotificationGateway gateway = FakeNotificationGateway();
    await gateway.show(id: 7, title: 't', body: 'b', payload: 'p');
    await gateway.schedule(
      id: 8,
      title: 't',
      body: 'b',
      at: DateTime(2030),
      payload: 'p',
    );
    await gateway.cancel(8);
    await gateway.cancelAll();
    expect(gateway.scheduled, isEmpty);
    expect(gateway.shown, hasLength(1));
  });

  test(
    'requestPermission counts calls and follows permissionGranted',
    () async {
      final FakeNotificationGateway gateway = FakeNotificationGateway();
      expect(await gateway.requestPermission(), isTrue);
      gateway.permissionGranted = false;
      expect(await gateway.requestPermission(), isFalse);
      expect(gateway.requestPermissionCallCount, 2);
    },
  );
}
