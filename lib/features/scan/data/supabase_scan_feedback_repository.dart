import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/scan_feedback.dart';
import '../domain/scan_feedback_repository.dart';

/// [ScanFeedbackRepository] on the `scan_feedback` table. Row-level security
/// lets a user write and read only their own rows; `user_id` defaults to
/// `auth.uid()` on the server.
@LazySingleton(as: ScanFeedbackRepository, env: [Environment.prod])
class SupabaseScanFeedbackRepository implements ScanFeedbackRepository {
  SupabaseScanFeedbackRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> save(ScanFeedback feedback) async {
    await _client.from('scan_feedback').upsert(<String, dynamic>{
      'id': feedback.id,
      'kind': feedback.kind.name,
      'rating': feedback.rating.name,
      'comment': feedback.comment,
      'outcome': feedback.outcome,
      'items': feedback.items,
      'platform': feedback.platform,
      'locale': feedback.locale,
      'app_version': feedback.appVersion,
    });
  }
}
