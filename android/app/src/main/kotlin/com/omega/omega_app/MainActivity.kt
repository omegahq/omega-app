package com.omega.omega_app

import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hides the status and navigation bars for demo mode, and puts them back.
 *
 * This exists because on Android 15 and 16, with the app targeting SDK 36,
 * Flutter's own SystemUiMode calls are ignored: the system keeps the app
 * edge-to-edge and there is no Flutter-side opt out. WindowInsetsController is
 * the platform API that still hides the bars, so the Dart side in
 * lib/core/platform/system_ui.dart asks this channel first and only falls back
 * to the Flutter call when the channel is absent.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "omega/system_ui")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hide" -> {
                        setSystemBars(visible = false)
                        result.success(true)
                    }
                    "show" -> {
                        setSystemBars(visible = true)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun setSystemBars(visible: Boolean) {
        val controller = WindowCompat.getInsetsController(window, window.decorView)
        // A swipe from an edge reveals the bars for a moment, then they slide
        // away again, which is what a full-screen capture needs.
        controller.systemBarsBehavior =
            WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        if (visible) {
            controller.show(WindowInsetsCompat.Type.systemBars())
        } else {
            controller.hide(WindowInsetsCompat.Type.systemBars())
        }
    }
}
