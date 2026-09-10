import 'package:drift/drift.dart';

import '../converters.dart';
import 'synced_table.dart';

/// A photo attached to either a list item or a transaction.
@DataClassName('AttachmentRow')
class Attachments extends Table with SyncedColumns {
  TextColumn get parentType => text().map(attachmentParentConverter)();
  TextColumn get parentId => text()();

  /// Null until the file has been uploaded to remote storage.
  TextColumn get storagePath => text().nullable()();

  /// Device-only path; never synced.
  TextColumn get localPath => text().nullable()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get position => integer()();
}
