import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../bloc/list_detail_cubit.dart';

/// Shows the "deleted — Undo" SnackBar for [cubit]'s pending delete
/// (one item, or several after "Clear ticked items"). Its duration is
/// derived from `ListDetailCubit.undoDelay` so Undo always vanishes
/// before the delete commits (see `undoSnackBarDuration`).
void showUndoDeleteSnackBar(BuildContext context, ListDetailCubit cubit) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final int count = cubit.pendingDeleteCount;
  final Duration duration = undoSnackBarDuration(ListDetailCubit.undoDelay);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: AppSnackBarContent(
          message: count > 1 ? l10n.itemsCleared(count) : l10n.itemDeleted,
          drain: duration,
        ),
        duration: duration,
        action: SnackBarAction(label: l10n.undo, onPressed: cubit.undoDelete),
      ),
    );
}
