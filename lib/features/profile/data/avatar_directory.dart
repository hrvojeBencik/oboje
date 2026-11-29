import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/session/current_partnership.dart';
import '../../../shared/widgets/avatar_scope.dart';
import 'avatar_image_loader.dart';
import 'avatar_image_provider.dart';

/// Where the two profile photos come from: the mirrored `profiles` rows in
/// Drift for the signed-in user and the current partner. The sync already
/// keeps those rows current (a new photo on the partner's phone arrives as
/// a profile update), and they are readable offline, so this follows them
/// and nothing else.
@lazySingleton
class AvatarDirectory extends ChangeNotifier implements AvatarImages {
  AvatarDirectory(this._db, this._current, this._loader) {
    _current.partnershipIdListenable.addListener(_onSessionChanged);
    _watch();
  }

  final AppDatabase _db;
  final CurrentPartnership _current;
  final AvatarImageLoader _loader;

  StreamSubscription<ProfileRow?>? _mineSub;
  StreamSubscription<ProfileRow?>? _partnerSub;
  String? _minePath;
  String? _partnerPath;

  @override
  ImageProvider? get mine => _provider(_minePath);

  @override
  ImageProvider? get partner => _provider(_partnerPath);

  ImageProvider? _provider(String? path) =>
      path == null ? null : AvatarImageProvider(path, _loader);

  /// `CurrentPartnership.set` assigns the partnership id before the user
  /// ids, so look at the ids only once it has returned.
  void _onSessionChanged() => scheduleMicrotask(_watch);

  void _watch() {
    // Not awaited: cancelling a drift watch can hang in widget tests.
    unawaited(_mineSub?.cancel());
    unawaited(_partnerSub?.cancel());
    final String? me = _current.userId;
    final String? partner = _current.partnerId;
    _mineSub = _follow(me, _setMine);
    _partnerSub = _follow(partner, _setPartner);
  }

  /// Follows [userId]'s profile row into [onPath]; no user means no photo.
  StreamSubscription<ProfileRow?>? _follow(
    String? userId,
    void Function(String? path) onPath,
  ) {
    if (userId == null) {
      onPath(null);
      return null;
    }
    return _db.partnershipDao
        .watchProfile(userId)
        .listen((ProfileRow? row) => onPath(row?.avatarUrl));
  }

  void _setMine(String? path) {
    if (path == _minePath) return;
    _minePath = path;
    _changed();
  }

  void _setPartner(String? path) {
    if (path == _partnerPath) return;
    _partnerPath = path;
    _changed();
  }

  void _changed() {
    unawaited(_loader.retainOnly(<String>{?_minePath, ?_partnerPath}));
    notifyListeners();
  }

  @override
  void dispose() {
    _current.partnershipIdListenable.removeListener(_onSessionChanged);
    unawaited(_mineSub?.cancel());
    unawaited(_partnerSub?.cancel());
    super.dispose();
  }
}
