import 'package:injectable/injectable.dart';

import '../entities/partnership.dart';
import '../repositories/partnership_repository.dart';

@injectable
class CreatePartnershipUseCase {
  const CreatePartnershipUseCase(this._repository);

  final PartnershipRepository _repository;

  Future<Partnership> call({required String currency}) =>
      _repository.create(currency: currency);
}
