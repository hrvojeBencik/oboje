import 'dart:ui' show Rect;

import 'package:injectable/injectable.dart';
import 'package:share_plus/share_plus.dart';

/// Outcome of sharing an exported file through the system share sheet.
enum FileShareOutcome { shared, cancelled, failed }

/// Opens the system share sheet for a local file. Behind an interface so
/// widget and unit tests never hit the platform.
abstract class FileSharer {
  /// Shares the file at [path]. [origin] is the on-screen rect the share
  /// popover anchors to on iPad.
  Future<FileShareOutcome> shareFile(
    String path, {
    String? mimeType,
    String? subject,
    Rect? origin,
  });
}

/// Maps the plugin's result. `unavailable` is not a failure: on Android (and
/// other platforms that cannot report the outcome) the sheet did open, we just
/// do not know what the user picked. Real failures throw and are caught by the
/// caller.
FileShareOutcome fileShareOutcomeFor(ShareResultStatus status) =>
    switch (status) {
      ShareResultStatus.success => FileShareOutcome.shared,
      ShareResultStatus.dismissed => FileShareOutcome.cancelled,
      ShareResultStatus.unavailable => FileShareOutcome.shared,
    };

@LazySingleton(as: FileSharer, env: [Environment.prod])
class SharePlusFileSharer implements FileSharer {
  @override
  Future<FileShareOutcome> shareFile(
    String path, {
    String? mimeType,
    String? subject,
    Rect? origin,
  }) async {
    try {
      final ShareResult result = await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(path, mimeType: mimeType)],
          subject: subject,
          sharePositionOrigin: origin,
        ),
      );
      return fileShareOutcomeFor(result.status);
    } on Object {
      return FileShareOutcome.failed;
    }
  }
}
