import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:injectable/injectable.dart';

import '../domain/app_action.dart';
import '../domain/app_action_dispatcher.dart';
import '../domain/deep_link_parser.dart';
import '../../../core/analytics/analytics.dart';
import '../domain/app_action_analytics.dart';

/// Where incoming links come from, behind an interface for tests.
abstract class DeepLinkSource {
  /// The link that launched the app, if any.
  Future<Uri?> initialLink();

  /// Links that arrive while the app is running.
  Stream<Uri> get links;
}

/// `app_links` is already in the dependency tree via `supabase_flutter`,
/// which uses it for the auth callback; this is a second, independent
/// listener on the same plugin, so Supabase's own handling is unchanged.
@LazySingleton(as: DeepLinkSource)
class AppLinksDeepLinkSource implements DeepLinkSource {
  final AppLinks _appLinks = AppLinks();

  @override
  Future<Uri?> initialLink() => _appLinks.getInitialLink();

  @override
  Stream<Uri> get links => _appLinks.uriLinkStream;
}

/// Routes `oboje://` links to [AppActionDispatcher] (see [DeepLinkParser]
/// for the paths). Links it does not know, in particular the auth callback
/// `oboje://login-callback/`, are ignored here and left to Supabase.
///
/// Started once from `main.dart`, before `runApp`.
@lazySingleton
class DeepLinkService {
  DeepLinkService(this._source, this._dispatcher);

  final DeepLinkSource _source;
  final AppActionDispatcher _dispatcher;

  /// The launch link can also be replayed on [DeepLinkSource.links] by the
  /// platform; an identical link arriving this soon after it is the replay.
  static const Duration replayWindow = Duration(seconds: 2);

  StreamSubscription<Uri>? _sub;
  Uri? _initial;
  DateTime? _initialHandledAt;

  void start() {
    if (_sub != null) return;
    _sub = _source.links.listen(
      _onLink,
      onError: (Object e) => debugPrint('DeepLinkService: $e'),
    );
    unawaited(_handleInitial());
  }

  Future<void> _handleInitial() async {
    try {
      final Uri? uri = await _source.initialLink();
      if (uri == null) return;
      _initial = uri;
      _initialHandledAt = DateTime.now();
      _handle(uri);
    } catch (error) {
      debugPrint('DeepLinkService: initial link failed: $error');
    }
  }

  void _onLink(Uri uri) {
    final DateTime? at = _initialHandledAt;
    if (at != null &&
        uri == _initial &&
        DateTime.now().difference(at) < replayWindow) {
      _initialHandledAt = null;
      return;
    }
    _handle(uri);
  }

  void _handle(Uri uri) {
    Analytics.deepLink(uri);
    final AppAction? action = DeepLinkParser.parse(uri);
    if (action == null) return;
    trackAppAction(action, source: 'link');
    unawaited(_dispatcher.dispatch(action));
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
