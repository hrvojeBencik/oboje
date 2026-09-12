import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../bloc/list_detail_cubit.dart';
import '../bloc/list_detail_state.dart';
import '../widgets/list_detail_content.dart';

/// List detail screen matching `ListDetailSimple.dc.html` /
/// `ListDetailComplex.dc.html`. The loaded body lives in
/// `widgets/list_detail_content.dart` (which composes
/// `list_detail_header.dart`, `list_items_section.dart`,
/// `done_items_section.dart` and `add_item_field.dart`) to keep this file
/// within its line budget. Tapping a complex item's text is wired to
/// `onOpenDetail`, a no-op until Task 5 adds the item detail sheet.
///
/// If the list disappears out from under the screen (deleted by either
/// partner) the cubit emits [ListDetailMissing]; `_ListDetailBody` pops
/// back automatically instead of leaving a blank `Scaffold` on screen.
@RoutePage()
class ListDetailScreen extends StatelessWidget {
  const ListDetailScreen({super.key, required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ListDetailCubit>(
      create: (_) => getIt<ListDetailCubit>(param1: listId)..start(),
      child: const _ListDetailBody(),
    );
  }
}

/// Handles loading/missing/undo-snackbar wiring, then delegates to
/// [ListDetailContent] once loaded.
class _ListDetailBody extends StatelessWidget {
  const _ListDetailBody();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
    return MultiBlocListener(
      listeners: [
        // Pops the screen once the list itself disappears (deleted by
        // either partner). `listenWhen` only fires on the loading/loaded
        // → missing edge, so this runs at most once per disappearance.
        BlocListener<ListDetailCubit, ListDetailState>(
          listenWhen: (ListDetailState p, ListDetailState c) =>
              (p is ListDetailLoaded || p is ListDetailLoading) &&
              c is ListDetailMissing,
          listener: (BuildContext context, ListDetailState state) {
            unawaited(context.router.maybePop());
          },
        ),
        // Hides the "Item deleted" SnackBar the instant a pending delete is
        // cancelled (Undo tapped, or a new delete flushes this one first)
        // instead of leaving it visible until its own duration elapses —
        // otherwise a user who already tapped Undo sees it linger and can
        // mistake that for Undo not having worked.
        BlocListener<ListDetailCubit, ListDetailState>(
          listenWhen: (ListDetailState p, ListDetailState c) =>
              p is ListDetailLoaded &&
              p.pendingDelete != null &&
              (c is! ListDetailLoaded || c.pendingDelete == null),
          listener: (BuildContext context, ListDetailState state) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ],
      child: BlocConsumer<ListDetailCubit, ListDetailState>(
        listenWhen: (ListDetailState p, ListDetailState c) =>
            c is ListDetailLoaded &&
            c.pendingDelete != null &&
            (p is! ListDetailLoaded ||
                p.pendingDelete?.id != c.pendingDelete?.id),
        listener: (BuildContext context, ListDetailState state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.itemDeleted),
                // Must stay visibly shorter than `ListDetailCubit.undoDelay`
                // (with margin) so the SnackBar can never still be showing
                // "Undo" after the cubit's own timer has already flushed the
                // delete to the repository — see `undoSnackBarDuration`.
                duration: undoSnackBarDuration(ListDetailCubit.undoDelay),
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: context.read<ListDetailCubit>().undoDelete,
                ),
              ),
            );
        },
        builder: (BuildContext context, ListDetailState state) =>
            switch (state) {
              ListDetailLoading() => const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
              // Momentary fallback only: the listener above pops before
              // this would otherwise linger on screen.
              ListDetailMissing() => const Scaffold(body: SizedBox.shrink()),
              ListDetailLoaded() => ListDetailContent(
                state: state,
                currency: currency,
                onPurchasedWithCost: () =>
                    _showPurchasedSnackBar(context, l10n),
              ),
            },
      ),
    );
  }

  /// Shown from the screen's own, stable `context` (see
  /// `showItemDetailSheet`'s doc for why this is no longer shown from
  /// inside the sheet itself).
  ///
  /// `persist: false` is the actual fix for the SnackBar never dismissing:
  /// `SnackBar`'s constructor defaults `persist` to `action != null`
  /// (`persist = persist ?? action != null` in `snack_bar.dart`), and this
  /// SnackBar has an action ("Add expense"). With `persist` left at its
  /// default `true`, `ScaffoldMessengerState`'s own auto-dismiss `Timer`
  /// still gets scheduled (`_snackBarTimer` in `scaffold.dart`) but its
  /// callback is a no-op — `if (snackBar.persist) return;` — so the
  /// SnackBar never calls `hideCurrentSnackBar()` on its own and stays on
  /// screen until something else explicitly hides it. Nothing else did
  /// here (unlike the "Item deleted" SnackBar above, which the
  /// pendingDelete-cleared `BlocListener` explicitly hides), which is
  /// exactly the bug: reproduced on-device, the SnackBar stayed up well
  /// past its 4-second `duration`, both when the sheet was closed
  /// immediately and when it was left open past that duration first.
  /// `duration` still bounds the explicit auto-dismiss now that `persist`
  /// is `false`.
  void _showPurchasedSnackBar(BuildContext context, AppLocalizations l10n) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.purchasedSnack),
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(
          label: l10n.addExpenseComingSoon,
          textColor: AppColors.textMuted,
          onPressed: () {},
        ),
      ),
    );
  }
}
