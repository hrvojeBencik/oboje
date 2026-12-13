import 'package:injectable/injectable.dart';

import '../review/review_prompt_store.dart';

/// In-memory [ReviewPromptStore] for [Environment.test]; `prod` uses
/// `FileReviewPromptStore`, whose `path_provider` call has no handler under
/// plain `flutter_test`.
@LazySingleton(as: ReviewPromptStore, env: [Environment.test])
class FakeReviewPromptStore extends MemoryReviewPromptStore {}
