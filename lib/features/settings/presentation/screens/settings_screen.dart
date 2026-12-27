import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_large_title_scroll_view.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/presentation/guest_account_prompt.dart';
import '../../../pairing/domain/entities/partnership.dart';
import '../../../pairing/domain/repositories/partnership_repository.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../session/data/guest_space_service.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../../session/presentation/bloc/session_state.dart';
import '../widgets/settings_about_section.dart';
import '../widgets/settings_account_section.dart';
import '../widgets/settings_appearance_section.dart';
import '../widgets/settings_guest_section.dart';
import '../widgets/settings_invite_section.dart';
import '../widgets/settings_language_section.dart';
import '../widgets/settings_currency_section.dart';
import '../widgets/settings_legal_section.dart';
import '../widgets/settings_notifications_section.dart';
import '../widgets/settings_partner_section.dart';
import '../widgets/settings_phone_calendars_section.dart';
import '../widgets/settings_plus_section.dart';
import '../widgets/settings_profile_section.dart';

/// M1 subset of `Settings.dc.html`: profile, partner (with disconnect, or
/// the invite while the user is on their own), the space's currency,
/// appearance (System / Light / Dark) and account sign-out.
@RoutePage()
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

/// Data shown on [SettingsScreen], loaded once and reloaded after actions
/// that invalidate it (e.g. disconnecting).
class SettingsData {
  const SettingsData({
    required this.mine,
    required this.partnership,
    required this.partner,
    this.isGuest = false,
  });

  final Profile? mine;
  final Partnership? partnership;
  final Profile? partner;
  final bool isGuest;
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Future<SettingsData> _future = _load();

  Future<SettingsData> _load() async {
    // A guest has no profile or partnership on the server to ask for.
    if (isGuestSpace) {
      final GuestSpace? guest = await getIt<GuestSpaceService>().current();
      return SettingsData(
        mine: null,
        partnership: guest?.partnership,
        partner: null,
        isGuest: true,
      );
    }
    final ProfileRepository profiles = getIt<ProfileRepository>();
    final Profile? mine = await profiles.getMine();
    final Partnership? partnership = await getIt<PartnershipRepository>()
        .watchCurrent()
        .first;
    final Profile? partner = partnership == null || partnership.isSolo
        ? null
        : await profiles.getPartner(partnership.id);
    return SettingsData(mine: mine, partnership: partnership, partner: partner);
  }

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocListener<SessionCubit, SessionState>(
      bloc: getIt<SessionCubit>(),
      // A partner joining while Settings is open turns the invite row
      // into the partner.
      listenWhen: (SessionState previous, SessionState current) =>
          previous is SessionReady &&
          current is SessionReady &&
          previous.isSolo != current.isSolo,
      listener: (BuildContext context, SessionState state) => _reload(),
      child: Scaffold(
        backgroundColor: context.colors.bg,
        body: AppLargeTitleScrollView(
          title: l10n.settingsTitle,
          showBack: true,
          slivers: [
            FutureBuilder<SettingsData>(
              future: _future,
              builder:
                  (BuildContext context, AsyncSnapshot<SettingsData> snapshot) {
                    final SettingsData? data = snapshot.data;
                    if (data == null) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return _SettingsList(
                      data: data,
                      email: getIt<AuthRepository>().currentUser?.email,
                      onDisconnected: _reload,
                    );
                  },
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsList extends StatelessWidget {
  const _SettingsList({
    required this.data,
    required this.email,
    required this.onDisconnected,
  });

  final SettingsData data;
  final String? email;
  final VoidCallback onDisconnected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space2,
      ),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          if (data.isGuest)
            const SettingsGuestSection()
          else
            SettingsProfileSection(profile: data.mine, email: email),
          const SizedBox(height: AppSpacing.space4),
          const SettingsPlusSection(),
          const SizedBox(height: AppSpacing.space4),
          if (data.partnership != null) ...[
            if (data.partnership!.isSolo)
              const SettingsInviteSection()
            else if (data.partner != null)
              SettingsPartnerSection(
                partner: data.partner!,
                partnership: data.partnership!,
                onDisconnected: onDisconnected,
              ),
            const SizedBox(height: AppSpacing.space4),
            SettingsCurrencySection(
              currency: data.partnership!.currency,
              solo: data.partnership!.isSolo,
              onChanged: onDisconnected,
            ),
            const SizedBox(height: AppSpacing.space4),
          ],
          const SettingsAppearanceSection(),
          const SizedBox(height: AppSpacing.space4),
          const SettingsLanguageSection(),
          const SizedBox(height: AppSpacing.space4),
          if (data.partnership != null && !data.partnership!.isSolo) ...[
            const SettingsNotificationsSection(),
            const SizedBox(height: AppSpacing.space4),
          ],
          const SettingsPhoneCalendarsSection(),
          const SizedBox(height: AppSpacing.space4),
          const SettingsAboutSection(),
          const SizedBox(height: AppSpacing.space4),
          const SettingsLegalSection(),
          const SizedBox(height: AppSpacing.space4),
          if (!data.isGuest) ...[
            const SettingsAccountSection(),
            const SizedBox(height: AppSpacing.space4),
          ],
          Text(
            l10n.settingsVersion(AppConfig.appVersion),
            textAlign: TextAlign.center,
            style: context.textStyles.caption,
          ),
        ]),
      ),
    );
  }
}
