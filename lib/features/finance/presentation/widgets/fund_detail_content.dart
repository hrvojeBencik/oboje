import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../bloc/fund_detail_state.dart';
import 'fund_action_buttons.dart';
import 'fund_detail_header.dart';
import 'fund_hero_card.dart';
import 'fund_history_section.dart';

/// The `FundDetailLoaded` body: [FundDetailHeader], then a scroll view of
/// [FundHeroCard], [FundActionButtons] and [FundHistorySection], matching
/// `FundDetail.dc.html`.
class FundDetailContent extends StatelessWidget {
  const FundDetailContent({
    super.key,
    required this.state,
    required this.currency,
  });

  final FundDetailLoaded state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Column(
            children: [
              FundDetailHeader(fund: state.fund),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(
                    top: AppSpacing.space4,
                    bottom: AppSpacing.space6,
                  ),
                  children: [
                    FundHeroCard(fund: state.fund, currency: currency),
                    const SizedBox(height: AppSpacing.space4),
                    FundActionButtons(fund: state.fund),
                    const SizedBox(height: AppSpacing.space6),
                    FundHistorySection(
                      history: state.history,
                      currency: currency,
                      myName: state.myName,
                      partnerName: state.partnerName,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
