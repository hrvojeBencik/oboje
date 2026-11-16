import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../domain/entities/attachment.dart';
import 'add_photo_tile.dart';
import 'attachment_thumb.dart';

/// Horizontally-scrolling row of an item's photos plus a trailing
/// [AddPhotoTile], matching the Photos row in `ItemDetail.dc.html`.
class AttachmentGallery extends StatelessWidget {
  const AttachmentGallery({
    super.key,
    required this.attachments,
    required this.fileFor,
    required this.onAddPhoto,
    required this.onRemove,
  });

  final List<Attachment> attachments;
  final Future<File?> Function(Attachment attachment) fileFor;
  final Future<void> Function(bool fromCamera) onAddPhoto;
  final void Function(String id) onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kAttachmentThumbSize,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        itemCount: attachments.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.space2),
        itemBuilder: (context, index) {
          if (index == attachments.length) {
            return AddPhotoTile(onPick: onAddPhoto);
          }
          final Attachment attachment = attachments[index];
          return AttachmentThumb(
            attachment: attachment,
            fileFor: fileFor,
            onRemove: () => onRemove(attachment.id),
          );
        },
      ),
    );
  }
}
