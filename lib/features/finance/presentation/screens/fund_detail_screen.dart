import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/session/current_partnership.dart';
import '../bloc/fund_detail_cubit.dart';
import '../bloc/fund_detail_state.dart';
import '../widgets/fund_detail_content.dart';

/// Fund detail screen matching `FundDetail.dc.html`: balance/progress
/// hero, Deposit/Withdraw, and history. If the fund disappears out from
/// under the screen (deleted by either partner) the cubit emits
/// `FundDetailMissing`; this pops back automatically instead of leaving
/// a blank `Scaffold` on screen — mirroring `ListDetailScreen`'s
/// (../../../lists/presentation/screens/list_detail_screen.dart)
/// identical handling of a deleted list.
@RoutePage()
class FundDetailScreen extends StatelessWidget {
  const FundDetailScreen({super.key, required this.fundId});

  final String fundId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FundDetailCubit>(
      create: (_) => getIt<FundDetailCubit>(param1: fundId)..start(),
      child: const _FundDetailBody(),
    );
  }
}

class _FundDetailBody extends StatelessWidget {
  const _FundDetailBody();

  @override
  Widget build(BuildContext context) {
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
    return BlocConsumer<FundDetailCubit, FundDetailState>(
      listenWhen: (FundDetailState previous, FundDetailState current) =>
          current is FundDetailMissing,
      listener: (BuildContext context, FundDetailState state) {
        unawaited(context.router.maybePop());
      },
      builder: (BuildContext context, FundDetailState state) {
        return switch (state) {
          FundDetailLoading() ||
          FundDetailMissing() => const Scaffold(body: SizedBox.shrink()),
          FundDetailLoaded() => FundDetailContent(
            state: state,
            currency: currency,
          ),
        };
      },
    );
  }
}
