import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';

/// Large (44px Sora) live-formatted amount matching `AddExpense.dc.html`,
/// with a static caret bar suggesting active text entry. Shows an em-dash
/// while [amountInput] doesn't parse to a valid amount yet (e.g. empty).
class AmountDisplay extends StatelessWidget {
  const AmountDisplay({
    super.key,
    required this.amountInput,
    required this.currency,
  });

  final String amountInput;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final int? minor = parseMoney(amountInput);
    return Center(
      // `FittedBox` (not a bare `Row`): a large seeded/typed amount (e.g.
      // withdrawing several hundred at 44px Sora) can be wider than the
      // sheet, and unlike ellipsis-truncating a label, silently clipping
      // digits off a money amount would misrepresent it — shrinking the
      // whole row to fit keeps every digit visible instead.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              minor == null ? '—' : formatMoney(minor, currency: currency),
              style: AppTextStyles.amount(44),
            ),
            const SizedBox(width: 4),
            Container(width: 2, height: 36, color: AppColors.accent),
          ],
        ),
      ),
    );
  }
}
