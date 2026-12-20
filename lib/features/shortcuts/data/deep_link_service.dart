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

  StreamSubscription<Uri>? _sub;
  Future<Uri?>? _initialRead;
  Uri? _initial;

  /// The launch link is also replayed on [DeepLinkSource.links] by the
  /// platform, possibly before [DeepLinkSource.initialLink] has answered or
  /// long after (the dispatcher waits for the session). While the launch
  /// link's own dispatch is still running, one identical link on the stream
  /// is that replay; once it has finished, an identical link is a genuine
  /// new tap.
  bool _replayPending = false;

  /// True while a launch deep link is currently being dispatched, so launch
  /// overlays (e.g. What's new) never pop up on top of it.
  bool get hasPendingInitialLink => _replayPending;

  void start() {
    if (_sub != null) return;
    _sub = _source.links.listen(
      _onLink,
      onError: (Object e) => debugPrint('DeepLinkService: $e'),
    );
    _initialRead = _readInitial();
    unawaited(_dispatchInitial());
  }

  Future<Uri?> _readInitial() async {
    try {
      final Uri? uri = await _source.initialLink();
      _initial = uri;
      _replayPending = uri != null;
      return uri;
    } catch (error) {
      debugPrint('DeepLinkService: initial link failed: $error');
      return null;
    }
  }

  Future<void> _dispatchInitial() async {
    final Uri? uri = await _initialRead;
    if (uri == null) return;
    try {
      await _handle(uri);
    } finally {
      _replayPending = false;
    }
  }

  Future<void> _onLink(Uri uri) async {
    // Decide only once the launch link is known, so a replay that beats
    // `initialLink()` is still recognised.
    await _initialRead;
    if (_replayPending && uri == _initial) {
      _replayPending = false;
      return;
    }
    await _handle(uri);
  }

  Future<void> _handle(Uri uri) async {
    Analytics.deepLink(uri);
    final AppAction? action = DeepLinkParser.parse(uri);
    if (action == null) return;
    trackAppAction(action, source: 'link');
    await _dispatcher.dispatch(action);
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
