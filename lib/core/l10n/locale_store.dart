import 'dart:io';
import 'dart:ui' show Locale;

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Persists the user's language choice on this device: `null` means
/// "System" (follow the phone), otherwise a supported language.
///
/// A device preference, not account data: it is not synced and survives
/// sign-out.
abstract interface class LocaleStore {
  /// The saved language, or `null` (System) if none was saved or it cannot
  /// be read.
  Future<Locale?> read();

  /// Saves [locale]; `null` clears the choice (System).
  Future<void> write(Locale? locale);
}

/// [LocaleStore] backed by a small file in the app support directory.
/// `test` uses `FakeLocaleStore` instead, because `path_provider` needs a
/// platform channel.
@LazySingleton(as: LocaleStore, env: [Environment.prod])
class FileLocaleStore implements LocaleStore {
  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/locale');
  }

  @override
  Future<Locale?> read() async {
    try {
      final File file = await _file();
      if (!await file.exists()) return null;
      final String code = (await file.readAsString()).trim();
      return code.isEmpty ? null : Locale(code);
    } on Exception {
      return null;
    }
  }

  @override
  Future<void> write(Locale? locale) async {
    final File file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(locale?.languageCode ?? '', flush: true);
  }
}
