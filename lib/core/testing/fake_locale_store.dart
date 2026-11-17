import 'dart:ui' show Locale;

import 'package:injectable/injectable.dart';

import '../l10n/locale_store.dart';

/// In-memory [LocaleStore] for [Environment.test]; `prod` uses
/// `FileLocaleStore`, whose `path_provider` call has no handler under
/// plain `flutter_test`.
@LazySingleton(as: LocaleStore, env: [Environment.test])
class FakeLocaleStore implements LocaleStore {
  Locale? saved;

  @override
  Future<Locale?> read() async => saved;

  @override
  Future<void> write(Locale? locale) async => saved = locale;
}
