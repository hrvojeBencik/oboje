package dev.hrvojebencik.oboje

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Shopping mode keeps the screen awake (lib/core/util/screen_awake.dart).
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "dev.hrvojebencik.oboje/screen_awake",
        ).setMethodCallHandler { call, result ->
            if (call.method == "set") {
                if (call.arguments as? Boolean == true) {
                    window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                } else {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                }
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        // Receipt and list scanning (lib/features/scan), see TextRecognition.kt.
        TextRecognition.register(this, flutterEngine.dartExecutor.binaryMessenger)
    }
}
