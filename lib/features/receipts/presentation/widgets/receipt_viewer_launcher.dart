import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../attachments/domain/entities/attachment.dart';
import '../../../attachments/presentation/widgets/attachment_viewer.dart';
import '../../../finance/presentation/bloc/add_transaction_prefill.dart';
import '../../../finance/presentation/widgets/add_transaction_sheet.dart';
import '../../domain/entities/receipt_entry.dart';
import 'receipt_viewer_bottom_bar.dart';

/// Opens a receipt photo in the shared full-screen [AttachmentViewer] with the
/// archive bottom bar. Tracks `receipts.photo_opened` and, if the user taps
/// "Open expense", tracks `receipts.expense_opened`, closes the viewer and
/// opens `AddTransactionSheet` in edit mode.
///
/// Returns `false` (after a short message) when the photo could not be loaded,
/// for example because the partner's photo is not downloaded and the device is
/// offline; the caller decides on a fallback.
Future<bool> openReceiptViewer(
  BuildContext context, {
  required ReceiptEntry entry,
  required Future<File?> Function(Attachment attachment) fileFor,
  required String currency,
}) async {
  File? loaded;
  try {
    loaded = await fileFor(entry.attachment);
  } on Object {
    loaded = null;
  }
  if (!context.mounted) return false;
  final File? file = loaded;
  if (file == null) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).receiptPhotoLoadFailed),
      ),
    );
    return false;
  }
  Analytics.track(AnalyticsEvent.receiptsPhotoOpened);
  final bool? openExpense = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      fullscreenDialog: true,
      builder: (BuildContext viewerContext) => AttachmentViewer(
        file: file,
        bottomBar: ReceiptViewerBottomBar(
          entry: entry,
          currency: currency,
          onOpenExpense: () {
            Analytics.track(AnalyticsEvent.receiptsExpenseOpened);
            Navigator.of(viewerContext).pop(true);
          },
        ),
      ),
    ),
  );
  if (openExpense == true && context.mounted) {
    await showAddTransactionSheet(
      context,
      prefill: AddTransactionPrefill.existing(entry.transaction),
    );
  }
  return true;
}
