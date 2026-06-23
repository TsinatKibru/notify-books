package com.misraklabs.notifibooks

import android.content.Intent
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log

class NotificationService : NotificationListenerService() {

    companion object {
        private const val TAG = "NotifiBooks"
        private const val CHANNEL = "com.misraklabs.notifibooks/notifications"
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        Log.d(TAG, "NotificationListenerService connected!")
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        super.onNotificationPosted(sbn)
        
        if (sbn == null) {
            Log.d(TAG, "Received null notification")
            return
        }

        val packageName = sbn.packageName
        Log.d(TAG, "=== NEW NOTIFICATION ===")
        Log.d(TAG, "Package: $packageName")
        
        val notification = sbn.notification
        if (notification == null) {
            Log.d(TAG, "Notification object is null")
            return
        }

        // Extract title and body
        val extras = notification.extras
        if (extras == null) {
            Log.d(TAG, "Notification extras is null")
            return
        }
        
        val title = extras.getCharSequence("android.title")?.toString() ?: ""
        val body = extras.getCharSequence("android.text")?.toString() ?: ""

        Log.d(TAG, "Title: $title")
        Log.d(TAG, "Body: $body")
        Log.d(TAG, "========================")

        // Only process if it has content
        if (title.isNotEmpty() || body.isNotEmpty()) {
            sendToFlutter(packageName, title, body)
        }
    }

    private fun sendToFlutter(packageName: String, title: String, body: String) {
        try {
            // Send data via broadcast
            val intent = Intent("com.misraklabs.notifibooks.NOTIFICATION_RECEIVED")
            intent.putExtra("packageName", packageName)
            intent.putExtra("title", title)
            intent.putExtra("body", body)
            sendBroadcast(intent)
            Log.d(TAG, "Broadcast sent to Flutter")
        } catch (e: Exception) {
            Log.e(TAG, "Error sending to Flutter: ${e.message}")
            e.printStackTrace()
        }
    }

    override fun onListenerDisconnected() {
        super.onListenerDisconnected()
        Log.d(TAG, "NotificationListenerService disconnected!")
    }
}
