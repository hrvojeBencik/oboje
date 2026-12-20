import 'dart:ui' show Rect;

import 'package:injectable/injectable.dart';

import '../share/file_sharer.dart';

/// One `FileSharer.shareFile` invocation recorded by [FakeFileSharer].
class SharedFileRecord {
  const SharedFileRecord({
    required this.path,
    this.mimeType,
    this.subject,
    this.origin,
  });

  final String path;
  final String? mimeType;
  final String? subject;
  final Rect? origin;
}

/// In-memory [FileSharer] for [Environment.test].
@LazySingleton(as: FileSharer, env: [Environment.test])
class FakeFileSharer implements FileSharer {
  final List<SharedFileRecord> shared = <SharedFileRecord>[];

  FileShareOutcome nextOutcome = FileShareOutcome.shared;

  @override
  Future<FileShareOutcome> shareFile(
    String path, {
    String? mimeType,
    String? subject,
    Rect? origin,
  }) async {
    shared.add(
      SharedFileRecord(
        path: path,
        mimeType: mimeType,
        subject: subject,
        origin: origin,
      ),
    );
    return nextOutcome;
  }
}
