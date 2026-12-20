import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../domain/month_recap.dart';
import '../bloc/recap_card_cubit.dart';
import 'recap_format.dart';

/// Connects [RecapCardCubit] to [RecapHomeCard] on Home, collapsing smoothly
/// once dismissed or finished.
class HomeRecapSection extends StatelessWidget {
  const HomeRecapSection({super.key, this.bottomSpacing = AppSpacing.space4});

  final double bottomSpacing;

  Future<void> _open(BuildContext context, MonthRecap recap) async {
    final RecapCardCubit cubit = context.read<RecapCardCubit>();
    final String currency = context.partnershipCurrency;
    Analytics.track(
      AnalyticsEvent.recapOpened,
      props: const <String, Object?>{'source': 'card'},
    );
    final Object? finished = await context.router.push(
      RecapRoute(recap: recap, currency: currency),
    );
    if (finished == true) {
      unawaited(cubit.markFinished());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecapCardCubit, MonthRecap?>(
      builder: (BuildContext context, MonthRecap? recap) {
        final Duration duration = context.motion(AppMotion.durationBase);
        return AnimatedSize(
          duration: duration,
          curve: AppMotion.easeStandard,
          alignment: Alignment.topCenter,
          child: recap == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: EdgeInsets.only(bottom: bottomSpacing),
                  child: RecapHomeCard(
                    recap: recap,
                    onOpen: () => unawaited(_open(context, recap)),
                    onDismiss: () {
                      AppHaptics.selection();
                      unawaited(context.read<RecapCardCubit>().dismiss());
                    },
                  ),
                ),
        );
      },
    );
  }
}

/// The dismissible "Your November together" card shown on Home during the
/// first 7 days of a new month.
class RecapHomeCard extends StatelessWidget {
  const RecapHomeCard({
    super.key,
    required this.recap,
    required this.onOpen,
    required this.onDismiss,
  });

  final MonthRecap recap;
  final VoidCallback onOpen;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String month = formatRecapMonth(context, recap.month);
    final String title = recap.solo
        ? l10n.recapTitleSolo(month)
        : l10n.recapTitleTogether(month);
    final String subtitle = recap.solo
        ? l10n.recapCardSubtitleSolo
        : l10n.recapCardSubtitle;
    final Color fill = Color.alphaBlend(
      c.accentSoft.withValues(alpha: 0.55),
      c.surface,
    );

    return AppPressable(
      key: const Key('recapHomeCard'),
      onTap: () {
        AppHaptics.tap();
        onOpen();
      },
      pressedScale: 0.98,
      builder: (BuildContext context, AppPressState state) => DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          border: Border.all(color: c.accent.withValues(alpha: 0.28)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space3,
            AppSpacing.space2,
            AppSpacing.space3,
          ),
          child: Row(
            spacing: AppSpacing.space3,
            children: [
              Container(
                width: AppSizing.avatar,
                height: AppSizing.avatar,
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(AppRadius.radiusSm),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: AppSizing.icon,
                  color: c.onAccent,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: context.textStyles.heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: context.textStyles.caption.copyWith(
                        color: c.accentText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.accentText),
              IconButton(
                key: const Key('recapDismissButton'),
                tooltip: l10n.recapDismiss,
                constraints: const BoxConstraints.tightFor(
                  width: AppSizing.tapTarget,
                  height: AppSizing.tapTarget,
                ),
                icon: Icon(
                  Icons.close_rounded,
                  size: AppSizing.iconSmall,
                  color: c.textMuted,
                ),
                onPressed: onDismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
