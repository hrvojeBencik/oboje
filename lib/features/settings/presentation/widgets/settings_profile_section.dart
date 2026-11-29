import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/avatar_scope.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/bloc/profile_photo_cubit.dart';
import '../../../profile/presentation/widgets/profile_photo_sheet.dart';
import 'settings_group.dart';
import '../../../../core/util/locale_case.dart';

/// The PROFILE group in `Settings.dc.html`: avatar, display name, email.
/// Tapping the row changes or removes the profile photo.
class SettingsProfileSection extends StatelessWidget {
  const SettingsProfileSection({super.key, required this.profile, this.email});

  final Profile? profile;
  final String? email;

  Future<void> _editPhoto(BuildContext context) async {
    final ProfilePhotoCubit cubit = context.read<ProfilePhotoCubit>();
    final ProfilePhotoChoice? choice = await showProfilePhotoSheet(
      context,
      hasPhoto: AvatarScope.maybeOf(context)?.mine != null,
    );
    switch (choice) {
      case ProfilePhotoFrom(:final ImageSource source):
        await cubit.change(source);
      case ProfilePhotoRemove():
        await cubit.remove();
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = profile?.displayName ?? '';
    final String initials = name.isEmpty ? '?' : upperCase(name[0]);
    return BlocProvider<ProfilePhotoCubit>(
      create: (_) => getIt<ProfilePhotoCubit>(),
      child: BlocConsumer<ProfilePhotoCubit, ProfilePhotoStatus>(
        listenWhen: (_, ProfilePhotoStatus after) =>
            after == ProfilePhotoStatus.failure,
        listener: (BuildContext context, ProfilePhotoStatus _) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.genericError))),
        builder: (BuildContext context, ProfilePhotoStatus status) {
          final bool working = status == ProfilePhotoStatus.working;
          return _group(context, l10n, name, initials, working);
        },
      ),
    );
  }

  Widget _group(
    BuildContext context,
    AppLocalizations l10n,
    String name,
    String initials,
    bool working,
  ) {
    return SettingsGroup(
      caption: l10n.settingsProfileSection,
      rows: [
        SettingsRow(
          onTap: working ? null : () => _editPhoto(context),
          showChevron: true,
          child: Row(
            children: [
              AnimatedOpacity(
                opacity: working ? 0.5 : 1,
                duration: context.motion(AppMotion.durationFast),
                child: AppAvatar(initials: initials),
              ),
              const SizedBox(width: AppSpacing.space4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: context.textStyles.label),
                  if (email != null)
                    Text(email!, style: context.textStyles.caption),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
