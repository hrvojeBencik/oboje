import 'dart:math' as math;

import '../../../core/db/app_database.dart';
import '../../../core/db/converters.dart' show AttachmentParent;
import '../../../core/db/daos/attachments_dao.dart';

/// Small read-preparation helper for `AttachmentsDao`, used only by
/// [DriftAttachmentsRepository](repositories/drift_attachments_repository.dart)
/// and kept out of that file to stay within its line budget.
extension AttachmentsDaoX on AttachmentsDao {
  /// One past the highest current position among [type]/[parentId]'s
  /// attachments, or `0` when there are none yet.
  Future<int> nextPosition(AttachmentParent type, String parentId) async {
    final List<AttachmentRow> rows = await getForParent(type, parentId);
    return rows.isEmpty ? 0 : rows.map((r) => r.position).reduce(math.max) + 1;
  }
}
