import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';

/// What the user picked on [OnboardingScreen]. Skipping (or going back)
/// pops with `null`.
enum OnboardingChoice { shoppingList, expense, event }

/// The skippable first-run screen shown once after pairing: three large
/// cards that stagger in (`AppMotion` tokens; no movement with reduced
/// motion), and a "Skip for now" text button. Pops with the chosen
/// [OnboardingChoice]; the caller performs the action, so the stack
/// underneath (Home) is what the user lands on afterwards.
@RoutePage()
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const int _cardCount = 3;
  static const Duration _stagger = Duration(milliseconds: 80);

  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final Duration total = context.motion(
      AppMotion.durationSlow + _stagger * (_cardCount - 1),
    );
    _controller.duration = total;
    if (total == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pick(OnboardingChoice choice) {
    AppHaptics.tap();
    Navigator.of(context).maybePop(choice);
  }

  Animation<double> _curveFor(int index) {
    final double total = (AppMotion.durationSlow + _stagger * (_cardCount - 1))
        .inMilliseconds
        .toDouble();
    final double begin = (_stagger * index).inMilliseconds / total;
    final double end = begin + AppMotion.durationSlow.inMilliseconds / total;
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(
        begin,
        end.clamp(0.0, 1.0),
        curve: AppMotion.easeStandard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(IconData, String, OnboardingChoice)> cards = [
      (
        Icons.checklist_rounded,
        l10n.onboardingShoppingList,
        OnboardingChoice.shoppingList,
      ),
      (
        Icons.account_balance_wallet_outlined,
        context.isSolo ? l10n.onboardingExpenseSolo : l10n.onboardingExpense,
        OnboardingChoice.expense,
      ),
      (
        Icons.calendar_today_outlined,
        l10n.onboardingEvent,
        OnboardingChoice.event,
      ),
    ];
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.space8),
              Text(l10n.onboardingTitle, style: context.textStyles.display),
              const SizedBox(height: AppSpacing.space6),
              for (int i = 0; i < cards.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space3),
                  child: _StaggerIn(
                    animation: _curveFor(i),
                    child: _OnboardingCard(
                      icon: cards[i].$1,
                      label: cards[i].$2,
                      onTap: () => _pick(cards[i].$3),
                    ),
                  ),
                ),
              const Spacer(),
              AppButton(
                label: l10n.onboardingSkip,
                variant: AppButtonVariant.ghost,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StaggerIn extends StatelessWidget {
  const _StaggerIn({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (BuildContext context, Widget? child) => Opacity(
        opacity: animation.value,
        child: Transform.translate(
          offset: Offset(0, (1 - animation.value) * AppSpacing.space4),
          child: child,
        ),
      ),
    );
  }
}

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.space5),
        child: Row(
          children: [
            Container(
              width: AppSizing.tapTarget,
              height: AppSizing.tapTarget,
              decoration: BoxDecoration(
                color: context.colors.accentSoft,
                borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              ),
              child: Icon(icon, color: context.colors.accentText),
            ),
            const SizedBox(width: AppSpacing.space4),
            Expanded(child: Text(label, style: context.textStyles.heading)),
            Icon(Icons.chevron_right_rounded, color: context.colors.textMuted),
          ],
        ),
      ),
    );
  }
}
