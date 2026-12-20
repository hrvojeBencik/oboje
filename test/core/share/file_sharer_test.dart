import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/share/file_sharer.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  test('unavailable (Android cannot tell what was picked) counts as shared, '
      'not as a failure', () {
    expect(
      fileShareOutcomeFor(ShareResultStatus.unavailable),
      FileShareOutcome.shared,
    );
    expect(
      fileShareOutcomeFor(ShareResultStatus.success),
      FileShareOutcome.shared,
    );
    expect(
      fileShareOutcomeFor(ShareResultStatus.dismissed),
      FileShareOutcome.cancelled,
    );
  });
}
