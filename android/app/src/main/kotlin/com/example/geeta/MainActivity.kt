package com.example.geeta

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        // لازم يكون نفس الاسم بالضبط بجهة Dart
        private const val CHANNEL = "com.example.geeta/security"
        private const val METHOD_IS_ROOTED = "isDeviceRooted"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val rootChecker = RootChecker(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    METHOD_IS_ROOTED -> {
                        try {
                            result.success(rootChecker.isDeviceRooted())
                        } catch (e: Exception) {
                            result.error("ROOT_CHECK_FAILED", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}