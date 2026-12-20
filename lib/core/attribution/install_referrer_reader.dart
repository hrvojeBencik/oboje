import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:play_install_referrer/play_install_referrer.dart';

/// Reads the raw install referrer the store recorded for this install.
/// Behind an interface so tests never reach the platform.
abstract interface class InstallReferrerReader {
  /// Whether this platform can ever give a referrer. False on iOS: the App
  /// Store keeps campaign (`ct`) data in App Store Connect only.
  bool get isSupported;

  /// The referrer string (for example `utm_source=instagram&...`), or null
  /// when the install had none. Throws when the store could not be asked
  /// (Play Store missing, timed out), so the caller can try again later.
  Future<String?> read();
}

/// [InstallReferrerReader] backed by the Play Install Referrer API.
@LazySingleton(as: InstallReferrerReader, env: [Environment.prod])
class PlayInstallReferrerReader implements InstallReferrerReader {
  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<String?> read() async {
    if (!isSupported) return null;
    final ReferrerDetails details = await PlayInstallReferrer.installReferrer;
    return details.installReferrer;
  }
}
