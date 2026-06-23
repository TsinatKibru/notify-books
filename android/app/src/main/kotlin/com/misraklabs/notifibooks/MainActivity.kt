package com.misraklabs.notifibooks

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.misraklabs.notifibooks/notifications"
    private var methodChannel: MethodChannel? = null
    
    private val notificationReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == "com.misraklabs.notifibooks.NOTIFICATION_RECEIVED") {
                val packageName = intent.getStringExtra("packageName") ?: ""
                val title = intent.getStringExtra("title") ?: ""
                val body = intent.getStringExtra("body") ?: ""
                
                // Log for debugging
                android.util.Log.d("NotifiBooks", "Notification received: $packageName - $title - $body")
                
                // Send to main app if channel is available
                methodChannel?.invokeMethod("onNotification", mapOf(
                    "packageName" to packageName,
                    "title" to title,
                    "body" to body
                ))
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "checkNotificationPermission" -> {
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
        
        // Register broadcast receiver
        val filter = IntentFilter("com.misraklabs.notifibooks.NOTIFICATION_RECEIVED")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(notificationReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(notificationReceiver, filter)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        try {
            unregisterReceiver(notificationReceiver)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
