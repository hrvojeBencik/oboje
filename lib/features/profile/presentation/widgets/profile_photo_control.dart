import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../bloc/profile_setup_state.dart';
import 'profile_photo_sheet.dart';

/// The big round photo control on the profile setup screen: an empty
/// circle with a camera before there is a photo, the photo (cross-fading
/// when it changes) after. Tapping it opens [showProfilePhotoSheet].
class ProfilePhotoControl extends StatelessWidget {
  const ProfilePhotoControl({
    super.key,
    required this.photo,
    required this.onPick,
    required this.onRemove,
  });

  static const double size = 112;

  final ProfileSetupPhoto? photo;
  final ValueChanged<ImageSource> onPick;
  final VoidCallback onRemove;

  Future<void> _open(BuildContext context) async {
    final ProfilePhotoChoice? choice = await showProfilePhotoSheet(
      context,
      hasPhoto: photo != null,
    );
    switch (choice) {
      case ProfilePhotoFrom(:final ImageSource source):
        onPick(source);
      case ProfilePhotoRemove():
        onRemove();
      case null:
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String label = photo == null
        ? l10n.addPhoto
        : l10n.profilePhotoChange;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: AppPressable(
        onTap: () => _open(context),
        builder: (BuildContext context, AppPressState state) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              key: const Key('profilePhotoControl'),
              width: size,
              height: size,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: context.motion(AppMotion.durationBase),
                child: SizedBox.expand(
                  key: ValueKey<Object?>(_identity(photo)),
                  child: _Preview(photo: photo),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              label,
              style: context.textStyles.label.copyWith(color: c.accentText),
            ),
          ],
        ),
      ),
    );
  }

  static Object? _identity(ProfileSetupPhoto? photo) => switch (photo) {
    PickedPhoto(:final jpeg) => jpeg,
    ProviderPhoto(:final url) => url,
    null => null,
  };
}

class _Preview extends StatelessWidget {
  const _Preview({required this.photo});

  final ProfileSetupPhoto? photo;

  @override
  Widget build(BuildContext context) {
    final Widget empty = Center(
      child: Icon(
        Icons.camera_alt_outlined,
        size: AppSizing.icon,
        color: context.colors.textMuted,
      ),
    );
    return switch (photo) {
      PickedPhoto(:final jpeg) => Image.memory(jpeg, fit: BoxFit.cover),
      ProviderPhoto(:final url) => Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => empty,
      ),
      null => empty,
    };
  }
}
