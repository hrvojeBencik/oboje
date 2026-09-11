import 'package:injectable/injectable.dart';

import '../repositories/partnership_repository.dart';

@injectable
class DisconnectPartnershipUseCase {
  const DisconnectPartnershipUseCase(this._repository);

  final PartnershipRepository _repository;

  Future<void> call() => _repository.disconnect();
}
