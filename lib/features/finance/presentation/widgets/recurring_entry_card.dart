import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_list_tile_icon.dart';
import '../bloc/recurring_glance_cubit.dart';
import '../../domain/entities/recurring_rule.dart';
import 'recurring_rule_style.dart';

/// The Money page's way into the Recurring screen: a card with how many
/// rules are active and the one due next (its name, when, and amount), or,
/// with none yet, an invitation to set one up. Fades and settles in once
/// the rules are read, so the empty invitation never flashes first.
class RecurringEntryCard extends StatelessWidget {
  const RecurringEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RecurringGlanceCubit>(
      create: (_) => getIt<RecurringGlanceCubit>()..start(),
      child: BlocBuilder<RecurringGlanceCubit, RecurringGlance?>(
        builder: (BuildContext context, RecurringGlance? glance) {
          return AnimatedSize(
            duration: AppMotion.resolve(context, AppMotion.durationBase),
            curve: AppMotion.easeStandard,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: AppMotion.resolve(context, AppMotion.durationBase),
              child: glance == null
                  ? const SizedBox(width: double.infinity)
                  : _Card(glance: glance),
            ),
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.glance});

  final RecurringGlance glance;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final RecurringRule? next = glance.next;
    final String subtitle = next == null
        ? l10n.recurringEntryEmpty
        : <String>[
            l10n.recurringEntryActive(glance.activeCount),
            '${next.title(glance.category, glance.fund)}, '
                '${recurringWhen(context, next, getIt<Clock>().now())}',
          ].join(' · ');

    return AppCard(
      key: const Key('recurringEntry'),
      onTap: () {
        AppHaptics.tap();
        unawaited(context.router.push(const RecurringRoute()));
      },
      padding: const EdgeInsets.all(AppSpacing.space3),
      child: Row(
        spacing: AppSpacing.space3,
        children: [
          AppListTileIcon(
            icon: Icons.repeat,
            background: c.accentSoft,
            foreground: c.accentText,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.recurringTitle, style: context.textStyles.label),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.caption,
                ),
              ],
            ),
          ),
          if (next != null)
            Text(
              formatMoney(
                next.signedAmount,
                currency: context.partnershipCurrency,
                showSign: next.showSign,
              ),
              style: context.textStyles.label,
            ),
          Icon(Icons.chevron_right, color: c.textMuted),
        ],
      ),
    );
  }
}
