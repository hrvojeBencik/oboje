import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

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
  }) => _repository.updateItem(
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
}
