import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/prefs/hint_store.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';

/// A gentle nudge on Home while the user is on their own: invite your
/// partner and everything added here is shared. Dismissible with the
/// close mark; the dismissal is remembered per user on this device
/// ([HintStore]), and Settings keeps the invite.
///
/// Draws nothing until it knows whether it was dismissed, so it never
/// flashes in for someone who already closed it.
class HomeInviteCard extends StatefulWidget {
  const HomeInviteCard({super.key, this.hintStore, this.userId});

  /// Defaults to the registered [HintStore]; tests pass their own.
  final HintStore? hintStore;

  /// Defaults to [CurrentPartnership.userId].
  final String? userId;

  /// The [HintStore] key of [userId]'s dismissal.
  static String keyFor(String userId) => 'invite_card_dismissed_$userId';

  @override
  State<HomeInviteCard> createState() => _HomeInviteCardState();
}

class _HomeInviteCardState extends State<HomeInviteCard> {
  /// `null` while the stored answer is being read.
  bool? _dismissed;

  HintStore get _store => widget.hintStore ?? getIt<HintStore>();

  String? get _userId => widget.userId ?? getIt<CurrentPartnership>().userId;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final String? userId = _userId;
    final bool dismissed =
        userId == null || await _store.isClaimed(HomeInviteCard.keyFor(userId));
    if (mounted) setState(() => _dismissed = dismissed);
  }

  void _dismiss() {
    final String? userId = _userId;
    setState(() => _dismissed = true);
    if (userId != null) unawaited(_store.claim(HomeInviteCard.keyFor(userId)));
  }

  @override
  Widget build(BuildContext context) {
    final bool visible = _dismissed == false;
    return AnimatedSize(
      duration: context.motion(AppMotion.durationBase),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: context.motion(AppMotion.durationBase),
        child: visible
            ? _InviteCardBody(
                key: const Key('homeInviteCard'),
                onDismiss: _dismiss,
              )
            : const SizedBox(width: double.infinity),
      ),
    );
  }
}

class _InviteCardBody extends StatelessWidget {
  const _InviteCardBody({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.accentSoft,
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space4,
            AppSpacing.space2,
            AppSpacing.space4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.favorite_outline_rounded,
                      size: AppSizing.icon,
                      color: c.accentText,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeInviteTitle,
                          style: context.textStyles.heading,
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          l10n.homeInviteBody,
                          style: context.textStyles.body.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: AppSizing.tapTarget,
                    height: AppSizing.tapTarget,
                    child: IconButton(
                      key: const Key('homeInviteDismiss'),
                      padding: EdgeInsets.zero,
                      tooltip: l10n.homeInviteDismiss,
                      icon: Icon(Icons.close, color: c.textMuted),
                      onPressed: onDismiss,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space3),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.space2),
                child: AppButton(
                  label: l10n.homeInviteAction,
                  size: AppButtonSize.small,
                  expand: false,
                  onPressed: () => context.router.push(PairingRoute()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
