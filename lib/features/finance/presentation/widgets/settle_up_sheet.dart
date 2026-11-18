import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/balance.dart';
import 'settle_up_success_mark.dart';
import '../../../../core/util/locale_case.dart';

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
      onConfirm: onConfirm,
    ),
  );
}

/// The content of the settle-up sheet. Disabled ("All square") when the
/// balance is zero.
///
/// Confirming starts [onConfirm] (the write) straight away and never
/// waits for the animation. If the write succeeds, the sheet plays the
/// settle-up moment (motion.md): the amount rolls down to zero, the two
/// person colours slide together into one disc, a tick draws in
/// `positive`, a light haptic fires, and the sheet dismisses itself;
/// about 740ms in all. With Reduce Motion there is no roll and no draw:
/// the settled state simply cross-fades in. If the write throws, the
/// sheet stays open with the generic error and the button back, and no
/// success animation plays.
class SettleUpSheetBody extends StatefulWidget {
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

  /// Time from the success state to the sheet dismissing: the merge and
  /// roll (`duration-slow`), the tick (`duration-base`) and a short hold
  /// (`duration-fast`).
  static const Duration successDuration = Duration(milliseconds: 740);

  @override
  State<SettleUpSheetBody> createState() => _SettleUpSheetBodyState();
}

enum _Phase { idle, saving, success }

class _SettleUpSheetBodyState extends State<SettleUpSheetBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final Animation<double> _merge = CurvedAnimation(
    parent: _controller,
    curve: Interval(0, _mergeEnd, curve: AppMotion.easeStandard),
  );
  late final Animation<double> _check = CurvedAnimation(
    parent: _controller,
    curve: Interval(_mergeEnd, _checkEnd, curve: AppMotion.easeStandard),
  );

  static final double _total = SettleUpSheetBody.successDuration.inMilliseconds
      .toDouble();
  static final double _mergeEnd =
      AppMotion.durationSlow.inMilliseconds / _total;
  static final double _checkEnd =
      (AppMotion.durationSlow + AppMotion.durationBase).inMilliseconds / _total;

  _Phase _phase = _Phase.idle;
  bool _failed = false;
  bool _reduce = false;
  bool _ticked = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_phase != _Phase.idle) return;
    setState(() {
      _phase = _Phase.saving;
      _failed = false;
    });
    try {
      await widget.onConfirm();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.idle;
        _failed = true;
      });
      AppHaptics.error();
      return;
    }
    if (!mounted) return;
    await _playSuccess();
  }

  Future<void> _playSuccess() async {
    _reduce = AppMotion.reduceMotion(context);
    setState(() => _phase = _Phase.success);
    if (_reduce) {
      // Cross-fade only; hold the settled state for a beat, then dismiss.
      _tick();
      _controller.duration = AppMotion.durationFast + AppMotion.durationBase;
    } else {
      _controller.duration = SettleUpSheetBody.successDuration;
      _controller.addListener(() {
        if (_controller.value >= _mergeEnd) _tick();
      });
    }
    await _controller.forward().orCancel.catchError((_) {});
    if (mounted) unawaited(Navigator.of(context).maybePop());
  }

  void _tick() {
    if (_ticked) return;
    _ticked = true;
    AppHaptics.success();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RunningBalance balance = widget.balance;
    final String partnerName = widget.partnerName;
    final int amount = balance.amount;
    final bool partnerPays = amount > 0;
    final String amountText = formatMoney(
      amount.abs(),
      currency: widget.currency,
    );
    final String from = partnerPays ? partnerName : widget.myName;
    final String to = partnerPays ? widget.myName : partnerName;
    final bool success = _phase == _Phase.success;
    final bool busy = _phase != _Phase.idle;
    final String shownAmount = success
        ? formatMoney(0, currency: widget.currency)
        : amountText;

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
              AppAmountText(shownAmount),
            ],
          ),
          Text(
            l10n.settleUpExplain(amountText, from, to),
            style: context.textStyles.caption,
          ),
          _Breakdown(balance: balance, currency: widget.currency),
        ] else
          Text(l10n.balanceAllSquare, style: context.textStyles.body),
        if (_failed)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.genericError,
              key: const Key('settleUpError'),
              style: context.textStyles.caption.copyWith(
                color: context.colors.negative,
              ),
            ),
          ),
        AnimatedSwitcher(
          duration: AppMotion.durationFast,
          switchInCurve: AppMotion.easeStandard,
          switchOutCurve: AppMotion.easeExit,
          child: success
              ? SettleUpSuccessMark(
                  key: const Key('settleUpSuccess'),
                  merge: _reduce ? kAlwaysCompleteAnimation : _merge,
                  check: _reduce ? kAlwaysCompleteAnimation : _check,
                )
              : AppButton(
                  key: const Key('settleUpConfirm'),
                  label: partnerPays
                      ? l10n.settleRecordFrom(amountText, partnerName)
                      : l10n.settleRecordTo(amountText, partnerName),
                  variant: AppButtonVariant.finance,
                  loading: _phase == _Phase.saving,
                  // The success haptic is the one haptic for this action.
                  haptic: false,
                  onPressed: amount == 0 || busy ? null : _confirm,
                ),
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
    initials: name.isEmpty ? '?' : upperCase(name.characters.first),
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
