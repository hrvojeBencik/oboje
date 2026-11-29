import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_picker_row.dart';

/// What the user chose in [showProfilePhotoSheet]: a source to take the
/// photo from, or [remove].
sealed class ProfilePhotoChoice {
  const ProfilePhotoChoice();
}

class ProfilePhotoFrom extends ProfilePhotoChoice {
  const ProfilePhotoFrom(this.source);

  final ImageSource source;
}

class ProfilePhotoRemove extends ProfilePhotoChoice {
  const ProfilePhotoRemove();
}

/// The sheet behind every profile photo control: take a photo, choose from
/// the library and, when there is a photo to drop ([hasPhoto]), remove it.
/// Resolves to `null` when dismissed; the sheet is fully closed by then,
/// so the caller can open the camera or library right away.
Future<ProfilePhotoChoice?> showProfilePhotoSheet(
  BuildContext context, {
  required bool hasPhoto,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<ProfilePhotoChoice>(
    context,
    title: hasPhoto ? l10n.profilePhotoChange : l10n.addPhoto,
    child: Builder(
      builder: (BuildContext sheetContext) {
        void choose(ProfilePhotoChoice choice) =>
            Navigator.of(sheetContext).pop(choice);
        Widget icon(IconData data) =>
            Icon(data, size: AppSizing.icon, color: context.colors.text);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppPickerRow(
              leading: icon(Icons.camera_alt_outlined),
              label: l10n.takePhoto,
              selected: false,
              onTap: () => choose(const ProfilePhotoFrom(ImageSource.camera)),
            ),
            AppPickerRow(
              leading: icon(Icons.photo_library_outlined),
              label: l10n.chooseFromLibrary,
              selected: false,
              onTap: () => choose(const ProfilePhotoFrom(ImageSource.gallery)),
            ),
            if (hasPhoto)
              AppPickerRow(
                leading: Icon(
                  Icons.delete_outline,
                  size: AppSizing.icon,
                  color: context.colors.negative,
                ),
                label: l10n.profilePhotoRemove,
                selected: false,
                onTap: () => choose(const ProfilePhotoRemove()),
              ),
          ],
        );
      },
    ),
  );
}
