import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_budget_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../scan/presentation/widgets/scan_list_review_sheet.dart';
import '../../domain/budget/list_budget.dart';
import '../../domain/entities/list_item.dart';
import '../../../../core/theme/theme.dart';
import '../bloc/list_detail_cubit.dart';
import '../bloc/list_detail_state.dart';
import 'add_item_field.dart';
import 'done_items_section.dart';
import 'item_detail_sheet.dart';
import 'list_detail_header.dart';
import 'list_items_section.dart';

/// The `ListDetailLoaded` body: [ListDetailHeader], one card surface holding
/// the reorderable unchecked items ([ListItemsSection]) then the Done
/// section ([DoneItemsSection]), and a pinned [AddItemField] floating
/// over the scroll content — matching `ListDetailSimple.dc.html` /
/// `ListDetailComplex.dc.html`. Tapping a complex item's text opens
/// `ItemDetailSheet` via [showItemDetailSheet].
class ListDetailContent extends StatelessWidget {
  const ListDetailContent({
    super.key,
    required this.state,
    required this.currency,
  });

  final ListDetailLoaded state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final ListDetailCubit cubit = context.read<ListDetailCubit>();
    final List<ListItem> unchecked = [
      for (final ListItem i in state.items)
        if (!i.isChecked) i,
    ];
    final List<ListItem> done = [
      for (final ListItem i in state.items)
        if (i.isChecked) i,
    ];
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                ListDetailHeader(
                  list: state.list,
                  currency: currency,
                  partnerName: state.partnerName,
                ),
                if (unchecked.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.space4,
                      0,
                      AppSpacing.space4,
                      AppSpacing.space3,
                    ),
                    child: AppButton(
                      key: const Key('startShoppingButton'),
                      label: AppLocalizations.of(context).startShopping,
                      icon: const Icon(Icons.shopping_cart_outlined),
                      variant: AppButtonVariant.secondary,
                      size: AppButtonSize.medium,
                      onPressed: () => context.router.push(
                        ShoppingModeRoute(listId: state.list.id),
                      ),
                    ),
                  ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 168),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            if (state.list.budgetMinor != null)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.space3,
                                  ),
                                  child: _BudgetCard(
                                    budget: state.list.budgetMinor!,
                                    items: state.items,
                                    currency: currency,
                                  ),
                                ),
                              ),
                            // The card: one surface behind the reorderable
                            // unchecked items and the Done section.
                            DecoratedSliver(
                              decoration: BoxDecoration(
                                color: context.colors.surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.radiusMd,
                                ),
                              ),
                              sliver: SliverMainAxisGroup(
                                slivers: [
                                  ListItemsSection(
                                    items: unchecked,
                                    listType: state.list.type,
                                    currency: currency,
                                    myName: state.myName,
                                    partnerName: state.partnerName,
                                    hasDone: done.isNotEmpty,
                                    onToggle: cubit.toggle,
                                    onDeleteItem: cubit.deleteItem,
                                    onReorder: cubit.reorder,
                                    onOpenDetail: (item) {
                                      AppHaptics.tap();
                                      showItemDetailSheet(context, item.id);
                                    },
                                  ),
                                  SliverToBoxAdapter(
                                    child: DoneItemsSection(
                                      items: done,
                                      listType: state.list.type,
                                      currency: currency,
                                      myName: state.myName,
                                      partnerName: state.partnerName,
                                      onToggle: cubit.toggle,
                                      onDeleteItem: cubit.deleteItem,
                                      onOpenDetail: (item) {
                                        AppHaptics.tap();
                                        showItemDetailSheet(context, item.id);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ColoredBox(
                color: context.colors.bg,
                child: AddItemField(
                  existing: [for (final ListItem i in unchecked) i.text],
                  listId: state.list.id,
                  listType: state.list.type,
                  onScan: () => unawaited(
                    showScanListFlow(
                      context,
                      listId: state.list.id,
                      listName: state.list.name,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The list's [AppBudgetBar] in a card, computed live from [items].
class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.budget,
    required this.items,
    required this.currency,
  });

  final int budget;
  final List<ListItem> items;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: AppBudgetBar(
        key: const Key('listDetailBudgetBar'),
        budget: budget,
        planned: plannedTotal(items),
        spent: spentTotal(items),
        currency: currency,
      ),
    );
  }
}
