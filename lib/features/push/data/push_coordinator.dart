import 'dart:async';
import 'dart:ui' show Locale;

import 'package:injectable/injectable.dart';

import '../../../core/l10n/locale_cubit.dart';
import '../../../core/prefs/hint_store.dart';
import '../../session/presentation/bloc/session_cubit.dart';
import '../../session/presentation/bloc/session_state.dart';
import '../domain/push_gateway.dart';
import '../domain/push_message.dart';
import '../domain/push_ui.dart';
import 'push_registrar.dart';

/// Ties push to the app: registers the device once a user is signed in and
/// paired, keeps the token and locale fresh, and shows other messages that
/// arrive while the app is open as an in-app toast, unless the user is
/// already on the screen they are about (partner activity is not shown at
/// all while the app is open). Taps on background / terminated
/// notifications are routed by `NotificationTapRouter`.
///
/// Started once from `main.dart`. Starting it asks for nothing: the
/// permission prompt only ever comes from [acceptPrimer] (the primer sheet
/// on Home) or the Settings switch.
@lazySingleton
class PushCoordinator {
  PushCoordinator(
    this._gateway,
    this._registrar,
    this._session,
    this._ui,
    this._locale,
    this._hints,
  );

  final PushGateway _gateway;
  final PushRegistrar _registrar;
  final SessionCubit _session;
  final PushUi _ui;
  final LocaleCubit _locale;
  final HintStore _hints;

  /// The [HintStore] key of the one-time primer.
  static const String primerKey = 'push_primer';

  final List<StreamSubscription<Object?>> _subs =
      <StreamSubscription<Object?>>[];

  bool get _ready => _isReady(_session.state);

  /// A guest has no account to register a device for.
  static bool _isReady(SessionState state) =>
      state is SessionReady && !state.isGuest;

  void start() {
    if (_subs.isNotEmpty) return;
    _subs
      ..add(_session.stream.listen(_onSession))
      ..add(_gateway.tokenRefresh.listen(_onTokenRefresh))
      ..add(_gateway.foregroundMessages.listen(onForeground))
      ..add(_locale.stream.listen(_onLocale));
    // Already ready (the session settled before this started).
    if (_ready) unawaited(_registrar.registerIfPermitted());
  }

  Future<void> stop() async {
    for (final StreamSubscription<Object?> sub in _subs) {
      await sub.cancel();
    }
    _subs.clear();
  }

  void _onSession(SessionState state) {
    if (_isReady(state)) unawaited(_registrar.registerIfPermitted());
  }

  void _onTokenRefresh(String token) {
    if (_ready) unawaited(_registrar.registerToken(token));
  }

  void _onLocale(Locale? _) {
    if (_ready) unawaited(_registrar.registerIfPermitted());
  }

  /// A message that arrived while the app is open. Partner activity shows
  /// nothing: lists, money and calendar are already updating live.
  void onForeground(PushMessage message) {
    if (message.isPartnerActivity) return;
    final String? link = message.link;
    if (link != null && _ui.isViewing(link)) return;
    _ui.showToast(message);
  }

  /// Whether to show the primer now: only for a paired user, only while
  /// the OS has not been asked yet, and only once ever (the question is
  /// marked as asked the moment this returns `true`).
  Future<bool> shouldShowPrimer() async {
    if (!_ready) return false;
    if (await _registrar.permission() != PushPermission.notDetermined) {
      return false;
    }
    return _hints.claim(primerKey);
  }

  /// The user said yes to the primer: shows the system prompt.
  Future<bool> acceptPrimer() => _registrar.requestAndRegister();
}
