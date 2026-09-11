import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';

/// Sign in / sign up segmented form, matching `EmailAuth.dc.html`.
class EmailAuthForm extends StatefulWidget {
  const EmailAuthForm({super.key});

  @override
  State<EmailAuthForm> createState() => _EmailAuthFormState();
}

class _EmailAuthFormState extends State<EmailAuthForm> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  int _mode = 0;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit(AuthCubit cubit) {
    if (_mode == 0) {
      cubit.signInWithEmail(_email.text, _password.text);
    } else {
      cubit.signUpWithEmail(_email.text, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthCubit cubit = context.read<AuthCubit>();
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (BuildContext context, AuthState state) {
        final bool submitting = state is AuthSubmitting;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSegmentedControl(
              segments: [l10n.signIn, l10n.signUp],
              selectedIndex: _mode,
              onChanged: (int i) => setState(() => _mode = i),
            ),
            const SizedBox(height: AppSizes.s16),
            AppTextField(
              controller: _email,
              hint: l10n.emailHint,
              keyboardType: TextInputType.emailAddress,
              textCapitalization: TextCapitalization.none,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            const SizedBox(height: AppSizes.s16),
            AppTextField(
              controller: _password,
              focusNode: _passwordFocus,
              hint: l10n.passwordHint,
              obscureText: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => submitting ? null : _submit(cubit),
            ),
            const SizedBox(height: AppSizes.s12),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: submitting ? null : () => cubit.sendReset(_email.text),
                child: Text(
                  l10n.forgotPassword,
                  style: AppTextStyles.label.copyWith(color: AppColors.finance),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.s16),
            AppButton(
              label: _mode == 0 ? l10n.signIn : l10n.createAccount,
              onPressed: submitting ? null : () => _submit(cubit),
            ),
          ],
        );
      },
    );
  }
}
