import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_amount_numpad.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_text_field.dart';
import 'amount_display.dart';
import 'finance_icon_picker.dart';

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
  final bool canSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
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
        FinanceIconPicker(selected: icon, onChanged: onIconChanged),
        Text(l10n.fundTarget, style: context.textStyles.label),
        AmountDisplay(amountInput: amountInput, currency: currency),
        AppAmountNumpad(onKey: onAmountKey),
        AppChip(
          icon: const Icon(
            Icons.calendar_today_outlined,
            size: AppSizing.iconSmall,
          ),
          label: deadline == null
              ? l10n.fundDeadlineLabel
              : DateFormat('d MMM yyyy').format(deadline!),
          onTap: onPickDeadline,
        ),
        AppButton(
          label: l10n.save,
          onPressed: canSave ? onSave : null,
          haptic: false,
        ),
      ],
    );
  }
}
