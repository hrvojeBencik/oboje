import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../core/util/relative_time.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../../finance/presentation/bloc/add_transaction_prefill.dart';
import '../../../finance/presentation/widgets/add_transaction_sheet.dart';
import '../../domain/home_data.dart';
import '../../../thanks/presentation/widgets/thanks_button.dart';
import '../../domain/partner_activity.dart';
import '../../domain/usecases/watch_partner_activity_use_case.dart'
    show thanksTargetOf;
import '../../../../core/util/first_name.dart';

/// The one-line sentence for [a], naming [partnerName] first (design
/// README, Voice: "Luka added 3 items to Groceries").
String activitySentence(
  AppLocalizations l10n,
  PartnerActivity a, {
  required String partnerName,
  required String currency,
}) {
  switch (a.kind) {
    case PartnerActivityKind.itemsAdded:
      return a.count > 1
          ? l10n.activityAddedItems(partnerName, a.count, a.listName ?? '')
          : l10n.activityAddedItem(
              partnerName,
              a.itemText ?? '',
              a.listName ?? '',
            );
    case PartnerActivityKind.itemsChecked:
      return a.count > 1
          ? l10n.activityCheckedItems(partnerName, a.count, a.listName ?? '')
          : l10n.activityCheckedItem(
              partnerName,
              a.itemText ?? '',
              a.listName ?? '',
            );
    case PartnerActivityKind.expenseLogged:
      final String amount = formatMoney(a.amount ?? 0, currency: currency);
      final String? category = a.categoryName;
      return category == null
          ? l10n.activityLoggedExpense(partnerName, amount)
          : l10n.activityLoggedExpenseIn(partnerName, amount, category);
    case PartnerActivityKind.thanked:
      final String? what = a.thanksLabel;
      return what == null || what.isEmpty
          ? l10n.activityThankedYouPlain(partnerName)
          : l10n.activityThankedYou(partnerName, what);
    case PartnerActivityKind.eventAdded:
      return l10n.activityAddedEvent(
        partnerName,
        a.eventTitle ?? '',
        DateFormat('d MMM').format((a.eventStartsAt ?? a.at).toLocal()),
      );
  }
}

/// "Recent activity": the partner's latest actions (already merged,
/// grouped and limited by `WatchPartnerActivityUseCase`) as `ActivityRow`s
/// in one card. Hidden entirely when there is nothing to show.
class HomeActivitySection extends StatelessWidget {
  const HomeActivitySection({
    super.key,
    required this.data,
    this.now,
    this.onThank,
  });

  final HomeData data;

  /// Called when the user taps "Thanks" on a row. Rows show no button when
  /// this is `null`.
  final ValueChanged<PartnerActivity>? onThank;

  /// "Now" for the relative times; defaults to the system clock.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final List<PartnerActivity> rows = data.activity;
    if (rows.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String partnerName = data.partnerName.isEmpty
        ? l10n.formerPartner
        : firstName(data.partnerName);
    final DateTime reference = now ?? DateTime.now();
    return Column(
      key: const Key('homeActivitySection'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSectionHeader(
          title: l10n.homeRecentActivity,
          style: AppSectionHeaderStyle.heading,
        ),
        const SizedBox(height: AppSpacing.space3),
        AppCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: context.colors.line),
                _ActivityRow(
                  activity: rows[i],
                  initial: data.partnerInitial,
                  sentence: activitySentence(
                    l10n,
                    rows[i],
                    partnerName: partnerName,
                    currency: data.currency,
                  ),
                  ago: relativeTime(l10n, rows[i].at.toLocal(), reference),
                  onThank: onThank == null || thanksTargetOf(rows[i]) == null
                      ? null
                      : () => onThank!(rows[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One tappable row: partner avatar, sentence and relative time.
class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.activity,
    required this.initial,
    required this.sentence,
    required this.ago,
    this.onThank,
  });

  final PartnerActivity activity;
  final String initial;
  final String sentence;
  final String ago;
  final VoidCallback? onThank;

  void _open(BuildContext context) {
    switch (activity.kind) {
      case PartnerActivityKind.thanked:
        break;
      case PartnerActivityKind.itemsAdded:
      case PartnerActivityKind.itemsChecked:
        context.router.push(ListDetailRoute(listId: activity.targetId));
      case PartnerActivityKind.eventAdded:
        context.router.push(EventDetailRoute(eventId: activity.targetId));
      case PartnerActivityKind.expenseLogged:
        final transaction = activity.transaction;
        if (transaction == null) return;
        showAddTransactionSheet(
          context,
          prefill: AddTransactionPrefill.existing(transaction),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: activity.kind == PartnerActivityKind.thanked
          ? null
          : () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3,
        ),
        child: Row(
          spacing: AppSpacing.space3,
          children: [
            AppAvatar(initials: initial, tone: AppAvatarTone.partner),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    sentence,
                    style: context.textStyles.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(ago, style: context.textStyles.caption),
                ],
              ),
            ),
            if (onThank != null)
              ThanksButton(thanked: activity.thanked, onThanks: onThank!),
          ],
        ),
      ),
    );
  }
}
