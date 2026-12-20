import 'package:injectable/injectable.dart';

import '../review/review_requester.dart';

/// [ReviewRequester] for [Environment.test]: counts requests and never
/// reaches the platform.
@LazySingleton(as: ReviewRequester, env: [Environment.test])
class FakeReviewRequester implements ReviewRequester {
  bool available = true;
  int requests = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> request() async => requests++;
}
