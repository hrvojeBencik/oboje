import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class RenameListUseCase {
  const RenameListUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(String listId, {required String name, String? icon}) async {
    await _repository.renameList(listId, name: name, icon: icon);
    Analytics.track(AnalyticsEvent.listRenamed);
  }
}
