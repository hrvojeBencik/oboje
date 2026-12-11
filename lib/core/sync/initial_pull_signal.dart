import 'package:injectable/injectable.dart';

import '../db/app_database.dart';

/// Tells whether the first full pull of a partnership's data has finished on
/// this device. Until then the local database fills up table by table (a
/// fresh sign-in, a reinstall, joining a partner's space), so anything that
/// reacts to data changes, like budget alerts, must not treat what arrives as
/// news.
abstract interface class InitialPullSignal {
  Stream<bool> watchDone(String partnershipId);
}

@LazySingleton(as: InitialPullSignal)
class DriftInitialPullSignal implements InitialPullSignal {
  DriftInitialPullSignal(this._db);

  final AppDatabase _db;

  @override
  Stream<bool> watchDone(String partnershipId) =>
      _db.syncStateDao.watchInitialPullDone(partnershipId);
}
