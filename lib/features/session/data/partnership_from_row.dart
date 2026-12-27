import '../../../core/db/app_database.dart';
import '../../pairing/domain/entities/partnership.dart';

/// The mirrored [row] as a [Partnership].
///
/// Drift decodes `DateTimeColumn`s back from their stored epoch as local
/// `DateTime`s (see `PartnershipDao`/`app_database.g.dart`), whereas every
/// remote-derived [Partnership] (`RemoteJson.toPartnershipRow`,
/// `SupabasePartnershipRepository._toEntity`) carries UTC ones. `.toUtc()`
/// keeps a locally-derived [Partnership] `==`-equal to the remote-derived one
/// for the same row (same instant either way; this only normalizes
/// representation), so a later identical remote emission doesn't look like a
/// change.
Partnership partnershipFromRow(PartnershipRow row) => Partnership(
  id: row.id,
  user1Id: row.user1Id,
  user2Id: row.user2Id,
  inviteCode: row.inviteCode,
  inviteExpiresAt: row.inviteExpiresAt.toUtc(),
  status: row.status,
  currency: row.currency,
  connectedAt: row.connectedAt?.toUtc(),
  archivedAt: row.archivedAt?.toUtc(),
  monthlyBudgetCents: row.monthlyBudgetCents,
);
