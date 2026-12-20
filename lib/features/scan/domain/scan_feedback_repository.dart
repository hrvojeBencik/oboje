import 'scan_feedback.dart';

/// Stores [ScanFeedback] on the server for analysis.
abstract interface class ScanFeedbackRepository {
  /// Inserts [feedback], or replaces the row with the same id (a changed
  /// thumb or an added comment).
  Future<void> save(ScanFeedback feedback);
}
