package com.naiyo.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Listens for incoming FCM broadcasts so background/killed merchant booking
 * request notifications can open the Display Over Other Apps popup immediately
 * when SYSTEM_ALERT_WINDOW is granted. If permission is denied, nothing is
 * shown here and the user still opens the popup by tapping the notification
 * in the notification tray.
 */
class BookingRequestOverlayReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (MainActivity.isForeground) return
        if (!BookingRequestOverlayService.canDrawOverlays(context)) return

        val extras = intent.extras ?: return
        val data = mutableMapOf<String, String>()
        for (key in extras.keySet()) {
            val value = extras.get(key)
            if (value != null) {
                data[key] = value.toString()
            }
        }

        val title = listOf("gcm.notification.title", "title", "notificationTitle")
            .firstNotNullOfOrNull { data[it]?.takeIf(String::isNotBlank) }
            .orEmpty()
        val body = listOf("gcm.notification.body", "body", "message", "notificationBody")
            .firstNotNullOfOrNull { data[it]?.takeIf(String::isNotBlank) }
            .orEmpty()

        val prefs = context.getSharedPreferences(
            "FlutterSharedPreferences",
            Context.MODE_PRIVATE,
        )
        val userRole = prefs.getString("flutter.user_role", null)

        if (!BookingRequestPayload.isMerchantNewBookingRequest(data, title, body, userRole)) {
            return
        }

        val payload = BookingRequestPayload.fromBundle(extras) ?: return
        BookingRequestOverlayService.show(context, payload)
    }
}
