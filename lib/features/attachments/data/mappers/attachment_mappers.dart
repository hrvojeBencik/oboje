/// Row -> entity mapping for the attachments feature, kept out of
/// `DriftAttachmentsRepository` to keep that file within its line budget.
library;

import '../../../../core/db/app_database.dart';
import '../../domain/entities/attachment.dart';

/// Extension on [AttachmentRow].
extension AttachmentRowMapper on AttachmentRow {
  Attachment toEntity() => Attachment(
    id: id,
    parentType: parentType,
    parentId: parentId,
    storagePath: storagePath,
    localPath: localPath,
    width: width,
    height: height,
    position: position,
  );
}
