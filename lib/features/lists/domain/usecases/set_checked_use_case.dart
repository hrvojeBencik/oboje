import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class SetCheckedUseCase {
  const SetCheckedUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String itemId, bool checked) async {
    await _repository.setChecked(itemId, checked);
    Analytics.track(
      AnalyticsEvent.itemChecked,
      props: <String, Object?>{'checked': checked},
    );
  }
}
