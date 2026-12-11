import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../domain/entities/receipt_entry.dart';

/// One tile in the receipt archive grid: the cached/downloaded photo on top
/// (with a subtle warranty badge when covered) and the formatted amount and
/// short date underneath.
class ReceiptGridTile extends StatelessWidget {
  const ReceiptGridTile({
    super.key,
    required this.entry,
    required this.fileFuture,
    required this.currency,
    required this.onTap,
  });

  final ReceiptEntry entry;
  final Future<File?> fileFuture;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;
    final String dateText = DateFormat(
      'd MMM',
      locale,
    ).format(entry.transaction.occurredOn);

    return AppPressable(
      key: Key('receiptTile_${entry.attachment.id}'),
      onTap: () {
        AppHaptics.tap();
        onTap();
      },
      pressedScale: 0.97,
      builder: (BuildContext context, AppPressState _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _TilePhoto(
              fileFuture: fileFuture,
              hasWarranty: entry.transaction.warrantyUntil != null,
            ),
          ),
          const SizedBox(height: AppSpacing.space1),
          AppTabularText(
            formatMoney(entry.transaction.amount, currency: currency),
            style: context.textStyles.label,
          ),
          Text(
            dateText,
            style: context.textStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TilePhoto extends StatelessWidget {
  const _TilePhoto({required this.fileFuture, required this.hasWarranty});

  final Future<File?> fileFuture;
  final bool hasWarranty;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radiusMd),
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: c.surfaceAlt),
            child: FutureBuilder<File?>(
              future: fileFuture,
              builder: (BuildContext context, AsyncSnapshot<File?> snap) {
                final File? file = snap.data;
                if (file == null) {
                  return Center(
                    child: Icon(
                      Icons.receipt_long_outlined,
                      size: AppSizing.icon,
                      color: c.textMuted,
                    ),
                  );
                }
                return Image.file(
                  file,
                  fit: BoxFit.cover,
                  cacheWidth: 360,
                  errorBuilder: (_, _, _) => Center(
                    child: Icon(
                      Icons.receipt_long_outlined,
                      size: AppSizing.icon,
                      color: c.textMuted,
                    ),
                  ),
                );
              },
            ),
          ),
          if (hasWarranty)
            Positioned(
              right: AppSpacing.space1,
              top: AppSpacing.space1,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.space1),
                decoration: BoxDecoration(
                  color: c.scrim,
                  borderRadius: BorderRadius.circular(AppRadius.radiusXs),
                ),
                child: Icon(
                  Icons.verified_user_outlined,
                  size: AppSizing.iconSmall,
                  color: c.onAccent,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
