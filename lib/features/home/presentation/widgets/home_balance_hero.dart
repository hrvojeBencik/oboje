import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/app_balance_hero.dart';
import '../../../finance/presentation/widgets/settle_up_sheet.dart';
import '../../domain/home_data.dart';
import '../bloc/home_cubit.dart';
import '../../../../core/util/first_name.dart';

/// The one hero on Home (screen 6): the running balance between the
/// partners with its Settle up action.
class HomeBalanceHero extends StatelessWidget {
  const HomeBalanceHero({super.key, required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final HomeCubit cubit = context.read<HomeCubit>();
    final String partnerName = data.partnerName.isEmpty
        ? l10n.formerPartner
        : firstName(data.partnerName);
    return AppBalanceHero(
      key: const Key('homeBalanceHero'),
      balance: data.balance.amount,
      partnerName: partnerName,
      currency: data.currency,
      since: data.balance.since,
      onSettle: () => showSettleUpSheet(
        context,
        balance: data.balance,
        myName: data.myName.isEmpty ? l10n.payerMe : firstName(data.myName),
        partnerName: partnerName,
        currency: data.currency,
        onConfirm: () => cubit.settleUp(note: l10n.settleUpNote),
      ),
    );
  }
}
