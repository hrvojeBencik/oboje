import 'package:flutter/material.dart';

import '../../core/session/solo_scope.dart';
import '../../core/theme/theme.dart';
import '../../features/auth/presentation/widgets/oboje_logo_mark.dart';
import 'app_avatar.dart';
import 'app_avatar_pair.dart';
import 'app_button.dart';

/// What a screen shows before there is anything on it (EmptyState
/// README): the two avatars as the picture (just yours while you have no
/// partner yet; no illustration), a title in
/// `title`, one or two sentences in `text-muted`, and one primary button
/// that creates the first thing. `space-8` around it.
///
/// [myInitial] / [partnerInitial] label the avatars when the screen knows
/// the names; without them the pair shows the two person colours only, and
/// someone on their own sees the app's mark.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.actionVariant = AppButtonVariant.primary,
    this.myInitial,
    this.partnerInitial,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppButtonVariant actionVariant;
  final String? myInitial;
  final String? partnerInitial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space8,
        ),
        child: ConstrainedBox(
          // ~32ch of `body`, like the preview's paragraph.
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: switch ((context.isSolo, myInitial ?? '')) {
                  // No name to show: an empty circle looks like a missing icon.
                  (true, '') => const ObojeLogoMark(
                    width: AppSizing.avatarLarge,
                  ),
                  (true, final String initial) => AppAvatar(
                    initials: initial,
                    size: AppSizing.avatarLarge,
                  ),
                  (false, final String initial) => AppAvatarPair(
                    first: initial,
                    second: partnerInitial ?? '',
                    size: AppSizing.avatarLarge,
                  ),
                },
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                title,
                style: context.textStyles.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                body,
                style: context.textStyles.body.copyWith(
                  color: context.colors.textMuted,
                ),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null) ...[
                const SizedBox(height: AppSpacing.space3),
                AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  variant: actionVariant,
                  expand: false,
                  icon: const Icon(Icons.add),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
