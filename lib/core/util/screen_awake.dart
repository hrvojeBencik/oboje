import 'package:flutter/services.dart';

/// Keeps the screen from dimming and locking while a screen like shopping
/// mode is open, through the platform's own switch (iOS
/// `isIdleTimerDisabled`, Android `FLAG_KEEP_SCREEN_ON`) over a small
/// method channel, so no wakelock package is needed. Failures (tests,
/// platforms without the handler) are ignored: the screen just sleeps as
/// usual.
abstract final class ScreenAwake {
  static const MethodChannel _channel = MethodChannel(
    'dev.hrvojebencik.oboje/screen_awake',
  );

  static Future<void> set({required bool on}) async {
    try {
      await _channel.invokeMethod<void>('set', on);
    } on MissingPluginException {
      // No native handler: nothing to do.
    } on PlatformException {
      // Best effort only.
    }
  }
}
