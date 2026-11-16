import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show AttachmentParent;

part 'attachment.freezed.dart';

/// A photo attached to a list item or a transaction (a receipt). [storagePath]
/// is null until `AttachmentUploader` finishes uploading the file;
/// [localPath] is null until the file has been copied (just picked) or
/// downloaded (synced from the partner) onto this device.
@freezed
abstract class Attachment with _$Attachment {
  const factory Attachment({
    required String id,
    required AttachmentParent parentType,
    required String parentId,
    String? storagePath,
    String? localPath,
    required int width,
    required int height,
    required int position,
  }) = _Attachment;
}
