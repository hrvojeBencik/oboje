import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show PartnershipStatus;

part 'partnership.freezed.dart';

/// A pairing between (at most) two users, as reduced from the `partnerships`
/// table / the `create_partnership` and `join_partnership` RPCs.
@freezed
abstract class Partnership with _$Partnership {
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
  }) = _Partnership;
}
