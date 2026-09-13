import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/fund.dart';
import 'fund_detail_menu.dart';

/// Back chevron, centered fund name, and [FundDetailMenu], matching
/// `FundDetail.dc.html`.
class FundDetailHeader extends StatelessWidget {
  const FundDetailHeader({super.key, required this.fund});

  final Fund fund;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => context.router.maybePop(),
          icon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
        ),
        Expanded(
          child: Text(
            fund.name,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading,
          ),
        ),
        FundDetailMenu(fund: fund),
      ],
    );
  }
}
