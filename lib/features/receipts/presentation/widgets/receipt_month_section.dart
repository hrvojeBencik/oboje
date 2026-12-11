import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/util/locale_case.dart';
import '../../../attachments/domain/entities/attachment.dart';
import '../../domain/entities/receipt_entry.dart';
import '../../domain/receipt_month_group.dart';
import 'receipt_grid_tile.dart';

/// One calendar month in the receipt archive: a sticky month header followed
/// by a 3-column grid of receipt tiles. Uses `SliverMainAxisGroup` so each
/// header sticks while its month is on screen and pushes the previous one out.
class ReceiptMonthSection extends StatelessWidget {
  const ReceiptMonthSection({
    super.key,
    required this.group,
    required this.currency,
    required this.fileFor,
    required this.onTapEntry,
  });

  final ReceiptMonthGroup group;
  final String currency;
  final Future<File?> Function(Attachment attachment) fileFor;
  final ValueChanged<ReceiptEntry> onTapEntry;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;
    final String headerText = upperCase(
      DateFormat('LLLL yyyy', locale).format(group.month),
    );
    return SliverMainAxisGroup(
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _MonthStickyHeaderDelegate(
            label: headerText,
            colors: context.colors,
            style: context.textStyles.overline,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space2,
            AppSpacing.space4,
            AppSpacing.space6,
          ),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: AppSpacing.space2,
              mainAxisSpacing: AppSpacing.space3,
              childAspectRatio: 0.72,
            ),
            itemCount: group.entries.length,
            itemBuilder: (BuildContext context, int index) {
              final ReceiptEntry entry = group.entries[index];
              return ReceiptGridTile(
                entry: entry,
                fileFuture: fileFor(entry.attachment),
                currency: currency,
                onTap: () => onTapEntry(entry),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MonthStickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _MonthStickyHeaderDelegate({
    required this.label,
    required this.colors,
    required this.style,
  });

  final String label;
  final AppColorTokens colors;
  final TextStyle style;

  static const double _height = 36;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  bool shouldRebuild(covariant _MonthStickyHeaderDelegate oldDelegate) =>
      oldDelegate.label != label ||
      oldDelegate.colors != colors ||
      oldDelegate.style != style;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: _height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: colors.bg,
        border: overlapsContent
            ? Border(
                bottom: BorderSide(
                  color: colors.line,
                  width: AppSizing.hairline,
                ),
              )
            : null,
      ),
      child: Semantics(header: true, child: Text(label, style: style)),
    );
  }
}
