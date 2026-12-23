package com.example.cawis

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.app.Notification
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

object NotificationEventBus {
    @Volatile
    var sink: EventChannel.EventSink? = null

    private val mainHandler = Handler(Looper.getMainLooper())

    fun post(context: android.content.Context, event: Map<String, Any>) {
        mainHandler.post {
            val target = sink
            if (target == null) {
                EncryptedNotificationQueue.add(context, event)
            } else {
                target.success(event)
            }
        }
    }
}

class NotificationCaptureService : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification) {
        if (sbn.packageName == packageName) return

        val extras = sbn.notification.extras
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        val text = (
            extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
                ?: extras.getCharSequence(Notification.EXTRA_TEXT)
        )?.toString().orEmpty()
        if (title.isBlank() && text.isBlank()) return
        val content = "$title $text"
        if (Regex(
                """\b(otp|one[- ]time (password|code)|verification|security code|auth(entication)? code|authentication|autentikasi|verifikasi|login code|kode (otp|verifikasi|keamanan)|pin|cvv|password)\b""",
                RegexOption.IGNORE_CASE,
            ).containsMatchIn(content)
        ) return
        if (!Regex(
                """\b(transaction|transaksi|purchase|pembelian|payment|pembayaran|transfer|debit|credit|received|diterima|spent|paid|bayar|top[ -]?up|withdraw|penarikan|refund|cashback)\b|(?:rp\.?|idr|[$€£])\s*\d""",
                RegexOption.IGNORE_CASE,
            ).containsMatchIn(content)
        ) return

        NotificationEventBus.post(
            applicationContext,
            mapOf(
                "id" to sbn.key,
                "packageName" to sbn.packageName,
                "title" to title,
                "text" to text,
                "receivedAt" to sbn.postTime,
            ),
        )
    }
}
