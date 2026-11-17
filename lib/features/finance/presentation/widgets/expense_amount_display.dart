import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/currency_catalogue.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';

/// The amount at the top of the add/edit transaction screen: very large and
/// centred, with tabular digits that roll in as they are typed
/// (`AppAmountText`) and the currency symbol in its catalogue position.
/// While nothing is typed it shows a muted zero. The whole row shrinks to
/// fit (large text sizes, many digits) instead of overflowing, and reads
/// out as one label such as "Amount, 42 Euro and 80 cents". Tapping it
/// calls [onTap] (bringing the numpad back).
class ExpenseAmountDisplay extends StatelessWidget {
  const ExpenseAmountDisplay({
    super.key,
    required this.amountInput,
    required this.currency,
    this.onTap,
  });

  final String amountInput;
  final String currency;
  final VoidCallback? onTap;

  /// Not a token: the amount here is larger than `amount-xl` (44).
  static const double fontSize = 56;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = context.textStyles.amountXl.copyWith(
      fontSize: fontSize,
      height: 1.1,
    );
    final String? typed = formatAmountInput(amountInput, currency: currency);
    return Semantics(
      label: _spokenLabel(AppLocalizations.of(context)),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: typed == null
                  ? Text(
                      formatAmountPlaceholder(currency: currency),
                      key: const Key('amountPlaceholder'),
                      maxLines: 1,
                      style: style.copyWith(color: context.colors.textMuted),
                    )
                  : AppAmountText(typed, style: style),
            ),
          ),
        ),
      ),
    );
  }

  String _spokenLabel(AppLocalizations l10n) {
    final String name = currencyByCode(currency)?.name ?? currency;
    if (amountInput.isEmpty) return l10n.amountSemanticsEmpty(name);
    final int comma = amountInput.indexOf(',');
    final String whole = comma == -1
        ? amountInput
        : amountInput.substring(0, comma);
    final int digits = currencyDigits(currency);
    final String typedFraction = comma == -1
        ? ''
        : amountInput.substring(comma + 1);
    final int fraction = int.tryParse(typedFraction.padRight(digits, '0')) ?? 0;
    final int wholeValue = int.tryParse(whole) ?? 0;
    if (fraction == 0 || digits == 0) {
      return l10n.amountSemanticsWhole(wholeValue, name);
    }
    return l10n.amountSemanticsFraction(
      wholeValue,
      name,
      fraction,
      digits == 2 ? l10n.fractionUnitCents : l10n.fractionUnitThousandths,
    );
  }
}
