import 'package:flutter/material.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_entrance.dart';
import '../../domain/entities/whats_new_release.dart';
import 'whats_new_date.dart';
import 'whats_new_entry_row.dart';

/// Opens the "What's new in `<version>`" modal bottom sheet for [release].
///
/// Uses [showAppModalSheet] so the sheet keeps the app's spring rise,
/// drag-to-dismiss and grabber while pinning the primary button at the bottom
/// and scrolling the entry list cleanly on compact screens.
Future<void> showWhatsNewSheet(
  BuildContext context, {
  required WhatsNewRelease release,
}) {
  Analytics.track(
    AnalyticsEvent.whatsNewViewed,
    props: <String, Object?>{'version': release.version, 'source': 'auto'},
  );
  return showAppModalSheet<void>(
    context,
    builder: (BuildContext sheetContext) {
      final double maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.88;
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: WhatsNewSheetContent(release: release),
        ),
      );
    },
  );
}

/// Content inside [showWhatsNewSheet]: grabber, version header, staggered
/// highlights list, and a pinned primary button.
class WhatsNewSheetContent extends StatelessWidget {
  const WhatsNewSheetContent({super.key, required this.release});

  final WhatsNewRelease release;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String dateLabel = formatReleaseMonthYear(
      context,
      release.year,
      release.month,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.space3),
          child: AppSheetGrabber(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space6,
            AppSpacing.space4,
            AppSpacing.space6,
            AppSpacing.space4,
          ),
          child: AppEntrance(
            index: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppBadge(label: dateLabel, tone: AppBadgeTone.linked),
                const SizedBox(height: AppSpacing.space2),
                Text(
                  l10n.whatsNewSheetTitle(release.version),
                  style: context.textStyles.title,
                ),
              ],
            ),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space6,
              AppSpacing.space1,
              AppSpacing.space6,
              AppSpacing.space5,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < release.entries.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.space5),
                  AppEntrance(
                    index: i + 1,
                    child: WhatsNewEntryRow(entry: release.entries[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
        Divider(height: 1, color: context.colors.line),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space6,
            AppSpacing.space4,
            AppSpacing.space6,
            AppSpacing.space6,
          ),
          child: AppButton(
            key: const Key('whatsNewContinue'),
            label: l10n.whatsNewGotIt,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
