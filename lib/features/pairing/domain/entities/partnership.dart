import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show PartnershipStatus;

part 'partnership.freezed.dart';

/// A pairing between (at most) two users, as reduced from the `partnerships`
/// table / the `create_partnership` and `join_partnership` RPCs.
///
/// A `pending` partnership is a solo space: fully usable by its one member
/// until a partner joins it with [inviteCode].
@freezed
abstract class Partnership with _$Partnership {
  const Partnership._();

  const factory Partnership({
    required String id,
    required String user1Id,
    String? user2Id,
    required String inviteCode,
    required DateTime inviteExpiresAt,
    required PartnershipStatus status,
    required String currency,
    DateTime? connectedAt,
    DateTime? archivedAt,
    DateTime? plusUntil,
    int? monthlyBudgetCents,
  }) = _Partnership;

  /// Whether this is a space for one person: no partner has joined yet.
  bool get isSolo => status == PartnershipStatus.pending && user2Id == null;
}
