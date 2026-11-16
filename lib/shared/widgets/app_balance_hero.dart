import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/theme.dart';
import '../../core/util/money.dart';
import 'app_amount_text.dart';
import 'app_button.dart';

/// The running balance between the partners, the hero of Home and of the
/// Money tab (BalanceHero README). One sentence naming who owes whom, the
/// amount in `amount-xl` and since when the balance has been running, on
/// the `hero` surface. [balance] is signed from the signed-in user's view:
/// positive means [partnerName] owes them, negative the reverse, zero is
/// "All square" (no Settle up button). [since] is the date of the last
/// settlement, or of the first transaction. [onSettle] opens the settle-up
/// confirmation. The amount rolls from zero when the hero first shows.
class AppBalanceHero extends StatefulWidget {
  const AppBalanceHero({
    super.key,
    required this.balance,
    required this.partnerName,
    required this.currency,
    this.since,
    this.onSettle,
  });

  final int balance;
  final String partnerName;
  final String currency;
  final DateTime? since;
  final VoidCallback? onSettle;

  @override
  State<AppBalanceHero> createState() => _AppBalanceHeroState();
}

class _AppBalanceHeroState extends State<AppBalanceHero> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final int balance = widget.balance;
    final TextStyle caption = context.textStyles.caption.copyWith(
      color: c.onHero.withValues(alpha: 0.74),
    );
    final String sentence = balance > 0
        ? l10n.balanceOwesYou(widget.partnerName)
        : balance < 0
        ? l10n.balanceYouOwe(widget.partnerName)
        : l10n.balanceAllSquare;
    final DateTime? since = widget.since;
    final String? sinceText = since == null
        ? null
        : l10n.balanceSince(
            DateFormat.MMMd(Localizations.localeOf(context).toString())
                .format(since),
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space5),
      decoration: BoxDecoration(
        color: c.hero,
        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space2,
        children: [
          _Fade(
            child: Row(
              key: ValueKey<int>(balance.sign),
              spacing: AppSpacing.space2,
              children: [
                if (balance == 0) const _SquareDisc(),
                Flexible(child: Text(sentence, style: caption)),
              ],
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AppAmountText(
              formatMoney(
                _shown ? balance.abs() : 0,
                currency: widget.currency,
              ),
              style: context.textStyles.amountXl.copyWith(color: c.onHero),
            ),
          ),
          AnimatedSize(
            // Reduce Motion: the quick fade duration, never zero.
            duration: AppMotion.reduceMotion(context)
                ? AppMotion.durationFast
                : AppMotion.durationBase,
            curve: AppMotion.easeStandard,
            alignment: Alignment.topCenter,
            child: Row(
              children: [
                Expanded(
                  child: sinceText == null
                      ? const SizedBox.shrink()
                      : Text(sinceText, style: caption),
                ),
                _Fade(
                  child: balance != 0 && widget.onSettle != null
                      ? AppButton(
                          key: const Key('balanceSettleButton'),
                          label: l10n.settleUpAction,
                          variant: AppButtonVariant.inverted,
                          size: AppButtonSize.small,
                          expand: false,
                          onPressed: widget.onSettle,
                        )
                      : const SizedBox.shrink(key: Key('balanceNoSettle')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Cross-fades between keyed children in `duration-fast` (also with Reduce
/// Motion, where a fade is the one movement left, per motion.md).
class _Fade extends StatelessWidget {
  const _Fade({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppMotion.durationFast,
    switchInCurve: AppMotion.easeStandard,
    switchOutCurve: AppMotion.easeExit,
    layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
      alignment: Alignment.centerLeft,
      children: <Widget>[...previous, ?current],
    ),
    child: child,
  );
}

/// The all-square mark: the two person colours merged into one disc with
/// a tick.
class _SquareDisc extends StatelessWidget {
  const _SquareDisc();

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Container(
      key: const Key('balanceSquareDisc'),
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [c.me, c.me, c.partner, c.partner],
          stops: const [0, 0.5, 0.5, 1],
        ),
      ),
      child: Icon(Icons.check_rounded, size: 14, color: c.onHero),
    );
  }
}
