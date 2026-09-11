import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../bloc/profile_setup_cubit.dart';
import '../bloc/profile_setup_state.dart';

/// Profile setup screen shown right after first sign-in. Matches
/// `ProfileSetup.dc.html`: a static avatar placeholder (upload is not in
/// M1, see [AppLocalizations.avatarComingSoon]), the display name field,
/// then Continue.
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
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: BlocListener<ProfileSetupCubit, ProfileSetupState>(
        // `ProfileSetupCubit` never navigates: `saved` here nudges
        // `SessionCubit` to re-check the profile immediately, rather than
        // waiting on it to notice via `ProfileRepository.watchMine`
        // (Supabase Realtime for `profiles` can be slow, disabled, or —
        // as it was until 20260911000400_profiles_realtime.sql — simply
        // not configured to deliver updates at all).
        listener: (BuildContext context, ProfileSetupState state) =>
            state.whenOrNull(
              saved: () => getIt<SessionCubit>().refreshProfile(),
              failure: (ProfileSetupError error) =>
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(switch (error) {
                        ProfileSetupError.empty => l10n.profileNameRequired,
                        ProfileSetupError.network => l10n.genericError,
                      }),
                    ),
                  ),
            ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom + AppSizes.s24,
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppSizes.s16),
                  Text(l10n.profileSetupTitle, style: AppTextStyles.heading),
                  const SizedBox(height: AppSizes.s24),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceAlt,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: AppSizes.iconMd,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSizes.s16),
                  Text(
                    l10n.avatarComingSoon,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.finance,
                    ),
                  ),
                  const SizedBox(height: AppSizes.s24),
                  AppTextField(
                    hint: l10n.profileSetupNameHint,
                    controller: _name,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => cubit.save(_name.text),
                  ),
                  const SizedBox(height: AppSizes.s32),
                  BlocBuilder<ProfileSetupCubit, ProfileSetupState>(
                    builder: (BuildContext context, ProfileSetupState state) {
                      final bool saving = state is ProfileSetupSaving;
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
