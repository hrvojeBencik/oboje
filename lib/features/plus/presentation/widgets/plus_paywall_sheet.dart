import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/links/link_opener.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/plus/purchase_service.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../auth/presentation/widgets/oboje_logo_mark.dart';
import '../../../auth/presentation/guest_account_prompt.dart';
import '../bloc/paywall_cubit.dart';
import '../bloc/paywall_state.dart';
import 'plus_benefit_list.dart';
import 'plus_plan_card.dart';

/// The Oboje Plus paywall, shown full height. Top to bottom: close, the
/// hero (brand mark, "Oboje Plus", "for both of you"), the benefits with
/// [feature] first, the two plans (yearly preselected), the reassurance,
/// then a fixed footer with the trial button, "Restore purchases" and the
/// small print. Sections fade and rise in one after another; with Reduce
/// Motion they simply appear.
class PlusPaywallSheet extends StatefulWidget {
  const PlusPaywallSheet({super.key, this.feature, this.linkOpener});

  /// The feature whose gate opened the paywall, or null.
  final PlusFeature? feature;

  /// Defaults to the registered [LinkOpener]; tests pass a fake.
  final LinkOpener? linkOpener;

  @override
  State<PlusPaywallSheet> createState() => _PlusPaywallSheetState();
}

class _PlusPaywallSheetState extends State<PlusPaywallSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(vsync: this);
  bool _started = false;

  static const int _steps = 7;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final Duration total = context.motion(const Duration(milliseconds: 720));
    if (total == Duration.zero) {
      _enter.value = 1;
    } else {
      _enter.duration = total;
      unawaited(_enter.forward());
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  /// Fades and lifts [child] in at its place in the sequence.
  Widget _reveal(int index, Widget child) {
    final double start = (index * 0.08).clamp(0.0, 0.6);
    final Animation<double> curve = CurvedAnimation(
      parent: _enter,
      curve: Interval(
        start,
        (start + 0.4).clamp(0.0, 1.0),
        curve: AppMotion.easeStandard,
      ),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }

  Future<void> _open(String url) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String failed = AppLocalizations.of(context).legalLinkFailed;
    final LinkOpener opener = widget.linkOpener ?? getIt<LinkOpener>();
    if (!await opener.open(Uri.parse(url))) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      height: double.infinity,
      child: BlocConsumer<PaywallCubit, PaywallState>(
        listenWhen: (PaywallState a, PaywallState b) =>
            !a.purchased && b.purchased,
        listener: (BuildContext context, PaywallState state) {
          AppHaptics.success();
          Navigator.of(context).pop();
        },
        builder: (BuildContext context, PaywallState state) {
          final PaywallCubit cubit = context.read<PaywallCubit>();
          return Column(
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space2,
                    AppSpacing.space3,
                    AppSpacing.space2,
                    0,
                  ),
                  child: IconButton(
                    key: const Key('plusCloseButton'),
                    tooltip: l10n.closeLabel,
                    icon: Icon(Icons.close, color: context.colors.text),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _reveal(0, const _Hero()),
                      const SizedBox(height: AppSpacing.space6),
                      PlusBenefitList(
                        highlighted: widget.feature,
                        rowBuilder: (int i, Widget row) =>
                            _reveal(1 + (i % (_steps - 3)), row),
                      ),
                      const SizedBox(height: AppSpacing.space4),
                    ],
                  ),
                ),
              ),
              _reveal(
                _steps - 1,
                _Footer(state: state, cubit: cubit, onOpenLink: _open),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: <Widget>[
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.accentSoft,
            borderRadius: BorderRadius.circular(AppRadius.radiusLg),
          ),
          child: ObojeLogoMark(width: 40, color: c.accentText),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          'Oboje Plus',
          key: const Key('plusHeroTitle'),
          textAlign: TextAlign.center,
          style: context.textStyles.display,
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          context.isSolo ? l10n.plusHeroSubtitleSolo : l10n.plusHeroSubtitle,
          textAlign: TextAlign.center,
          style: context.textStyles.bodyLg.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          context.isSolo ? l10n.plusReassuranceSolo : l10n.plusReassurance,
          key: const Key('plusReassurance'),
          textAlign: TextAlign.center,
          style: context.textStyles.caption,
        ),
      ],
    );
  }
}

