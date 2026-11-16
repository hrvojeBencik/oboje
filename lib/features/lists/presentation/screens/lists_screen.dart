import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../domain/entities/shopping_list.dart';
import '../bloc/lists_cubit.dart';
import '../bloc/lists_state.dart';
import '../widgets/list_card.dart';
import '../widgets/new_list_sheet.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/app_skeleton.dart';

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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.listsTitle,
                      style: context.textStyles.title,
                    ),
                  ),
                  SizedBox(
                    width: AppSizing.tapTarget,
                    height: AppSizing.tapTarget,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.add),
                      onPressed: () => showNewListSheet(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              const Expanded(child: _ListsBody()),
            ],
          ),
        ),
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
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';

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
            ListsLoading() => const AppSkeletonList(),
            ListsError() => Center(child: Text(l10n.genericError)),
            ListsLoaded(:final lists) when lists.isEmpty => AppEmptyState(
              icon: const Icon(Icons.checklist_rounded),
              title: l10n.emptyListsTitle,
              body: l10n.emptyListsBody,
              actionLabel: l10n.emptyListsAction,
              onAction: () => showNewListSheet(context),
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

/// The populated state: a drag-to-reorder, swipe-to-delete list of
/// [ListCard]s.
class _ListsReorderable extends StatelessWidget {
  const _ListsReorderable({required this.lists, required this.currency});

  final List<ShoppingList> lists;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final ListsCubit cubit = context.read<ListsCubit>();
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      itemCount: lists.length,
      onReorderItem: cubit.reorder,
      itemBuilder: (BuildContext context, int index) {
        final ShoppingList list = lists[index];
        return Padding(
          key: ValueKey(list.id),
          padding: const EdgeInsets.only(bottom: AppSpacing.space3),
          child: Dismissible(
            key: ValueKey('dismiss-${list.id}'),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => cubit.deleteList(list.id),
            background: const _DeleteBackground(),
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
        );
      },
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.space6),
      decoration: BoxDecoration(
        color: context.colors.negativeSoft,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
      ),
      child: Icon(Icons.delete_outline, color: context.colors.negative),
    );
  }
}
