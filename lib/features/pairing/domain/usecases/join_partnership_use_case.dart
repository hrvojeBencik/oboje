import 'package:injectable/injectable.dart';

import '../entities/partnership.dart';
import '../repositories/partnership_repository.dart';

@injectable
class JoinPartnershipUseCase {
  const JoinPartnershipUseCase(this._repository);

  final PartnershipRepository _repository;

  Future<Partnership> call(String code, {bool bringData = false}) =>
      _repository.join(code, bringData: bringData);
}
