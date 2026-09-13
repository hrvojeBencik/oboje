import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// 40x40 (by default) initials box for a category or fund, matching the
/// monogram tiles in `FinanceTransactions.dc.html` / `FundDetail.dc.html`
/// (e.g. "GR" for Groceries, "IT" for Italy trip). Mirrors
/// `ListCard._monogram` (../../../lists/presentation/widgets/list_card.dart)
/// so the same name always yields the same initials across the app.
class CategoryMonogram extends StatelessWidget {
  const CategoryMonogram({
    super.key,
    required this.name,
    this.size = AppSizes.avatarMd,
  });

  final String name;
  final double size;

  String get _monogram {
    final List<String> words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    if (words.length == 1) {
      final String w = words.first;
      return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Text(_monogram, style: AppTextStyles.amount(14)),
    );
  }
}
