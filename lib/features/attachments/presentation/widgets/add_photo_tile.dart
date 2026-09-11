import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import 'attachment_thumb.dart' show kAttachmentThumbSize;

/// Dashed 72px tile at the end of an [AttachmentGallery], matching
/// `ItemDetail.dc.html`. Tapping it opens an action sheet to choose
/// Camera or Library, then calls [onPick] with the choice
/// (`true` = camera). Any exception [onPick] throws (e.g. the picker or
/// the upload pipeline failing) is caught and surfaced as a
/// [AppLocalizations.genericError] SnackBar instead of being silently
/// swallowed.
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile({super.key, required this.onPick});

  final Future<void> Function(bool fromCamera) onPick;

  Future<void> _choose(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // The action sheet's own options pop it with a `Builder`-scoped
    // context (rather than this method's outer `context`), so the pop
    // always targets this specific modal route regardless of what else
    // is on the navigator stack.
    final bool? fromCamera = await AppBottomSheet.show<bool>(
      context,
      title: l10n.addPhoto,
      child: Builder(
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SourceOption(
              icon: Icons.camera_alt_outlined,
              label: l10n.takePhoto,
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
            const SizedBox(height: AppSizes.s8),
            _SourceOption(
              icon: Icons.photo_library_outlined,
              label: l10n.chooseFromLibrary,
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
          ],
        ),
      ),
    );
    if (fromCamera == null) return;
    // `AppBottomSheet.show`'s Future only resolves once the sheet's
    // closing animation has fully finished, so the source picker (native
    // on a real device) is never presented mid-dismiss; guard against the
    // (rarer) case where this widget itself went away in the meantime.
    if (!context.mounted) return;
    try {
      await onPick(fromCamera);
    } catch (_) {
      if (!context.mounted) return;
      final AppLocalizations errorL10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorL10n.genericError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _choose(context),
      child: const CustomPaint(
        painter: _DashedBorderPainter(),
        child: SizedBox(
          width: kAttachmentThumbSize,
          height: kAttachmentThumbSize,
          child: Icon(
            Icons.camera_alt_outlined,
            color: AppColors.textMuted,
            size: AppSizes.iconMd,
          ),
        ),
      ),
    );
  }
}

/// One row in the Camera / Library action sheet.
class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.s12,
          vertical: AppSizes.s12,
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textPrimary, size: AppSizes.iconMd),
            const SizedBox(width: AppSizes.s12),
            Text(label, style: AppTextStyles.label),
          ],
        ),
      ),
    );
  }
}

/// Paints [AppColors.border] as a dashed rounded-rect outline, matching
/// the "add photo" tile's dashed border in `ItemDetail.dc.html` (Flutter
/// has no built-in dashed border).
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  static const double _dash = 4;
  static const double _gap = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppSizes.radiusMd),
    );
    final Paint paint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final Path outline = Path()..addRRect(rrect);
    for (final metric in outline.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = (distance + _dash).clamp(0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
