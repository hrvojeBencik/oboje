import 'dart:async';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/haptics/app_haptics.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/router/root_navigator.dart';
import '../../../core/util/first_name.dart';
import '../../../shared/widgets/app_snack_bar.dart';
import '../../auth/domain/entities/auth_user.dart';
import '../../pairing/domain/entities/partnership.dart';

/// The small celebration when the partner joins the user's solo space: a
/// success haptic and a "{name} joined" toast, shown from outside the
/// widget tree like `PurchaseToExpenseBridge`'s snack.
@lazySingleton
class PartnerJoinedAnnouncer {
  PartnerJoinedAnnouncer(this._rootNavigator, this._db);

  final RootNavigator _rootNavigator;
  final AppDatabase _db;

  /// How long to wait for the partner's profile to reach Drift, which
  /// `SessionCubit` mirrors just after the partnership turns shared. Past
  /// it the toast does not name them. Mutable only so tests can shorten it.
  static Duration nameWait = const Duration(seconds: 4);

  /// Announces that the other member of [partnership] (not [me]) joined.
  Future<void> announce(Partnership partnership, AuthUser me) async {
    final String? partnerId = partnership.user1Id == me.id
        ? partnership.user2Id
        : partnership.user1Id;
    final String name = partnerId == null
        ? ''
        : firstName(await _partnerDisplayName(partnerId));
    final BuildContext? context = _rootNavigator.overlayContext;
    if (context == null || !context.mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    AppHaptics.success();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppSnackBarContent(
          message: name.isEmpty
              ? l10n.partnerJoinedGeneric
              : l10n.partnerJoined(name),
          confirm: true,
        ),
      ),
    );
  }

  Future<String?> _partnerDisplayName(String partnerId) async {
    try {
      final ProfileRow? row = await _db.partnershipDao
          .watchProfile(partnerId)
          .firstWhere((ProfileRow? r) => r != null && r.displayName.isNotEmpty)
          .timeout(nameWait);
      return row?.displayName;
    } on TimeoutException {
      return null;
    } on StateError {
      return null;
    }
  }
}
