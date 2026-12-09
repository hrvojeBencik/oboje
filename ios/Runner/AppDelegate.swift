import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // flutter_local_notifications: lets the plugin present notifications
    // while the app is in the foreground and route taps back into Dart
    // (NotificationTapRouter, lib/core/notifications/notification_tap_router.dart)
    // — see the plugin's README "iOS setup" section.
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // Shopping mode keeps the screen awake (lib/core/util/screen_awake.dart).
    let screenAwake = FlutterMethodChannel(
      name: "dev.hrvojebencik.oboje/screen_awake",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    screenAwake.setMethodCallHandler { call, result in
      if call.method == "set", let on = call.arguments as? Bool {
        UIApplication.shared.isIdleTimerDisabled = on
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    // Receipt and list scanning (lib/features/scan): on-device text
    // recognition with Apple Vision, see TextRecognition.swift.
    TextRecognitionChannel.register(messenger: engineBridge.applicationRegistrar.messenger())
  }
}
