import 'package:flutter/foundation.dart' show ValueListenable, ValueNotifier;
import 'package:injectable/injectable.dart';

/// Who a stored user id (`created_by`, `assigned_to`, ...) points at.
/// [former] is any id that is neither the signed-in user nor the current
/// partner, e.g. a partner whose account was deleted.
enum AuthorKind { me, partner, former }

/// The current partnership/user ids for the signed-in user, kept up to
/// date by `SessionCubit` (`set` when it emits `ready`, `clear` on
/// `signedOut`). The partnership is either shared with a partner or a solo
/// space (no partner yet, [isSolo]). Repositories that need to scope a write
/// or read to "my partnership" read this instead of threading the ids
/// through every constructor.
@lazySingleton
class CurrentPartnership {
  final ValueNotifier<String?> _partnershipId = ValueNotifier<String?>(null);
  String? _userId;
  final ValueNotifier<String?> _partnerId = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _currency = ValueNotifier<String?>(null);
  String? _user1Id;
  bool _isGuest = false;
  final ValueNotifier<DateTime?> _plusUntil = ValueNotifier<DateTime?>(null);
  final ValueNotifier<int?> _monthlyBudgetCents = ValueNotifier<int?>(null);

  /// Optional couple-level monthly spending limit in minor units (`null` when
  /// unset). Notifies when changed locally or synced from the partner.
  ValueListenable<int?> get monthlyBudgetCentsListenable => _monthlyBudgetCents;

  /// See [monthlyBudgetCentsListenable].
  int? get monthlyBudgetCents => _monthlyBudgetCents.value;

  /// Applies a monthly budget change without touching the other fields.
  void updateMonthlyBudgetCents(int? cents) =>
      _monthlyBudgetCents.value = cents;

  /// When the partnership's Oboje Plus entitlement ends (`null`: never
  /// had it). Mirrored from the server; `PlusAccess` derives from it.
  ValueListenable<DateTime?> get plusUntilListenable => _plusUntil;

  /// See [plusUntilListenable].
  DateTime? get plusUntil => _plusUntil.value;

  /// The id of the current (solo or shared) partnership, or `null` if there
  /// isn't one.
  String? get partnershipId => _partnershipId.value;

  /// Notifies when [partnershipId] changes (paired, switched, cleared).
  ValueListenable<String?> get partnershipIdListenable => _partnershipId;

  /// The signed-in user's id, or `null` if there isn't one.
  String? get userId => _userId;

  /// The partner's user id, or `null` while the space is solo or there is
  /// no partnership.
  String? get partnerId => _partnerId.value;

  /// Notifies when [partnerId] changes (a partner joined the solo space,
  /// or the partnership was left).
  ValueListenable<String?> get partnerIdListenable => _partnerId;

  /// Whether the current partnership has no partner yet. `false` without a
  /// partnership.
  bool get isSolo => _partnershipId.value != null && _partnerId.value == null;

  /// The partnership's currency code, or `null` if there isn't one.
  String? get currency => _currency.value;

  /// Notifies when [currency] changes (the partnership's currency was
  /// changed by either partner), so money screens can re-render.
  ValueListenable<String?> get currencyListenable => _currency;

  /// Applies a currency change without touching the other fields.
  void updateCurrency(String currency) => _currency.value = currency;

  /// Resolves [userId] to the signed-in user, the current partner, or
  /// [AuthorKind.former] for anything else (including `null`).
  AuthorKind authorKind(String? userId) {
    if (userId == null) return AuthorKind.former;
    if (userId == _userId) return AuthorKind.me;
    if (userId == _partnerId.value) return AuthorKind.partner;
    return AuthorKind.former;
  }

  /// Whether there is a current partnership (solo or shared).
  bool get isActive => _partnershipId.value != null;

  /// Whether the signed-in user is `user1` of the active partnership
  /// (false when there isn't one, or when [user1Id] wasn't supplied to
  /// [set]). Used to tell "me" from the partner in `paid_by`.
  bool get isUser1 => _userId != null && _userId == _user1Id;

  /// Sets every field, marking a partnership current. [partnerId] is `null`
  /// for a solo space. [user1Id] is the partnership's creator id; omit it
  /// only where `isUser1` isn't needed.
  void set({
    required String partnershipId,
    required String userId,
    required String? partnerId,
    required String currency,
    String? user1Id,
    DateTime? plusUntil,
    int? monthlyBudgetCents,
    bool isGuest = false,
  }) {
    // First, so that a listener of the fields below already sees it.
    _isGuest = isGuest;
    _partnershipId.value = partnershipId;
    _userId = userId;
    _partnerId.value = partnerId;
    _currency.value = currency;
    _user1Id = user1Id;
    _plusUntil.value = plusUntil;
    _monthlyBudgetCents.value = monthlyBudgetCents;
  }

  /// Resets every field to `null`.
  void clear() {
    _partnershipId.value = null;
    _userId = null;
    _partnerId.value = null;
    _currency.value = null;
    _user1Id = null;
    _plusUntil.value = null;
    _monthlyBudgetCents.value = null;
    // Last, for the same reason as in [set].
    _isGuest = false;
  }

  /// Whether the current space is a guest space, which lives only on this
  /// device: nothing about it may be sent to the server.
  bool get isGuest => _isGuest;

  /// [partnershipId], or throws a [StateError] if there is no active
  /// partnership.
  String requirePartnershipId() {
    final id = _partnershipId.value;
    if (id == null) {
      throw StateError('no active partnership');
    }
    return id;
  }
}
