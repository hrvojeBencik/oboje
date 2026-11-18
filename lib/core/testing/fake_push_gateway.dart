import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../features/push/domain/push_gateway.dart';
import '../../features/push/domain/push_message.dart';

/// In-memory [PushGateway] for [Environment.test]: tests set the OS
/// permission and token, and push messages, token refreshes and taps in
/// through the `simulate*` methods. `prod` uses `FirebasePushGateway`.
@LazySingleton(as: PushGateway, env: [Environment.test])
class FakePushGateway implements PushGateway {
  /// `granted` by default, so screens that show the notifications primer to
  /// a user who was not asked yet (`notDetermined`) stay out of the way of
  /// unrelated widget tests; push tests set the state they need.
  PushPermission permissionState = PushPermission.granted;

  /// What [requestPermission] turns [permissionState] into.
  PushPermission requestResult = PushPermission.granted;

  String? token = 'token-1';

  int requestPermissionCallCount = 0;
  int getTokenCallCount = 0;
  int deleteTokenCallCount = 0;

  final StreamController<String> _refresh =
      StreamController<String>.broadcast();
  final StreamController<PushMessage> _foreground =
      StreamController<PushMessage>.broadcast();
  final StreamController<String> _taps = StreamController<String>.broadcast();

  @override
  Future<PushPermission> permission() async => permissionState;

  @override
  Future<PushPermission> requestPermission() async {
    requestPermissionCallCount++;
    if (permissionState == PushPermission.notDetermined) {
      permissionState = requestResult;
    }
    return permissionState;
  }

  @override
  Future<String?> getToken() async {
    getTokenCallCount++;
    return permissionState == PushPermission.granted ? token : null;
  }

  @override
  Future<void> deleteToken() async {
    deleteTokenCallCount++;
    token = null;
  }

  @override
  Stream<String> get tokenRefresh => _refresh.stream;

  @override
  Stream<PushMessage> get foregroundMessages => _foreground.stream;

  @override
  Stream<String> get taps => _taps.stream;

  void simulateTokenRefresh(String next) {
    token = next;
    _refresh.add(next);
  }

  void simulateForeground(PushMessage message) => _foreground.add(message);

  void simulateTap(String link) => _taps.add(link);
}
