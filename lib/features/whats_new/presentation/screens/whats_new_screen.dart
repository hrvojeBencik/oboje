import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_entrance.dart';
import '../../../../shared/widgets/app_large_title_scroll_view.dart';
import '../../domain/entities/whats_new_release.dart';
import '../../domain/whats_new_registry.dart';
import '../widgets/whats_new_date.dart';
import '../widgets/whats_new_entry_row.dart';

/// Release notes history opened from Settings: every version in
/// [WhatsNewRegistry.releases], newest first, with its version number and
/// month/year.
@RoutePage()
class WhatsNewScreen extends StatefulWidget {
  const WhatsNewScreen({super.key, this.releases});

  /// Defaults to [WhatsNewRegistry.releases]; tests may pass custom releases.
  final List<WhatsNewRelease>? releases;

  @override
  State<WhatsNewScreen> createState() => _WhatsNewScreenState();
}

class _WhatsNewScreenState extends State<WhatsNewScreen> {
  @override
  void initState() {
    super.initState();
    final List<WhatsNewRelease> list =
        widget.releases ?? WhatsNewRegistry.releases;
    Analytics.track(
      AnalyticsEvent.whatsNewViewed,
      props: <String, Object?>{
        'version': list.isEmpty ? 'none' : list.first.version,
        'source': 'settings',
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<WhatsNewRelease> releases =
        widget.releases ?? WhatsNewRegistry.releases;

    return Scaffold(
      backgroundColor: context.colors.bg,
      body: AppLargeTitleScrollView(
        title: l10n.whatsNewTitle,
        showBack: true,
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space6,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) => Padding(
                  padding: EdgeInsets.only(
                    top: index == 0 ? 0 : AppSpacing.space6,
                  ),
                  child: AppEntrance(
                    index: index,
                    child: _ReleaseSection(release: releases[index]),
                  ),
                ),
                childCount: releases.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReleaseSection extends StatelessWidget {
  const _ReleaseSection({required this.release});

  final WhatsNewRelease release;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String monthYear = formatReleaseMonthYear(
      context,
      release.year,
      release.month,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space1),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.whatsNewVersionLabel(release.version),
                  style: context.textStyles.heading,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Text(monthYear, style: context.textStyles.caption),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < release.entries.length; i++) ...[
                if (i > 0) Divider(height: 1, color: context.colors.line),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: WhatsNewEntryRow(entry: release.entries[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
