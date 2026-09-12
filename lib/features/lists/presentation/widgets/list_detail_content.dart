import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/list_item.dart';
import '../bloc/list_detail_cubit.dart';
import '../bloc/list_detail_state.dart';
import 'add_item_field.dart';
import 'done_items_section.dart';
import 'item_detail_sheet.dart';
import 'list_detail_header.dart';
import 'list_items_section.dart';

/// The `ListDetailLoaded` body: [ListDetailHeader], one `AppCard` holding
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
    required this.onPurchasedWithCost,
  });

  final ListDetailLoaded state;
  final String currency;

  /// Forwarded to [showItemDetailSheet]; shown by `list_detail_screen.dart`
  /// via the screen's own `ScaffoldMessenger`, not by the sheet itself.
  final VoidCallback onPurchasedWithCost;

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
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    children: [
                      AppCard(
                        child: Column(
                          children: [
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
                              onOpenDetail: (item) => showItemDetailSheet(
                                context,
                                item.id,
                                onPurchasedWithCost: onPurchasedWithCost,
                              ),
                            ),
                            DoneItemsSection(
                              items: done,
                              listType: state.list.type,
                              currency: currency,
                              myName: state.myName,
                              partnerName: state.partnerName,
                              onToggle: cubit.toggle,
                              onDeleteItem: cubit.deleteItem,
                              onOpenDetail: (item) => showItemDetailSheet(
                                context,
                                item.id,
                                onPurchasedWithCost: onPurchasedWithCost,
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
            const Align(
              alignment: Alignment.bottomCenter,
              child: AddItemField(),
            ),
          ],
        ),
      ),
    );
  }
}
