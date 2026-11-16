import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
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
          icon: Icon(Icons.chevron_left, color: context.colors.text),
        ),
        Expanded(
          child: Text(
            fund.name,
            textAlign: TextAlign.center,
            style: context.textStyles.heading,
          ),
        ),
        FundDetailMenu(fund: fund),
      ],
    );
  }
}
