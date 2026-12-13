import 'package:in_app_review/in_app_review.dart';
import 'package:injectable/injectable.dart';

/// Asks the operating system to show its own rating prompt. Behind an
/// interface so widget tests never reach the platform.
abstract interface class ReviewRequester {
  /// Whether this device can show the system prompt at all.
  Future<bool> isAvailable();

  /// Asks for the prompt. The system decides whether it actually appears
  /// (Apple shows it at most three times a year) and never says which.
  Future<void> request();
}

/// [ReviewRequester] backed by `in_app_review`: `SKStoreReviewController`
/// on iOS, the Play In-App Review API on Android.
@LazySingleton(as: ReviewRequester, env: [Environment.prod])
class InAppReviewRequester implements ReviewRequester {
  final InAppReview _review = InAppReview.instance;

  @override
  Future<bool> isAvailable() => _review.isAvailable();

  @override
  Future<void> request() => _review.requestReview();
}
