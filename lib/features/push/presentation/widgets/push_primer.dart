import 'package:flutter/material.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/root_navigator.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/first_name.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../data/push_coordinator.dart';
import '../../../../core/analytics/analytics.dart';

/// Asks once, in the app's own words, whether to turn notifications on,
/// before the system prompt: "Get a nudge when Ana adds something?". Only
/// "Turn on" shows the system prompt. Shown from the home shell after the
/// first-run screen, never at startup, and never again after it was asked
/// once (see `PushCoordinator.shouldShowPrimer`); Settings keeps the
/// switch. Notifications are about the partner, so it waits while the user
/// is on their own.
Future<void> maybeShowPushPrimer(BuildContext context) async {
  if (getIt<CurrentPartnership>().isSolo) return;
  final PushCoordinator coordinator = getIt<PushCoordinator>();
  if (!await coordinator.shouldShowPrimer()) return;
  if (!context.mounted) return;
  final String name = await _partnerFirstName();
  // Another sheet (a goal celebration) may have opened meanwhile.
  if (getIt.isRegistered<RootNavigator>()) {
    await getIt<RootNavigator>().observer.whenNoPopup();
  }
  if (!context.mounted) return;
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? accepted = await AppBottomSheet.show<bool>(
    context,
    title: name.isEmpty
        ? l10n.pushPrimerTitleNoName
        : l10n.pushPrimerTitle(name),
    child: const PushPrimerBody(),
  );
  Analytics.track(
    AnalyticsEvent.pushPrimerAnswered,
    props: <String, Object?>{'accepted': accepted == true},
  );
  if (accepted == true) await coordinator.acceptPrimer();
}

Future<String> _partnerFirstName() async {
  final String? partnerId = getIt<CurrentPartnership>().partnerId;
  if (partnerId == null) return '';
  try {
    final ProfileRow? row = await getIt<AppDatabase>().partnershipDao
        .getProfile(partnerId);
    return firstName(row?.displayName);
  } catch (_) {
    return '';
  }
}

/// The body of the primer sheet; pops `true` for "Turn on", `false` for
/// "Not now".
class PushPrimerBody extends StatelessWidget {
  const PushPrimerBody({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.pushPrimerBody, style: context.textStyles.body),
        const SizedBox(height: AppSpacing.space6),
        AppButton(
          key: const Key('pushPrimerAccept'),
          label: l10n.pushPrimerAccept,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: AppSpacing.space2),
        AppButton(
          key: const Key('pushPrimerDecline'),
          label: l10n.pushPrimerDecline,
          variant: AppButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
