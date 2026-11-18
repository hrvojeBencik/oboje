import 'package:twogether_app/core/l10n/locale_cubit.dart';
import 'package:twogether_app/core/prefs/hint_store.dart';
import 'package:twogether_app/core/testing/fake_device_token_repository.dart';
import 'package:twogether_app/core/testing/fake_locale_store.dart';
import 'package:twogether_app/core/testing/fake_notification_prefs_repository.dart';
import 'package:twogether_app/core/testing/fake_push_gateway.dart';
import 'package:twogether_app/features/push/data/push_coordinator.dart';
import 'package:twogether_app/features/push/data/push_registrar.dart';
import 'package:twogether_app/features/push/domain/push_message.dart';
import 'package:twogether_app/features/push/domain/push_ui.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_state.dart';

import '../shortcuts/shortcuts_fakes.dart';

/// Records toasts and answers [isViewing] from [viewing].
class RecordingPushUi implements PushUi {
  /// Links the user is "already looking at".
  final Set<String> viewing = <String>{};
  final List<PushMessage> toasts = <PushMessage>[];

  @override
  bool isViewing(String link) => viewing.contains(link);

  @override
  void showToast(PushMessage message) => toasts.add(message);
}

/// The push stack wired to fakes.
class PushHarness {
  PushHarness({SessionState? session})
    : session = FakeSessionCubit(session ?? const SessionState.signedOut()) {
    registrar = PushRegistrar(gateway, tokens, prefs, locale);
    coordinator = PushCoordinator(
      gateway,
      registrar,
      this.session,
      ui,
      locale,
      hints,
    );
  }

  final FakePushGateway gateway = FakePushGateway()
    ..permissionState = PushPermission.notDetermined;
  final FakeDeviceTokenRepository tokens = FakeDeviceTokenRepository();
  final FakeNotificationPrefsRepository prefs =
      FakeNotificationPrefsRepository();
  final LocaleCubit locale = LocaleCubit(FakeLocaleStore());
  final MemoryHintStore hints = MemoryHintStore();
  final RecordingPushUi ui = RecordingPushUi();
  final FakeSessionCubit session;
  late final PushRegistrar registrar;
  late final PushCoordinator coordinator;

  void ready() => session.set(SessionState.ready(testUser, testPartnership));

  /// Lets queued async work (futures, stream events) finish.
  Future<void> settle() => Future<void>.delayed(Duration.zero);
}
