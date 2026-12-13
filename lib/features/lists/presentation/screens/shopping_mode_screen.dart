import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/review/review_prompter.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/screen_awake.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../domain/entities/list_item.dart';
import '../bloc/list_detail_cubit.dart';
import '../bloc/list_detail_state.dart';
import '../widgets/item_add_bar.dart';
import '../widgets/log_list_expense.dart';
import '../widgets/shopping_items_list.dart';
import '../widgets/undo_delete_snackbar.dart';

/// Full-screen shopping mode for one list: big rows, checked items sink to
/// an "In the cart" section, progress up top and a quick-add field at the
/// bottom. Reads the same live streams as `ListDetailScreen` (it reuses
/// [ListDetailCubit]) and keeps the screen awake while open.
@RoutePage()
class ShoppingModeScreen extends StatelessWidget {
  const ShoppingModeScreen({super.key, required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ListDetailCubit>(
      create: (_) => getIt<ListDetailCubit>(param1: listId)..start(),
      child: const _ShoppingModeBody(),
    );
  }
}

bool _isComplete(ListDetailState s) =>
    s is ListDetailLoaded &&
    s.items.isNotEmpty &&
    s.items.every((ListItem i) => i.isChecked);

class _ShoppingModeBody extends StatefulWidget {
  const _ShoppingModeBody();

  @override
  State<_ShoppingModeBody> createState() => _ShoppingModeBodyState();
}

class _ShoppingModeBodyState extends State<_ShoppingModeBody> {
  /// The last item went in the cart while this screen was open. Leaving
  /// after that is a good moment to ask for a store rating; asking while
  /// the user is still at the till is not.
  bool _finishedHere = false;

  @override
  void initState() {
    super.initState();
    unawaited(ScreenAwake.set(on: true));
  }

  @override
  void dispose() {
    unawaited(ScreenAwake.set(on: false));
    if (_finishedHere && getIt.isRegistered<ReviewPrompter>()) {
      unawaited(
        getIt<ReviewPrompter>().maybeAsk(ReviewMoment.shoppingFinished),
      );
    }
    super.dispose();
  }

  void _close() => unawaited(context.router.maybePop());

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ListDetailCubit, ListDetailState>(
          listenWhen: (ListDetailState p, ListDetailState c) =>
              (p is ListDetailLoaded || p is ListDetailLoading) &&
              c is ListDetailMissing,
          listener: (_, _) => _close(),
        ),
        // One success haptic when the last item goes in the cart (not when
        // the screen opens on an already finished list).
        BlocListener<ListDetailCubit, ListDetailState>(
          listenWhen: (ListDetailState p, ListDetailState c) =>
              p is ListDetailLoaded && !_isComplete(p) && _isComplete(c),
          listener: (_, _) {
            _finishedHere = true;
            AppHaptics.success();
          },
        ),
        // "Clear ticked items" (after logging the trip) soft-deletes
        // with Undo, same SnackBar as the list detail screen.
        BlocListener<ListDetailCubit, ListDetailState>(
          listenWhen: (ListDetailState p, ListDetailState c) =>
              c is ListDetailLoaded &&
              c.pendingDelete != null &&
              (p is! ListDetailLoaded ||
                  p.pendingDelete?.id != c.pendingDelete?.id),
          listener: (BuildContext context, _) =>
              showUndoDeleteSnackBar(context, context.read<ListDetailCubit>()),
        ),
        BlocListener<ListDetailCubit, ListDetailState>(
          listenWhen: (ListDetailState p, ListDetailState c) =>
              p is ListDetailLoaded &&
              p.pendingDelete != null &&
              (c is! ListDetailLoaded || c.pendingDelete == null),
          listener: (BuildContext context, _) =>
              ScaffoldMessenger.of(context).hideCurrentSnackBar(),
        ),
      ],
      child: BlocBuilder<ListDetailCubit, ListDetailState>(
        builder: (BuildContext context, ListDetailState state) =>
            switch (state) {
              ListDetailLoaded() => _Loaded(state: state, onClose: _close),
              _ => const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
            },
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state, required this.onClose});

  final ListDetailLoaded state;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListDetailCubit cubit = context.read<ListDetailCubit>();
    final int total = state.items.length;
    final int done = state.items.where((ListItem i) => i.isChecked).length;
    final List<String> open = <String>[
      for (final ListItem i in state.items)
        if (!i.isChecked) i.text,
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              name: state.list.name,
              done: done,
              total: total,
              onClose: onClose,
            ),
            Expanded(
              child: ShoppingItemsList(
                items: state.items,
                listType: state.list.type,
                currency: context.partnershipCurrency,
                onToggle: cubit.toggle,
              ),
            ),
            if (_isComplete(state))
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  AppSpacing.space2,
                  AppSpacing.space4,
                  AppSpacing.space3,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        key: const Key('shoppingFinishButton'),
                        label: l10n.shoppingFinish,
                        variant: AppButtonVariant.secondary,
                        haptic: false,
                        onPressed: onClose,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: AppButton(
                        key: const Key('shoppingLogExpenseButton'),
                        label: l10n.logAsExpense,
                        onPressed: () => unawaited(
                          logListAsExpense(
                            context,
                            cubit: cubit,
                            list: state.list,
                            items: state.items,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ColoredBox(
              color: context.colors.bg,
              child: ItemAddBar(
                onAdd: cubit.addItem,
                existing: open,
                listId: state.list.id,
                listType: state.list.type,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.done,
    required this.total,
    required this.onClose,
  });

  final String name;
  final int done;
  final int total;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space2,
        AppSpacing.space2,
        AppSpacing.space4,
        AppSpacing.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Semantics(
                button: true,
                label: l10n.closeLabel,
                child: GestureDetector(
                  key: const Key('shoppingCloseButton'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onClose,
                  child: SizedBox(
                    width: AppSizing.tapTarget,
                    height: AppSizing.tapTarget,
                    child: Icon(Icons.close, color: context.colors.text),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.heading,
                ),
              ),
              Text(
                l10n.shoppingProgress(done, total),
                key: const Key('shoppingProgressText'),
                style: context.textStyles.label,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.space2),
            child: AppProgressBar(value: total == 0 ? 0 : done / total),
          ),
        ],
      ),
    );
  }
}
