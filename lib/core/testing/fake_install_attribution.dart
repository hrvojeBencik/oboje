import 'package:injectable/injectable.dart';

import '../attribution/install_attribution_store.dart';
import '../attribution/install_referrer_reader.dart';

/// In-memory [InstallAttributionStore] for [Environment.test]; `prod` uses
/// `FileInstallAttributionStore`, whose `path_provider` call has no handler
/// under plain `flutter_test`.
@LazySingleton(as: InstallAttributionStore, env: [Environment.test])
class FakeInstallAttributionStore extends MemoryInstallAttributionStore {}

/// [InstallReferrerReader] for tests: returns [referrer], or throws [error]
/// when set. Unsupported (like iOS) unless [supported] is set.
@LazySingleton(as: InstallReferrerReader, env: [Environment.test])
class FakeInstallReferrerReader implements InstallReferrerReader {
  String? referrer;
  Object? error;
  bool supported = false;
  int reads = 0;

  @override
  bool get isSupported => supported;

  @override
  Future<String?> read() async {
    reads++;
    final Object? e = error;
    if (e != null) throw e;
    return referrer;
  }
}
