import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../bloc/pairing_cubit.dart';
import '../widgets/currency_picker_row.dart';

/// The initial `PairingState.choose` screen: pick a currency, then either
/// generate a code for it or enter a partner's code instead. There is no
/// dedicated mockup for this step; it reuses the design system's card and
/// currency-row components.
class PairingChooseView extends StatefulWidget {
  const PairingChooseView({super.key});

  @override
  State<PairingChooseView> createState() => _PairingChooseViewState();
}

class _PairingChooseViewState extends State<PairingChooseView> {
  String _currency = pairingCurrencies.first;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // `context.watch` (rather than `context.read`) so this rebuilds once
    // `PairingCubit`'s one-shot archived-partnership check resolves,
    // regardless of whether the parent `BlocBuilder` happens to hand this
    // widget a new instance.
    final PairingCubit cubit = context.watch<PairingCubit>();
    return ListView(
      children: [
        if (cubit.hasArchived) ...[
          Text(l10n.archivedPartnershipNote, style: AppTextStyles.caption),
          const SizedBox(height: AppSizes.s16),
        ],
        CurrencyPickerRow(
          currency: _currency,
          enabled: true,
          onChanged: (String c) => setState(() => _currency = c),
        ),
        const SizedBox(height: AppSizes.s16),
        _ChooseCard(
          icon: Icons.qr_code_2_outlined,
          title: l10n.pairingChooseGenerateTitle,
          body: l10n.pairingChooseGenerateBody,
          onTap: () => cubit.startGenerate(_currency),
        ),
        const SizedBox(height: AppSizes.s16),
        _ChooseCard(
          icon: Icons.keyboard_outlined,
          title: l10n.pairingChooseEnterTitle,
          body: l10n.pairingChooseEnterBody,
          onTap: cubit.startEnter,
        ),
      ],
    );
  }
}

class _ChooseCard extends StatelessWidget {
  const _ChooseCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.finance),
          const SizedBox(width: AppSizes.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.heading),
                const SizedBox(height: AppSizes.s4),
                Text(body, style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
