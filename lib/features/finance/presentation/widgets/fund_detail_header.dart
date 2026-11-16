import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/app_large_title_header.dart';
import '../../domain/entities/fund.dart';
import 'fund_detail_menu.dart';

/// The fund's large-title header (LargeTitleHeader README): a back link
/// to Money, [FundDetailMenu] on the right, then the fund name in
/// `display`.
class FundDetailHeader extends StatelessWidget {
  const FundDetailHeader({super.key, required this.fund});

  final Fund fund;

  @override
  Widget build(BuildContext context) {
    return AppLargeTitleHeader(
      title: fund.name,
      backLabel: AppLocalizations.of(context).tabFinance,
      actions: [FundDetailMenu(fund: fund)],
      titleInset: 0,
    );
  }
}
