import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart' show TransactionType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_list_tile_icon.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';
import 'category_monogram.dart';
import 'transaction_row_style.dart';
import '../../../../core/util/locale_case.dart';

/// One money movement in a day group (TransactionRow README): a 40px
/// tile tinted by who paid, a `body-lg` title (the note, falling back to
/// the category/fund name), a `caption` line ("category · paid by X",
/// "category · shared" or "Income"), and the amount right-aligned in bold
/// tabular figures with the payer's 18px avatar under it (none for joint
/// payments). Income is `positive` with a plus; expenses have no sign. A fund deposit/withdrawal shows an arrow to the fund
/// instead, muted throughout — it's a transfer, not spend. A
/// `settlement` (also a transfer, recorded by "Mark as settled") shows a
/// swap glyph instead of a monogram, with no sign on its amount. Display
/// rules live in `TransactionRowStyle` (transaction_row_style.dart) to
/// keep this file within its line budget. [hasReceipt] adds a paperclip
/// after the title.
class TransactionRow extends StatelessWidget {
  const TransactionRow({
    super.key,
    required this.transaction,
    required this.category,
    required this.fund,
    required this.currency,
    required this.myName,
    required this.partnerName,
    this.showDivider = true,
    this.hasReceipt = false,
    this.onTap,
  });

  final Transaction transaction;
  final Category? category;
  final Fund? fund;
  final String currency;
  final String? myName;
  final String? partnerName;
  final bool showDivider;

  /// Whether a receipt photo is attached: shows a small paperclip after
  /// the title.
  final bool hasReceipt;
  final VoidCallback? onTap;

  String _initial(String? name) =>
      name == null || name.isEmpty ? '?' : upperCase(name.characters.first);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final (Color tileBg, Color tileFg) = transaction.tileColors(c);
    final AppAvatarTone? payer = transaction.payerTone;
    return Column(
      children: [
        AppPressable(
          onTap: onTap == null
              ? null
              : () {
                  AppHaptics.tap();
                  onTap!();
                },
          pressedScale: 0.98,
          builder: (BuildContext context, AppPressState state) => Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: AppSpacing.space2,
            ),
            child: Row(
              children: [
                if (transaction.type == TransactionType.settlement)
                  AppListTileIcon(
                    icon: Icons.swap_horiz,
                    background: tileBg,
                    foreground: c.textMuted,
                  )
                else
                  CategoryMonogram(
                    name: transaction.monogramName(category, fund),
                    background: tileBg,
                    foreground: tileFg,
                  ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              transaction.title(l10n, category, fund),
                              style: context.textStyles.bodyLg,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (hasReceipt) ...[
                            const SizedBox(width: AppSpacing.space1),
                            Icon(
                              Icons.attach_file,
                              key: const Key('transactionReceiptIcon'),
                              size: AppSizing.iconSmall,
                              color: c.textMuted,
                              semanticLabel: l10n.hasReceipt,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        transaction.caption(
                          l10n,
                          category,
                          fund,
                          myName,
                          partnerName,
                        ),
                        style: context.textStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppTabularText(
                      formatMoney(
                        transaction.signedAmount,
                        currency: currency,
                        showSign: transaction.showSign,
                      ),
                      style: context.textStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: transaction.amountColor(c),
                      ),
                    ),
                    if (payer != null) ...[
                      const SizedBox(height: 2),
                      AppAvatar(
                        initials: _initial(
                          payer == AppAvatarTone.me ? myName : partnerName,
                        ),
                        tone: payer,
                        size: AppAvatar.sizeXs,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            indent: AppSpacing.space4,
            endIndent: AppSpacing.space4,
            color: c.line,
          ),
      ],
    );
  }
}
