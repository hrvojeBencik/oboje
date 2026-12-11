import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../bloc/receipts_cubit.dart';
import '../bloc/receipts_state.dart';
import 'receipts_filter_bar.dart';
import 'receipts_search_bar.dart';

/// Sliver holding the local search field and category/month filter chips.
class ReceiptsControlsSliver extends StatelessWidget {
  const ReceiptsControlsSliver({
    super.key,
    required this.state,
    required this.cubit,
    required this.controller,
  });

  final ReceiptsLoaded state;
  final ReceiptsCubit cubit;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space4,
        0,
        AppSpacing.space4,
        AppSpacing.space3,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          spacing: AppSpacing.space3,
          children: [
            ReceiptsSearchBar(
              controller: controller,
              query: state.query,
              onChanged: cubit.setQuery,
              onClear: () {
                controller.clear();
                cubit.setQuery('');
              },
            ),
            ReceiptsFilterBar(
              categories: state.categories,
              months: state.months,
              selectedCategoryId: state.selectedCategoryId,
              selectedMonth: state.selectedMonth,
              onCategorySelected: cubit.setCategoryFilter,
              onMonthSelected: cubit.setMonthFilter,
            ),
          ],
        ),
      ),
    );
  }
}
