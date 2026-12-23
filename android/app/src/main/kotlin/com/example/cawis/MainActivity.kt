package com.example.cawis

import android.content.ComponentName
import android.content.Intent
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.cawis/notification_access",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasAccess" -> result.success(hasNotificationAccess())
                "pending" -> result.success(EncryptedNotificationQueue.pending(applicationContext))
                "ackPending" -> {
                    val ids = call.arguments as? List<*> ?: emptyList<Any>()
                    EncryptedNotificationQueue.acknowledge(
                        applicationContext,
                        ids.filterIsInstance<String>(),
                    )
                    result.success(null)
                }
                "openSettings" -> {
                    try {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("settings_unavailable", error.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.cawis/notification_events",
        ).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    NotificationEventBus.sink = events
                }

                override fun onCancel(arguments: Any?) {
                    NotificationEventBus.sink = null
                }
            },
        )
    }

    private fun hasNotificationAccess(): Boolean {
        val listeners = Settings.Secure.getString(
            contentResolver,
            "enabled_notification_listeners",
        ) ?: return false
        val expected = ComponentName(this, NotificationCaptureService::class.java)
        return listeners.split(':').any {
            ComponentName.unflattenFromString(it) == expected
        }
    }
}
