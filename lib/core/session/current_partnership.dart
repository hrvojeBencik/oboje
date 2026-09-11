import 'package:injectable/injectable.dart';

/// The active partnership/user ids for the currently signed-in user, kept
/// up to date by `SessionCubit` (`set` when it emits `ready`, `clear` on
/// `signedOut` / `needsPartner`). Repositories that need to scope a write
/// or read to "my partnership" read this instead of threading the ids
/// through every constructor.
@lazySingleton
class CurrentPartnership {
  String? _partnershipId;
  String? _userId;
  String? _partnerId;
  String? _currency;

  /// The id of the active partnership, or `null` if there isn't one.
  String? get partnershipId => _partnershipId;

  /// The signed-in user's id, or `null` if there isn't one.
  String? get userId => _userId;

  /// The partner's user id, or `null` if there isn't one.
  String? get partnerId => _partnerId;

  /// The partnership's currency code, or `null` if there isn't one.
  String? get currency => _currency;

  /// Whether a partnership is currently active.
  bool get isActive => _partnershipId != null;

  /// Sets every field, marking a partnership active.
  void set({
    required String partnershipId,
    required String userId,
    required String partnerId,
    required String currency,
  }) {
    _partnershipId = partnershipId;
    _userId = userId;
    _partnerId = partnerId;
    _currency = currency;
  }

  /// Resets every field to `null`.
  void clear() {
    _partnershipId = null;
    _userId = null;
    _partnerId = null;
    _currency = null;
  }

  /// [partnershipId], or throws a [StateError] if there is no active
  /// partnership.
  String requirePartnershipId() {
    final id = _partnershipId;
    if (id == null) {
      throw StateError('no active partnership');
    }
    return id;
  }
}