class _Plans extends StatelessWidget {
  const _Plans({required this.state, required this.cubit});

  final PaywallState state;
  final PaywallCubit cubit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String yearly =
        cubit.priceOf(PlusProducts.yearly) ?? l10n.plusPlaceholderYearlyPrice;
    final String monthly =
        cubit.priceOf(PlusProducts.monthly) ?? l10n.plusPlaceholderMonthlyPrice;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space3,
        children: <Widget>[
          Expanded(
            child: PlusPlanCard(
              key: const Key('plusPlanYearly'),
              title: l10n.plusPlanYearly,
              badge: l10n.plusSavePercent,
              price: l10n.plusPricePerYear(yearly),
              selected: state.selected == PlusProducts.yearly,
              onTap: () => cubit.select(PlusProducts.yearly),
            ),
          ),
          Expanded(
            child: PlusPlanCard(
              key: const Key('plusPlanMonthly'),
              title: l10n.plusPlanMonthly,
              price: l10n.plusPricePerMonth(monthly),
              selected: state.selected == PlusProducts.monthly,
              onTap: () => cubit.select(PlusProducts.monthly),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.state,
    required this.cubit,
    required this.onOpenLink,
  });

  final PaywallState state;
  final PaywallCubit cubit;
  final Future<void> Function(String url) onOpenLink;

  /// Plus belongs to an account: a guest is taken to create one instead.
  VoidCallback _orAccount(BuildContext context, VoidCallback action) => () {
    if (!isGuestSpace) return action();
    Navigator.of(context).pop();
    unawaited(openGuestAccount(GuestAccountSource.plus));
  };

  String? _notice(AppLocalizations l10n) => switch (state.notice) {
    PaywallNotice.unavailable => l10n.plusNoticeUnavailable,
    PaywallNotice.restored => l10n.plusNoticeRestored,
    PaywallNotice.nothingToRestore => l10n.plusNoticeNothingToRestore,
    PaywallNotice.network => l10n.plusNoticeNetwork,
    PaywallNotice.notAllowed => l10n.plusNoticeNotAllowed,
    PaywallNotice.pending => l10n.plusNoticePending,
    PaywallNotice.failed => l10n.plusNoticeFailed,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? notice = _notice(l10n);
    final bool canBuy = state.available && !state.loading;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space6,
          AppSpacing.space4,
          AppSpacing.space6,
          AppSpacing.space2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (notice != null) ...<Widget>[
              Text(
                notice,
                key: const Key('plusNotice'),
                textAlign: TextAlign.center,
                style: context.textStyles.caption,
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
            _Plans(state: state, cubit: cubit),
            const SizedBox(height: AppSpacing.space3),
            AppButton(
              key: const Key('plusStartTrialButton'),
              label: state.loading
                  ? l10n.plusStartTrial
                  : !canBuy
                  ? l10n.plusComingSoon
                  : cubit.selectedHasTrial
                  ? l10n.plusStartTrial
                  : l10n.plusSubscribe,
              loading: state.busy,
              onPressed: canBuy ? _orAccount(context, cubit.purchase) : null,
            ),
            Text(
              l10n.plusSmallPrint,
              key: const Key('plusSmallPrint'),
              textAlign: TextAlign.center,
              style: context.textStyles.caption,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: <Widget>[
                TextButton(
                  key: const Key('plusRestoreButton'),
                  onPressed: state.busy
                      ? null
                      : _orAccount(context, cubit.restore),
                  child: Text(l10n.plusRestore),
                ),
                TextButton(
                  key: const Key('plusTermsLink'),
                  onPressed: () => unawaited(onOpenLink(AppConfig.termsUrl)),
                  child: Text(l10n.plusTerms),
                ),
                TextButton(
                  key: const Key('plusPrivacyLink'),
                  onPressed: () => unawaited(onOpenLink(AppConfig.privacyUrl)),
                  child: Text(l10n.plusPrivacy),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
