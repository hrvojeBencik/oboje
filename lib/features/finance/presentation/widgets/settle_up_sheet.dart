import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/balance.dart';

/// Opens the one-step settle-up confirmation (screen 18): who pays whom,
/// the amount, how it builds up month by month, and a button that records
/// a single settlement for the full running [balance] via [onConfirm]
/// (a use case call, `SettleUpUseCase`). Used from Home and from the
/// Money tab, which each supply their own [onConfirm].
Future<void> showSettleUpSheet(
  BuildContext context, {
  required RunningBalance balance,
  required String myName,
  required String partnerName,
  required String currency,
  required Future<void> Function() onConfirm,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.settleUpAction,
    child: SettleUpSheetBody(
      balance: balance,
      myName: myName,
      partnerName: partnerName,
      currency: currency,
      onConfirm: () async {
        unawaited(HapticFeedback.mediumImpact());
        await onConfirm();
      },
    ),
  );
}

/// The content of the settle-up sheet. Disabled ("All square") when the
/// balance is zero.
class SettleUpSheetBody extends StatelessWidget {
  const SettleUpSheetBody({
    super.key,
    required this.balance,
    required this.myName,
    required this.partnerName,
    required this.currency,
    required this.onConfirm,
  });

  final RunningBalance balance;
  final String myName;
  final String partnerName;
  final String currency;
  final Future<void> Function() onConfirm;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int amount = balance.amount;
    final bool partnerPays = amount > 0;
    final String amountText = formatMoney(amount.abs(), currency: currency);
    final String from = partnerPays ? partnerName : myName;
    final String to = partnerPays ? myName : partnerName;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space4,
      children: [
        if (amount != 0) ...[
          Row(
            spacing: AppSpacing.space3,
            children: [
              _Initial(
                name: from,
                tone: partnerPays ? AppAvatarTone.partner : AppAvatarTone.me,
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: context.colors.textMuted,
              ),
              _Initial(
                name: to,
                tone: partnerPays ? AppAvatarTone.me : AppAvatarTone.partner,
              ),
              const Spacer(),
              AppAmountText(amountText),
            ],
          ),
          Text(
            l10n.settleUpExplain(amountText, from, to),
            style: context.textStyles.caption,
          ),
          _Breakdown(balance: balance, currency: currency),
        ] else
          Text(l10n.balanceAllSquare, style: context.textStyles.body),
        AppButton(
          label: partnerPays
              ? l10n.settleRecordFrom(amountText, partnerName)
              : l10n.settleRecordTo(amountText, partnerName),
          variant: AppButtonVariant.finance,
          onPressed: amount == 0
              ? null
              : () {
                  unawaited(onConfirm());
                  Navigator.of(context).pop();
                },
        ),
      ],
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name, required this.tone});

  final String name;
  final AppAvatarTone tone;

  @override
  Widget build(BuildContext context) => AppAvatar(
    initials: name.isEmpty ? '?' : name.characters.first.toUpperCase(),
    tone: tone,
    size: AppSizing.avatarLarge,
  );
}

/// "Balance by month": one row per month contributing to the open
/// balance (plus "Earlier" for anything dated before the last settlement),
/// then the running total.
class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.balance, required this.currency});

  final RunningBalance balance;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String locale = Localizations.localeOf(context).toString();
    final DateFormat month = DateFormat.yMMMM(locale);
    final List<(String, int)> rows = [
      if (balance.carriedOver != 0)
        (l10n.settleBreakdownEarlier, balance.carriedOver),
      for (final MonthBalance m in balance.months)
        (month.format(m.month), m.amount),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space2,
        children: [
          for (final (String, int) row in rows)
            _Line(label: row.$1, amount: row.$2, currency: currency),
          Container(height: AppSizing.hairline, color: c.line),
          _Line(
            label: l10n.settleBreakdownTotal,
            amount: balance.amount,
            currency: currency,
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.amount,
    required this.currency,
    this.bold = false,
  });

  final String label;
  final int amount;
  final String currency;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final TextStyle base = context.textStyles.body.copyWith(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: base)),
        AppTabularText(
          formatMoney(amount.abs(), currency: currency),
          style: base.copyWith(color: amount > 0 ? c.positive : c.negative),
        ),
      ],
    );
  }
}
