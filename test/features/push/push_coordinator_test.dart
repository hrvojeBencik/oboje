import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/config/app_config.dart';
import 'package:oboje_app/features/push/data/push_registrar.dart';
import 'package:oboje_app/features/push/domain/push_message.dart';
import 'package:oboje_app/features/push/domain/push_viewing.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';

import '../shortcuts/shortcuts_fakes.dart';
import 'push_fakes.dart';

void main() {
  late PushHarness h;

  setUp(() => h = PushHarness());
  tearDown(() async => h.coordinator.stop());

  group('token registration', () {
    test(
      'registers the token once paired, with platform, locale, version',
      () async {
        h.gateway.permissionState = PushPermission.granted;
        h.coordinator.start();
        await h.settle();
        expect(h.tokens.calls, isEmpty, reason: 'nobody is signed in yet');

        h.ready();
        await h.settle();

        expect(h.tokens.calls, ['upsert:token-1']);
        final registration = h.tokens.tokens['token-1']!;
        expect(registration.platform, 'android');
        expect(registration.locale, isNotEmpty);
        expect(registration.appVersion, AppConfig.appVersion);
        expect(h.prefs.timeZone, matches(RegExp(r'^[+-]\d{2}:\d{2}$')));
      },
    );

    test('turns off the settle-up push (only a 1.0 partner can still send '
        'one, and 1.1 has no switch for it)', () async {
      h.gateway.permissionState = PushPermission.granted;
      h.coordinator.start();
      h.ready();
      await h.settle();

      expect(h.prefs.settlePushOff, isTrue);
    });

    test('reports iOS as ios', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      h.gateway.permissionState = PushPermission.granted;
      h.ready();
      await h.registrar.registerIfPermitted();
      expect(h.tokens.tokens['token-1']!.platform, 'ios');
    });

    test('sends the chosen app language', () async {
      h.gateway.permissionState = PushPermission.granted;
      await h.locale.select(const Locale('hr'));
      await h.registrar.registerIfPermitted();
      expect(h.tokens.tokens['token-1']!.locale, 'hr');
    });

    test('re-upserts when the token is refreshed', () async {
      h.gateway.permissionState = PushPermission.granted;
      h.ready();
      h.coordinator.start();
      await h.settle();

      h.gateway.simulateTokenRefresh('token-2');
      await h.settle();

      expect(h.tokens.calls, contains('upsert:token-2'));
      expect(h.tokens.tokens.keys, contains('token-2'));
    });

    test('a refresh while signed out registers nothing', () async {
      h.gateway.permissionState = PushPermission.granted;
      h.coordinator.start();
      h.gateway.simulateTokenRefresh('token-2');
      await h.settle();
      expect(h.tokens.calls, isEmpty);
    });

    test('re-registers when the app language changes', () async {
      h.gateway.permissionState = PushPermission.granted;
      h.ready();
      h.coordinator.start();
      await h.settle();

      await h.locale.select(const Locale('hr'));
      await h.settle();

      expect(h.tokens.tokens['token-1']!.locale, 'hr');
    });

    test(
      'without permission nothing is registered and nothing is asked',
      () async {
        h.gateway.permissionState = PushPermission.denied;
        h.ready();
        h.coordinator.start();
        await h.settle();
        expect(h.tokens.calls, isEmpty);
        expect(h.gateway.requestPermissionCallCount, 0);
      },
    );

    test('a failing upsert (offline) does not throw', () async {
      h.gateway.permissionState = PushPermission.granted;
      h.tokens.failWith = Exception('offline');
      await h.registrar.registerIfPermitted();
      expect(h.tokens.tokens, isEmpty);
    });

    test(
      'unregister removes the token and invalidates it on the device',
      () async {
        h.gateway.permissionState = PushPermission.granted;
        await h.registrar.registerIfPermitted();
        expect(h.tokens.tokens, isNotEmpty);

        await h.registrar.unregister();

        expect(h.tokens.tokens, isEmpty);
        expect(h.tokens.calls.last, 'delete:token-1');
        expect(h.gateway.deleteTokenCallCount, 1);
      },
    );

    test('unregister survives a server failure', () async {
      h.gateway.permissionState = PushPermission.granted;
      await h.registrar.registerIfPermitted();
      h.tokens.failWith = Exception('offline');

      await h.registrar.unregister();

      expect(h.gateway.deleteTokenCallCount, 1);
    });

    test('dropLocalToken only touches the device', () async {
      h.gateway.permissionState = PushPermission.granted;
      await h.registrar.registerIfPermitted();
      await h.registrar.dropLocalToken();
      expect(h.tokens.calls, ['upsert:token-1']);
      expect(h.gateway.deleteTokenCallCount, 1);
    });

    test('formats the UTC offset', () {
      expect(PushRegistrar.formatOffset(const Duration(hours: 2)), '+02:00');
      expect(PushRegistrar.formatOffset(Duration.zero), '+00:00');
      expect(
        PushRegistrar.formatOffset(const Duration(hours: -5, minutes: -30)),
        '-05:30',
      );
    });
  });

  group('permission primer', () {
    test('is never shown, and the OS never asked, at startup', () async {
      h.coordinator.start();
      h.ready();
      await h.settle();
      expect(h.gateway.requestPermissionCallCount, 0);
    });

    test('is offered once to a paired user who was not asked yet', () async {
      h.ready();
      expect(await h.coordinator.shouldShowPrimer(), isTrue);
      expect(await h.coordinator.shouldShowPrimer(), isFalse);
      expect(h.gateway.requestPermissionCallCount, 0);
    });

    test('is not offered before pairing', () async {
      expect(await h.coordinator.shouldShowPrimer(), isFalse);
      h.ready();
      expect(await h.coordinator.shouldShowPrimer(), isTrue);
    });

    test('is not offered when the OS was already asked', () async {
      h.ready();
      h.gateway.permissionState = PushPermission.denied;
      expect(await h.coordinator.shouldShowPrimer(), isFalse);
      h.gateway.permissionState = PushPermission.granted;
      expect(await h.coordinator.shouldShowPrimer(), isFalse);
    });

    test(
      'accepting shows the system prompt and registers the device',
      () async {
        h.ready();
        expect(await h.coordinator.acceptPrimer(), isTrue);
        expect(h.gateway.requestPermissionCallCount, 1);
        expect(h.tokens.tokens.keys, ['token-1']);
      },
    );

    test('a refused system prompt registers nothing', () async {
      h.ready();
      h.gateway.requestResult = PushPermission.denied;
      expect(await h.coordinator.acceptPrimer(), isFalse);
      expect(h.tokens.calls, isEmpty);
    });
  });

  group('foreground messages', () {
    const PushMessage message = PushMessage(
      title: 'Oboje',
      body: 'Welcome back',
      link: 'oboje://list?id=L1',
    );

    test('partner activity shows nothing', () async {
      h.coordinator.start();
      for (final String kind in ['list_add', 'expense', 'digest']) {
        h.gateway.simulateForeground(
          PushMessage(title: 'Ana', body: 'Hi', kind: kind),
        );
      }
      await h.settle();
      expect(h.ui.toasts, isEmpty);
    });

    test('show an in-app toast', () async {
      h.coordinator.start();
      h.gateway.simulateForeground(message);
      await h.settle();
      expect(h.ui.toasts, [message]);
    });

    test('are suppressed when the user is on the related screen', () async {
      h.coordinator.start();
      h.ui.viewing.add('oboje://list?id=L1');
      h.gateway.simulateForeground(message);
      await h.settle();
      expect(h.ui.toasts, isEmpty);
    });

    test('a message without a link still shows', () async {
      h.coordinator.start();
      h.gateway.simulateForeground(
        const PushMessage(title: 'Oboje', body: 'Hello'),
      );
      await h.settle();
      expect(h.ui.toasts.single.body, 'Hello');
    });
  });

  group('linkIsOnScreen', () {
    test('a list is on screen only for that list', () {
      const ScreenContext s = ScreenContext(listId: 'L1');
      expect(linkIsOnScreen('oboje://list?id=L1', s), isTrue);
      expect(linkIsOnScreen('oboje://list?id=L2', s), isFalse);
      expect(
        linkIsOnScreen('oboje://list?id=L1', const ScreenContext()),
        isFalse,
      );
    });

    test(
      'money links match the Money tab, calendar links the Calendar tab',
      () {
        const ScreenContext money = ScreenContext(tab: 2);
        const ScreenContext calendar = ScreenContext(tab: 3);
        expect(linkIsOnScreen('oboje://expenses', money), isTrue);
        expect(linkIsOnScreen('oboje://settle', money), isTrue);
        expect(linkIsOnScreen('oboje://expenses', calendar), isFalse);
        expect(linkIsOnScreen('oboje://calendar', calendar), isTrue);
        expect(linkIsOnScreen('oboje://calendar', money), isFalse);
      },
    );

    test('an event link needs that event open', () {
      expect(
        linkIsOnScreen(
          'oboje://calendar?event=E1',
          const ScreenContext(eventId: 'E1'),
        ),
        isTrue,
      );
      expect(
        linkIsOnScreen(
          'oboje://calendar?event=E1',
          const ScreenContext(tab: 3),
        ),
        isFalse,
      );
    });

    test('unknown links are never on screen', () {
      expect(
        linkIsOnScreen('https://example.com', const ScreenContext(tab: 2)),
        isFalse,
      );
    });
  });

  test('a guest registers no token and sees no primer', () async {
    h.gateway.permissionState = PushPermission.granted;
    h.coordinator.start();
    final guest = SessionState.ready(
      testUser.copyWith(isGuest: true),
      testPartnership,
    );
    h.session.set(guest);
    h.gateway.simulateTokenRefresh('token-2');
    await h.locale.select(const Locale('hr'));
    await h.settle();

    expect(h.tokens.calls, isEmpty);
    h.gateway.permissionState = PushPermission.notDetermined;
    expect(await h.coordinator.shouldShowPrimer(), isFalse);
  });
}
