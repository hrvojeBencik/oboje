import '../../../../core/session/currency_scope.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_text_field.dart';
import 'amount_display.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import 'fund_emoji.dart';

/// The stateless field layout for `FundFormSheet` (fund_form_sheet.dart),
/// split out to keep that file within its line budget: name, icon
/// picker, target amount (display + numpad), deadline chip and Save.
class FundFormFields extends StatelessWidget {
  const FundFormFields({
    super.key,
    required this.nameController,
    required this.isNewFund,
    required this.icon,
    required this.onIconChanged,
    required this.amountInput,
    required this.onAmountKey,
    required this.deadline,
    required this.onPickDeadline,
    required this.onClearGoal,
    this.goalLocked = false,
    this.onLockedGoalTap,
    required this.canSave,
    required this.onSave,
  });

  final TextEditingController nameController;
  final bool isNewFund;
  final String icon;
  final ValueChanged<String> onIconChanged;
  final String amountInput;
  final ValueChanged<String> onAmountKey;
  final DateTime? deadline;
  final VoidCallback onPickDeadline;
  final VoidCallback onClearGoal;

  /// True when this fund cannot get a goal on the free tier: the goal
  /// rows become a Plus entry point that opens the paywall.
  final bool goalLocked;
  final VoidCallback? onLockedGoalTap;
  final bool canSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = context.partnershipCurrency;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space4,
      children: [
        AppTextField(
          controller: nameController,
          hint: l10n.fundName,
          autofocus: isNewFund,
        ),
        Text(l10n.fundIconTitle, style: context.textStyles.label),
        FundEmojiPicker(selected: icon, onChanged: onIconChanged),
        if (goalLocked)
          GestureDetector(
            key: const Key('fundGoalLocked'),
            behavior: HitTestBehavior.opaque,
            onTap: onLockedGoalTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizing.tapTarget),
              child: Row(
                spacing: AppSpacing.space2,
                children: [
                  Text(l10n.fundGoalTitle, style: context.textStyles.label),
                  const PlusBadge(),
                  Expanded(
                    child: Text(
                      l10n.plusGoalLockedHint,
                      textAlign: TextAlign.end,
                      style: context.textStyles.caption,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Row(
            spacing: AppSpacing.space2,
            children: [
              Text(l10n.fundGoalTitle, style: context.textStyles.label),
              Text(l10n.fundGoalOptional, style: context.textStyles.caption),
            ],
          ),
          AmountDisplay(amountInput: amountInput, currency: currency),
          AppAmountNumpad(onKey: onAmountKey),
          Row(
            spacing: AppSpacing.space2,
            children: [
              AppChip(
                key: const Key('fundByChip'),
                icon: const Icon(
                  Icons.calendar_today_outlined,
                  size: AppSizing.iconSmall,
                ),
                label: deadline == null
                    ? l10n.fundByTitle
                    : '${l10n.fundByTitle} '
                          '${DateFormat('d MMM yyyy').format(deadline!)}',
                onTap: onPickDeadline,
              ),
              if (amountInput.isNotEmpty || deadline != null)
                AppChip(
                  key: const Key('fundClearGoal'),
                  label: l10n.fundClear,
                  onTap: onClearGoal,
                ),
            ],
          ),
        ],
        AppButton(
          label: l10n.save,
          onPressed: canSave ? onSave : null,
          haptic: false,
        ),
      ],
    );
  }
}
