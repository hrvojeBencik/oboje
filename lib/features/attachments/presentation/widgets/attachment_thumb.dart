import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../domain/entities/attachment.dart';

/// The square thumb size a gallery photo (and the add tile next to it)
/// renders at, matching `ItemDetail.dc.html`'s Photos row.
const double kAttachmentThumbSize = 72;

/// One photo in an [AttachmentGallery](attachment_gallery.dart): a 72px
/// thumb loaded via [fileFor] (local file if cached, otherwise downloaded
/// on demand). Tapping it opens a full-screen viewer with a delete action
/// that calls [onRemove].
class AttachmentThumb extends StatelessWidget {
  const AttachmentThumb({
    super.key,
    required this.attachment,
    required this.fileFor,
    required this.onRemove,
  });

  final Attachment attachment;
  final Future<File?> Function(Attachment attachment) fileFor;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openViewer(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: SizedBox(
          width: kAttachmentThumbSize,
          height: kAttachmentThumbSize,
          child: FutureBuilder<File?>(
            future: fileFor(attachment),
            builder: (context, snapshot) {
              final File? file = snapshot.data;
              if (file == null) return Container(color: AppColors.surfaceAlt);
              return Image.file(file, fit: BoxFit.cover);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openViewer(BuildContext context) async {
    final File? file = await fileFor(attachment);
    if (!context.mounted || file == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _AttachmentViewer(file: file, onRemove: onRemove),
      ),
    );
  }
}

/// Full-screen photo viewer with a delete action, pushed by
/// [AttachmentThumb] when the thumb is tapped.
class _AttachmentViewer extends StatelessWidget {
  const _AttachmentViewer({required this.file, required this.onRemove});

  final File file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            color: Colors.white,
            tooltip: l10n.removePhoto,
            onPressed: () {
              onRemove();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Center(child: InteractiveViewer(child: Image.file(file))),
    );
  }
}
