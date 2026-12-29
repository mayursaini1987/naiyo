package com.naiyo.app

import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var bookingRequestPlayer: MediaPlayer? = null
    private var overlayChannel: MethodChannel? = null
    private var pendingOverlayEvent: Map<String, String>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureBookingRequestIntent(intent, dispatchIfReady = false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureBookingRequestIntent(intent, dispatchIfReady = true)
    }

    override fun onResume() {
        super.onResume()
        isForeground = true
        BookingRequestOverlayService.dismiss(this)
    }

    override fun onPause() {
        isForeground = false
        super.onPause()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SOUND_CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> {
                    try {
                        playBookingRequestSound()
                        result.success(null)
                    } catch (error: Exception) {
                        result.error("PLAY_FAILED", error.message, null)
                    }
                }
                "stop" -> {
                    stopBookingRequestSound()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        overlayChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            OVERLAY_CHANNEL_NAME,
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "canDrawOverlays" -> {
                        result.success(BookingRequestOverlayService.canDrawOverlays(this@MainActivity))
                    }
                    "requestOverlayPermission" -> {
                        val granted = BookingRequestOverlayService.canDrawOverlays(this@MainActivity)
                        if (!granted && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            try {
                                val intent = Intent(
                                    Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                    Uri.parse("package:$packageName"),
                                ).apply {
                                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                                }
                                startActivity(intent)
                            } catch (_: Exception) {
                                // Fallback to general overlay settings page if package URI fails.
                                try {
                                    startActivity(
                                        Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION).apply {
                                            flags = Intent.FLAG_ACTIVITY_NEW_TASK
                                        },
                                    )
                                } catch (_: Exception) {
                                    // Device does not expose overlay settings screen.
                                }
                            }
                        }
                        result.success(granted)
                    }
                    "showOverlay" -> {
                        val payloadJson = call.argument<String>("payload")
                        val payload = BookingRequestPayload.fromJsonString(payloadJson)
                        val shown = if (payload != null) {
                            BookingRequestOverlayService.show(this@MainActivity, payload)
                        } else {
                            false
                        }
                        result.success(shown)
                    }
                    "dismissOverlay" -> {
                        BookingRequestOverlayService.dismiss(this@MainActivity)
                        result.success(null)
                    }
                    "consumePendingPayload" -> {
                        val pending = pendingOverlayEvent
                        pendingOverlayEvent = null
                        result.success(pending)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun captureBookingRequestIntent(intent: Intent?, dispatchIfReady: Boolean) {
        if (intent == null) return
        val hasExplicitPayload =
            intent.hasExtra(BookingRequestPayload.EXTRA_PAYLOAD) ||
                intent.hasExtra(BookingRequestPayload.EXTRA_ACTION)
        val payload = if (hasExplicitPayload) {
            BookingRequestPayload.fromIntent(intent)
        } else {
            val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
            val role = prefs.getString("flutter.user_role", null)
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
            if (BookingRequestPayload.isMerchantNewBookingRequest(data, title, body, role)) {
                BookingRequestPayload.fromBundle(extras)
            } else {
                null
            }
        } ?: return

        val action = intent.getStringExtra(BookingRequestPayload.EXTRA_ACTION)
            ?.takeIf { it.isNotBlank() }
            ?: BookingRequestPayload.ACTION_VIEW

        val event = mapOf(
            "payload" to payload.toJsonString(),
            "action" to action,
        )
        BookingRequestOverlayService.dismiss(this)
        if (dispatchIfReady && overlayChannel != null) {
            overlayChannel?.invokeMethod("onOverlayPayload", event)
        } else {
            pendingOverlayEvent = event
        }
    }

    private fun playBookingRequestSound() {
        stopBookingRequestSound()
        val player = MediaPlayer.create(this, R.raw.booking_request)
            ?: throw IllegalStateException("Unable to load booking_request tone")
        player.setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        player.setOnCompletionListener { completed ->
            completed.release()
            if (bookingRequestPlayer === completed) {
                bookingRequestPlayer = null
            }
        }
        bookingRequestPlayer = player
        player.start()
    }

    private fun stopBookingRequestSound() {
        bookingRequestPlayer?.let { player ->
            try {
                if (player.isPlaying) {
                    player.stop()
                }
            } catch (_: IllegalStateException) {
                // Player was already released.
            }
            player.release()
        }
        bookingRequestPlayer = null
    }

    override fun onDestroy() {
        stopBookingRequestSound()
        overlayChannel = null
        super.onDestroy()
    }

    companion object {
        private const val SOUND_CHANNEL_NAME = "com.naiyo.app/booking_request_sound"
        private const val OVERLAY_CHANNEL_NAME = "com.naiyo.app/booking_request_overlay"

        @Volatile
        var isForeground: Boolean = false
            private set
    }
}
