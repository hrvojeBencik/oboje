import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class MarkPurchasedUseCase {
  const MarkPurchasedUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String itemId, {required bool purchased}) async {
    await _repository.markPurchased(itemId, purchased: purchased);
    Analytics.track(
      AnalyticsEvent.itemPurchased,
      props: <String, Object?>{'purchased': purchased},
    );
  }
}
