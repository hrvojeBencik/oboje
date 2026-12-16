import 'package:injectable/injectable.dart';

import '../../features/scan/domain/scan_feedback.dart';
import '../../features/scan/domain/scan_feedback_repository.dart';

/// In-memory [ScanFeedbackRepository] for [Environment.test]; `prod` uses
/// `SupabaseScanFeedbackRepository`.
@LazySingleton(as: ScanFeedbackRepository, env: [Environment.test])
class FakeScanFeedbackRepository implements ScanFeedbackRepository {
  /// The saved rows, by id (a later save of the same id replaces it).
  final Map<String, ScanFeedback> rows = <String, ScanFeedback>{};

  /// How many times [save] was called.
  int saves = 0;

  /// When set, [save] throws it (simulates being offline).
  Object? failWith;

  @override
  Future<void> save(ScanFeedback feedback) async {
    saves++;
    if (failWith != null) throw failWith!;
    rows[feedback.id] = feedback;
  }
}
