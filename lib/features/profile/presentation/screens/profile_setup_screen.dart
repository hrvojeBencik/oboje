import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../bloc/profile_setup_cubit.dart';
import '../bloc/profile_setup_state.dart';
import '../widgets/profile_photo_control.dart';

/// Profile setup screen shown right after first sign-in. Matches
/// `ProfileSetup.dc.html`: the optional profile photo above the display
/// name field, then Continue. Continuing without a photo is fine.
@RoutePage()
class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileSetupCubit>(),
      child: const _ProfileSetupBody(),
    );
  }
}

class _ProfileSetupBody extends StatefulWidget {
  const _ProfileSetupBody();

  @override
  State<_ProfileSetupBody> createState() => _ProfileSetupBodyState();
}

class _ProfileSetupBodyState extends State<_ProfileSetupBody> {
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ProfileSetupCubit cubit = context.read<ProfileSetupCubit>();
    return Scaffold(
      backgroundColor: context.colors.bg,
      resizeToAvoidBottomInset: true,
      body: BlocListener<ProfileSetupCubit, ProfileSetupState>(
        // `ProfileSetupCubit` never navigates: `saved` here nudges
        // `SessionCubit` to re-check the profile immediately, rather than
        // waiting on it to notice via `ProfileRepository.watchMine`
        // (Supabase Realtime for `profiles` can be slow, disabled, or —
        // as it was until 20260911000400_profiles_realtime.sql — simply
        // not configured to deliver updates at all).
        listenWhen: (ProfileSetupState before, ProfileSetupState after) =>
            before.status != after.status,
        listener: (BuildContext context, ProfileSetupState state) {
          switch (state.status) {
            case ProfileSetupStatus.saved:
              getIt<SessionCubit>().refreshProfile();
            case ProfileSetupStatus.failure:
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(switch (state.error) {
                    ProfileSetupError.empty => l10n.profileNameRequired,
                    _ => l10n.genericError,
                  }),
                ),
              );
            case ProfileSetupStatus.idle || ProfileSetupStatus.saving:
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space6),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                bottom:
                    MediaQuery.viewInsetsOf(context).bottom + AppSpacing.space6,
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.space4),
                  Text(
                    l10n.profileSetupTitle,
                    style: context.textStyles.heading,
                  ),
                  const SizedBox(height: AppSpacing.space6),
                  BlocBuilder<ProfileSetupCubit, ProfileSetupState>(
                    buildWhen: (before, after) => before.photo != after.photo,
                    builder: (BuildContext context, ProfileSetupState state) =>
                        ProfilePhotoControl(
                          photo: state.photo,
                          onPick: cubit.pickPhoto,
                          onRemove: cubit.removePhoto,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.space6),
                  AppTextField(
                    hint: l10n.profileSetupNameHint,
                    controller: _name,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => cubit.save(_name.text),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  BlocBuilder<ProfileSetupCubit, ProfileSetupState>(
                    builder: (BuildContext context, ProfileSetupState state) {
                      final bool saving =
                          state.status == ProfileSetupStatus.saving;
                      return AppButton(
                        label: l10n.continueLabel,
                        onPressed: saving ? null : () => cubit.save(_name.text),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
