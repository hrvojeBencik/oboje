import 'package:injectable/injectable.dart';

import '../entities/list_item.dart';
import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class AddItemUseCase {
  const AddItemUseCase(this._repository);

  final ListsRepository _repository;

  Future<ListItem> call(String listId, String text) async {
    final ListItem result = await _repository.addItem(listId, text);
    Analytics.track(AnalyticsEvent.itemAdded);
    return result;
  }
}
