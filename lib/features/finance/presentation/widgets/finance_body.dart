import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'finance_loaded_view.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/app_skeleton.dart';

/// Loading/error/loaded switch plus the "Transaction deleted" undo
/// SnackBar, matching the pattern in `ListsScreen`'s `_ListsBody`
/// (../../../lists/presentation/screens/lists_screen.dart).
class FinanceBody extends StatelessWidget {
  const FinanceBody({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return MultiBlocListener(
      listeners: [
        // Hides the SnackBar the instant a pending delete is cancelled, so
        // an already-tapped Undo doesn't linger visibly — see
        // `ListsScreen`'s identical listener for the full rationale.
        BlocListener<FinanceCubit, FinanceState>(
          listenWhen: (FinanceState previous, FinanceState current) =>
              previous is FinanceLoaded &&
              previous.pendingDelete != null &&
              (current is! FinanceLoaded || current.pendingDelete == null),
          listener: (BuildContext context, FinanceState state) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ],
      child: BlocConsumer<FinanceCubit, FinanceState>(
        listenWhen: (FinanceState previous, FinanceState current) =>
            current is FinanceLoaded &&
            current.pendingDelete != null &&
            (previous is! FinanceLoaded ||
                previous.pendingDelete?.id != current.pendingDelete?.id),
        listener: (BuildContext context, FinanceState state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: AppSnackBarContent(
                  message: l10n.transactionDeleted,
                  drain: undoSnackBarDuration(FinanceCubit.undoDelay),
                ),
                duration: undoSnackBarDuration(FinanceCubit.undoDelay),
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: context.read<FinanceCubit>().undoDelete,
                ),
              ),
            );
        },
        builder: (BuildContext context, FinanceState state) {
          return switch (state) {
            FinanceLoading() => const SliverToBoxAdapter(
              child: AppSkeletonList(),
            ),
            FinanceError() => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text(l10n.genericError)),
            ),
            FinanceLoaded() => FinanceLoadedView(state: state),
          };
        },
      ),
    );
  }
}
