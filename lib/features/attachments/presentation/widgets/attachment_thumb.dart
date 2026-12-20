import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../domain/entities/attachment.dart';
import 'attachment_viewer.dart';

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
        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        child: SizedBox(
          width: kAttachmentThumbSize,
          height: kAttachmentThumbSize,
          child: FutureBuilder<File?>(
            future: fileFor(attachment),
            builder: (context, snapshot) {
              final File? file = snapshot.data;
              if (file == null) {
                return Container(color: context.colors.surfaceAlt);
              }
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
        builder: (_) => AttachmentViewer(file: file, onRemove: onRemove),
      ),
    );
  }
}
