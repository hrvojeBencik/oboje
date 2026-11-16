import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../bloc/recurring_cubit.dart';
import '../bloc/recurring_state.dart';
import 'recurring_list_view.dart';
import '../../../../shared/widgets/app_snack_bar.dart';

/// Loading/error/loaded switch plus the "Rule deleted" undo SnackBar,
/// matching `FinanceBody`'s identical pattern
/// (../../../finance/presentation/widgets/finance_body.dart).
class RecurringBody extends StatelessWidget {
  const RecurringBody({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<RecurringCubit, RecurringState>(
          listenWhen: (RecurringState previous, RecurringState current) =>
              previous is RecurringLoaded &&
              previous.pendingDelete != null &&
              (current is! RecurringLoaded || current.pendingDelete == null),
          listener: (BuildContext context, RecurringState state) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ],
      child: BlocConsumer<RecurringCubit, RecurringState>(
        listenWhen: (RecurringState previous, RecurringState current) =>
            current is RecurringLoaded &&
            current.pendingDelete != null &&
            (previous is! RecurringLoaded ||
                previous.pendingDelete?.id != current.pendingDelete?.id),
        listener: (BuildContext context, RecurringState state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: AppSnackBarContent(
                  message: l10n.ruleDeleted,
                  drain: undoSnackBarDuration(RecurringCubit.undoDelay),
                ),
                duration: undoSnackBarDuration(RecurringCubit.undoDelay),
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: context.read<RecurringCubit>().undoDelete,
                ),
              ),
            );
        },
        builder: (BuildContext context, RecurringState state) {
          return switch (state) {
            RecurringLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            RecurringError() => Center(child: Text(l10n.genericError)),
            RecurringLoaded() => RecurringListView(state: state),
          };
        },
      ),
    );
  }
}
