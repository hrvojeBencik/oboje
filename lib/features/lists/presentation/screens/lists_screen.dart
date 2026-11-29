import '../../../../core/session/currency_scope.dart';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_large_title_scroll_view.dart';
import '../../domain/entities/shopping_list.dart';
import '../bloc/lists_cubit.dart';
import '../bloc/lists_state.dart';
import '../widgets/list_card.dart';
import '../widgets/new_list_sheet.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/app_skeleton.dart';
import '../../../../shared/widgets/app_swipe_to_delete.dart';

/// Lists tab: a header with a "New list" action, the shared lists as
/// reorderable, swipe-to-delete cards, or an empty state. Matches
/// `Lists.dc.html` / `EmptyLists.dc.html`.
@RoutePage()
class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ListsCubit>(
      create: (_) => getIt<ListsCubit>()..start(),
      child: const _ListsScaffold(),
    );
  }
}

/// The screen's `Scaffold`, kept as a descendant of the `BlocProvider`
/// above so its own `context` (used by the header's "+" action) can read
/// [ListsCubit].
class _ListsScaffold extends StatelessWidget {
  const _ListsScaffold();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppLargeTitleScrollView(
        title: l10n.listsTitle,
        actions: [
          SizedBox(
            width: AppSizing.tapTarget,
            height: AppSizing.tapTarget,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.add),
              onPressed: () {
                AppHaptics.tap();
                showNewListSheet(context);
              },
            ),
          ),
        ],
        slivers: const [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space4,
            ),
            sliver: _ListsBody(),
          ),
        ],
      ),
    );
  }
}

/// Loads the active partnership's currency once and renders the loading,
/// error, empty and loaded states, showing an undo SnackBar whenever a
/// new delete becomes pending.
class _ListsBody extends StatelessWidget {
  const _ListsBody();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = context.partnershipCurrency;

    return MultiBlocListener(
      listeners: [
        // Hides the "List deleted" SnackBar the instant a pending delete is
        // cancelled (Undo tapped, or a new delete flushes this one first)
        // instead of leaving it visible until its own duration elapses —
        // otherwise a user who already tapped Undo sees it linger and can
        // mistake that for Undo not having worked.
        BlocListener<ListsCubit, ListsState>(
          listenWhen: (ListsState previous, ListsState current) =>
              previous is ListsLoaded &&
              previous.pendingDelete != null &&
              (current is! ListsLoaded || current.pendingDelete == null),
          listener: (BuildContext context, ListsState state) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ],
      child: BlocConsumer<ListsCubit, ListsState>(
        listenWhen: (ListsState previous, ListsState current) =>
            current is ListsLoaded &&
            current.pendingDelete != null &&
            (previous is! ListsLoaded ||
                previous.pendingDelete?.id != current.pendingDelete?.id),
        listener: (BuildContext context, ListsState state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: AppSnackBarContent(
                  message: l10n.listDeleted,
                  drain: undoSnackBarDuration(ListsCubit.undoDelay),
                ),
                // See `undoSnackBarDuration`: must stay visibly shorter than
                // `ListsCubit.undoDelay` (with margin) so the SnackBar can
                // never still be showing "Undo" after the cubit's own timer
                // has already flushed the delete to the repository.
                duration: undoSnackBarDuration(ListsCubit.undoDelay),
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: context.read<ListsCubit>().undoDelete,
                ),
              ),
            );
        },
        builder: (BuildContext context, ListsState state) {
          return switch (state) {
            ListsLoading() => const SliverToBoxAdapter(
              child: AppSkeletonList(),
            ),
            ListsError() => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text(l10n.genericError)),
            ),
            ListsLoaded(:final lists) when lists.isEmpty => SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyState(
                title: l10n.emptyListsTitle,
                body: context.isSolo
                    ? l10n.emptyListsBodySolo
                    : l10n.emptyListsBody,
                actionLabel: l10n.emptyListsAction,
                onAction: () => showNewListSheet(context),
              ),
            ),
            ListsLoaded(:final lists) => _ListsReorderable(
              lists: lists,
              currency: currency,
            ),
          };
        },
      ),
    );
  }
}

/// The populated state: a long-press-to-reorder, swipe-to-delete list of
/// [ListCard]s, as a sliver of the screen's one scroll view, so the drag,
/// its auto-scroll and the collapsing title all share one scroll position.
class _ListsReorderable extends StatelessWidget {
  const _ListsReorderable({required this.lists, required this.currency});

  final List<ShoppingList> lists;
  final String currency;

  /// The default proxy has no `Material` (the card's ink needs one) and a
  /// plain lift. This keeps the card as it is (text style carried over
  /// from the list), with the card's own radius, a slight scale and the
  /// sheet shadow behind it, leaving out the gap under the card.
  Widget _proxy(
    BuildContext context,
    Widget child,
    int index,
    Animation<double> animation,
  ) {
    final TextStyle ambient = DefaultTextStyle.of(context).style;
    final AppColorTokens colors = context.colors;
    return AnimatedBuilder(
      animation: animation,
      child: Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(style: ambient, child: child),
      ),
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOut.transform(animation.value);
        return Transform.scale(
          scale: 1 + 0.02 * t,
          child: Stack(
            key: const Key('reorderProxy'),
            children: [
              Positioned.fill(
                bottom: _cardGap,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                    boxShadow: t > 0 ? colors.shadowSheet : null,
                  ),
                ),
              ),
              child!,
            ],
          ),
        );
      },
    );
  }

  static const double _cardGap = AppSpacing.space3;

  @override
  Widget build(BuildContext context) {
    final ListsCubit cubit = context.read<ListsCubit>();
    return SliverReorderableList(
      itemCount: lists.length,
      onReorderItem: cubit.reorder,
      proxyDecorator: (Widget child, int index, Animation<double> animation) =>
          _proxy(context, child, index, animation),
      itemBuilder: (BuildContext context, int index) {
        final ShoppingList list = lists[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(list.id),
          index: index,
          child: Padding(
            padding: const EdgeInsets.only(bottom: _cardGap),
            child: AppSwipeToDelete(
              key: ValueKey('dismiss-${list.id}'),
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
              peekKey: index == 0 ? 'swipe:lists' : null,
              onDismissed: () => cubit.deleteList(list.id),
              child: ListCard(
                list: list,
                currency: currency,
                dragHandle: ReorderableDragStartListener(
                  index: index,
                  child: Icon(
                    Icons.drag_indicator,
                    color: context.colors.line,
                    size: AppSizing.iconSmall,
                  ),
                ),
                onTap: () =>
                    context.router.push(ListDetailRoute(listId: list.id)),
              ),
            ),
          ),
        );
      },
    );
  }
}
