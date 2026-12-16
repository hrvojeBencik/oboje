import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/config/app_config.dart';
import '../domain/scan_feedback.dart';
import '../domain/scan_feedback_repository.dart';

/// Saves what the user thinks of a scan result. Best effort: a failed save
/// (offline, signed out) is logged and dropped, never shown, because the
/// rating must never get in the way of saving the expense or the items.
@lazySingleton
class ScanFeedbackRecorder {
  ScanFeedbackRecorder(this._repository);

  final ScanFeedbackRepository _repository;

  /// Builds a new [ScanFeedback] for the scan [id] with the device details
  /// filled in.
  ScanFeedback create({
    required String id,
    required ScanKind kind,
    required ScanRating rating,
    String? outcome,
    int? items,
    String? locale,
  }) => ScanFeedback(
    id: id,
    kind: kind,
    rating: rating,
    outcome: outcome,
    items: items,
    platform: switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'ios',
      TargetPlatform.android => 'android',
      _ => defaultTargetPlatform.name,
    },
    locale: locale,
    appVersion: AppConfig.appVersion,
  );

  /// Records a tapped thumb: tracks `scan.rated` and saves [feedback].
  Future<void> rate(ScanFeedback feedback) {
    Analytics.track(
      AnalyticsEvent.scanRated,
      props: <String, Object?>{
        'kind': feedback.kind.name,
        'rating': feedback.rating.name,
        if (feedback.outcome != null) 'outcome': feedback.outcome,
      },
    );
    return _save(feedback);
  }

  /// Saves [feedback] again with [comment] (trimmed, capped at
  /// [ScanFeedback.maxCommentLength]). Returns the saved feedback.
  Future<ScanFeedback> comment(ScanFeedback feedback, String comment) async {
    String text = comment.trim();
    if (text.length > ScanFeedback.maxCommentLength) {
      text = text.substring(0, ScanFeedback.maxCommentLength);
    }
    final ScanFeedback updated = feedback.copyWith(comment: text);
    await _save(updated);
    return updated;
  }

  Future<void> _save(ScanFeedback feedback) async {
    try {
      await _repository.save(feedback);
    } catch (error) {
      debugPrint('ScanFeedbackRecorder: saving feedback failed: $error');
    }
  }
}
