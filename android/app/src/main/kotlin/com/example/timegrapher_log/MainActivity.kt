package com.example.timegrapher_log

import android.content.Intent
import android.os.Build
import android.provider.AlarmClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "timegrapher_log/clock_timer"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                // Asks the phone's Clock app to start a timer: it then shows
                // its own countdown in the status bar and rings at the end.
                "setTimer" -> {
                    val seconds = call.argument<Int>("seconds") ?: 0
                    val label = call.argument<String>("label") ?: ""
                    val intent = Intent(AlarmClock.ACTION_SET_TIMER)
                        .putExtra(AlarmClock.EXTRA_LENGTH, seconds)
                        .putExtra(AlarmClock.EXTRA_MESSAGE, label)
                        .putExtra(AlarmClock.EXTRA_SKIP_UI, true)
                    try {
                        if (intent.resolveActivity(packageManager) == null) {
                            result.error("no_app", "no Clock app can set a timer", null)
                        } else {
                            startActivity(intent)
                            result.success("ok")
                        }
                    } catch (e: Exception) {
                        result.error("failed", e.message ?: e.toString(), null)
                    }
                }
                // Best effort: not every Clock app supports dismissing.
                "dismissTimer" -> {
                    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
                        result.success("unsupported")
                    } else {
                        val intent = Intent(AlarmClock.ACTION_DISMISS_TIMER)
                        try {
                            if (intent.resolveActivity(packageManager) == null) {
                                result.success("unsupported")
                            } else {
                                startActivity(intent)
                                result.success("ok")
                            }
                        } catch (e: Exception) {
                            result.success("failed")
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
