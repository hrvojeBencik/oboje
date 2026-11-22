import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class UpdateItemUseCase {
  const UpdateItemUseCase(this._repository);

  final ListsRepository _repository;

  Future<void> call(
    String itemId, {
    String? text,
    String? description,
    String? url,
    DateTime? dueDate,
    bool clearDueDate = false,
    int? estimatedCost,
    bool clearEstimatedCost = false,
    String? assignedTo,
    bool clearAssignee = false,
  }) async {
    await _repository.updateItem(
      itemId,
      text: text,
      description: description,
      url: url,
      dueDate: dueDate,
      clearDueDate: clearDueDate,
      estimatedCost: estimatedCost,
      clearEstimatedCost: clearEstimatedCost,
      assignedTo: assignedTo,
      clearAssignee: clearAssignee,
    );
    Analytics.track(
      AnalyticsEvent.itemUpdated,
      props: <String, Object?>{
        'field': _field(
          text: text,
          description: description,
          url: url,
          dueDate: dueDate != null || clearDueDate,
          cost: estimatedCost != null || clearEstimatedCost,
          assignee: assignedTo != null || clearAssignee,
        ),
      },
    );
  }

  /// The detail field an edit touched, for [AnalyticsEvent.itemUpdated]
  /// (the item detail sheet saves one field at a time).
  static String _field({
    String? text,
    String? description,
    String? url,
    required bool dueDate,
    required bool cost,
    required bool assignee,
  }) {
    if (text != null) return 'text';
    if (description != null) return 'description';
    if (url != null) return 'url';
    if (dueDate) return 'due_date';
    if (cost) return 'cost';
    if (assignee) return 'assignee';
    return 'other';
  }
}
