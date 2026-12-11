import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../domain/entities/receipt_entry.dart';
import '../../domain/receipt_month_group.dart';
import '../bloc/receipts_cubit.dart';
import '../bloc/receipts_state.dart';
import 'receipt_month_section.dart';
import 'receipt_viewer_launcher.dart';
import 'receipts_controls_sliver.dart';
import 'receipts_empty_sliver.dart';
import 'warranties_strip.dart';

/// Builds the loaded slivers of `ReceiptsScreen`: optional warranties strip,
/// local search + filters, and either empty state or sticky month grid
/// sections.
List<Widget> buildReceiptsLoadedSlivers(
  BuildContext context, {
  required ReceiptsLoaded state,
  required ReceiptsCubit cubit,
  required TextEditingController searchController,
  required String currency,
  required ValueChanged<WarrantyEntry> onTapWarranty,
  required VoidCallback onOpenAllWarranties,
}) {
  return <Widget>[
    if (state.allWarranties.isNotEmpty)
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space2,
          AppSpacing.space4,
          AppSpacing.space4,
        ),
        sliver: SliverToBoxAdapter(
          child: WarrantiesStrip(
            expiringSoon: state.expiringSoon,
            totalCount: state.allWarranties.length,
            today: state.today,
            currency: currency,
            onTapWarranty: onTapWarranty,
            onOpenAll: onOpenAllWarranties,
          ),
        ),
      ),
    if (state.allPhotos.isNotEmpty || state.hasActiveFilters)
      ReceiptsControlsSliver(
        state: state,
        cubit: cubit,
        controller: searchController,
      ),
    if (state.groups.isEmpty)
      ReceiptsEmptySliver(
        filtered: state.allPhotos.isNotEmpty,
        onClear: () {
          searchController.clear();
          cubit.clearFilters();
        },
      )
    else
      for (final ReceiptMonthGroup group in state.groups)
        ReceiptMonthSection(
          group: group,
          currency: currency,
          fileFor: cubit.fileFor,
          onTapEntry: (ReceiptEntry entry) => unawaited(
            openReceiptViewer(
              context,
              entry: entry,
              fileFor: cubit.fileFor,
              currency: currency,
            ),
          ),
        ),
  ];
}
