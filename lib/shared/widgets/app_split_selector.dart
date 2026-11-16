import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/db/converters.dart' show Payer;
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/theme.dart';
import '../../core/util/money.dart';
import '../../features/finance/domain/balance.dart';
import 'app_chip.dart';

/// Who paid, from the signed-in user's view.
enum SplitPayer { me, partner, joint }

/// How an expense is split (SplitSelector README), expressed from the
/// signed-in user's view: 50 / 50, Custom (a two-colour slider in 5%
/// steps), Just me, or For the partner, with a result line in words.
/// [myShareBps] is the signed-in user's share in basis points (5000 =
/// half); the caller converts to and from the stored user1 share. A joint
/// payment never changes the balance, so it hides the options and only
/// states that. [amount] is in minor units.
class AppSplitSelector extends StatefulWidget {
  const AppSplitSelector({
    super.key,
    required this.myName,
    required this.partnerName,
    required this.amount,
    required this.currency,
    required this.paidBy,
    required this.myShareBps,
    required this.onChanged,
  });

  final String myName;
  final String partnerName;
  final int amount;
  final String currency;
  final SplitPayer paidBy;
  final int myShareBps;
  final ValueChanged<int> onChanged;

  @override
  State<AppSplitSelector> createState() => _AppSplitSelectorState();
}

class _AppSplitSelectorState extends State<AppSplitSelector> {
  late bool _custom = _isCustomValue(widget.myShareBps);

  static bool _isCustomValue(int bps) =>
      bps != evenSplitBps && bps != 0 && bps != 10000;

  @override
  void didUpdateWidget(AppSplitSelector old) {
    super.didUpdateWidget(old);
    if (_isCustomValue(widget.myShareBps)) _custom = true;
  }

  void _pick(int bps) {
    setState(() => _custom = false);
    widget.onChanged(bps);
  }

  /// What the signed-in user and the partner each bear, in minor units.
  SplitShares get _shares => splitShares(
    amount: widget.amount,
    user1ShareBps: widget.myShareBps,
    payer: widget.paidBy == SplitPayer.partner ? Payer.user2 : Payer.user1,
  );

  /// Positive: the partner owes the user; negative: the user owes them.
  int get _owed {
    if (widget.paidBy == SplitPayer.joint) return 0;
    return widget.paidBy == SplitPayer.me ? _shares.user2 : -_shares.user1;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final int bps = widget.myShareBps;
    final bool joint = widget.paidBy == SplitPayer.joint;
    final int owed = _owed;
    final String amountText = formatMoney(
      owed.abs(),
      currency: widget.currency,
    );
    final (String result, Color resultColor) = owed > 0
        ? (l10n.settleUpOwesYou(widget.partnerName, amountText), c.positive)
        : owed < 0
        ? (l10n.settleUpYouOwe(widget.partnerName, amountText), c.negative)
        : (l10n.splitNobodyOwes, c.textMuted);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space3,
        children: [
          if (!joint) ...[
            Text(l10n.splitSectionLabel, style: context.textStyles.caption),
            Wrap(
              spacing: AppSpacing.space2,
              children: [
                AppChip(
                  label: l10n.splitEven,
                  selected: !_custom && bps == evenSplitBps,
                  onTap: () => _pick(evenSplitBps),
                ),
                AppChip(
                  label: l10n.splitCustom,
                  selected: _custom,
                  onTap: () {
                    setState(() => _custom = true);
                  },
                ),
                AppChip(
                  label: l10n.splitJustMe,
                  selected: !_custom && bps == 10000,
                  onTap: () => _pick(10000),
                ),
                AppChip(
                  label: l10n.splitForPartner(widget.partnerName),
                  selected: !_custom && bps == 0,
                  onTap: () => _pick(0),
                ),
              ],
            ),
            AnimatedSize(
              duration: context.motion(AppMotion.durationBase),
              curve: AppMotion.easeStandard,
              alignment: Alignment.topCenter,
              child: _custom
                  ? _CustomSlider(
                      myName: widget.myName,
                      partnerName: widget.partnerName,
                      currency: widget.currency,
                      myShareBps: bps,
                      mine: _shares.user1,
                      theirs: _shares.user2,
                      onChanged: widget.onChanged,
                    )
                  : const SizedBox(width: double.infinity),
            ),
            Container(height: AppSizing.hairline, color: c.line),
          ],
          Row(
            children: [
              Text(l10n.splitResultLabel, style: context.textStyles.caption),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: AnimatedDefaultTextStyle(
                    duration: context.motion(AppMotion.durationFast),
                    style: context.textStyles.label.copyWith(
                      color: resultColor,
                    ),
                    child: Text(result, textAlign: TextAlign.end),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The two-colour percent slider: the signed-in user's share in `me`, the
/// partner's in `partner`, in 5% steps with a selection haptic on each.
class _CustomSlider extends StatelessWidget {
  const _CustomSlider({
    required this.myName,
    required this.partnerName,
    required this.currency,
    required this.myShareBps,
    required this.mine,
    required this.theirs,
    required this.onChanged,
  });

  final String myName;
  final String partnerName;
  final String currency;
  final int myShareBps;
  final int mine;
  final int theirs;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final int percent = myShareBps ~/ 100;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 8,
            activeTrackColor: c.me,
            inactiveTrackColor: c.partner,
            thumbColor: c.text,
            overlayColor: c.text.withValues(alpha: 0.12),
            trackShape: const RoundedRectSliderTrackShape(),
            tickMarkShape: SliderTickMarkShape.noTickMark,
          ),
          child: Semantics(
            label: l10n.splitSliderLabel,
            child: Slider(
              value: percent.toDouble(),
              max: 100,
              divisions: 20,
              onChanged: (double v) {
                final int next = v.round() * 100;
                if (next == myShareBps) return;
                HapticFeedback.selectionClick();
                onChanged(next);
              },
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _ShareLabel(
              color: c.me,
              text: l10n.splitShareLine(
                myName,
                percent,
                formatMoney(mine, currency: currency),
              ),
            ),
            _ShareLabel(
              color: c.partner,
              text: l10n.splitShareLine(
                partnerName,
                100 - percent,
                formatMoney(theirs, currency: currency),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ShareLabel extends StatelessWidget {
  const _ShareLabel({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space1,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.caption.copyWith(
                color: context.colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
