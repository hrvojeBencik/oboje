import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show CategoryKind;
import '../entities/category.dart';
import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class AddCategoryUseCase {
  const AddCategoryUseCase(this._repository);

  final FinanceRepository _repository;

  Future<Category> call({
    required String name,
    required String icon,
    required String color,
    required CategoryKind kind,
  }) async {
    final Category result = await _repository.addCategory(
      name: name,
      icon: icon,
      color: color,
      kind: kind,
    );
    Analytics.track(
      AnalyticsEvent.categoryCreated,
      props: <String, Object?>{'kind': kind.name},
    );
    return result;
  }
}
