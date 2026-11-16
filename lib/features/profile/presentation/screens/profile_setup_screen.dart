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
      backgroundColor: context.colors.bg,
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
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: context.colors.surfaceAlt,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.camera_alt_outlined,
                      size: AppSizing.icon,
                      color: context.colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Text(
                    l10n.avatarComingSoon,
                    style: context.textStyles.label.copyWith(
                      color: context.colors.accentText,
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
