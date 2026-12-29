package com.naiyo.app

import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import android.text.TextUtils
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Displays a floating booking request card over other apps using
 * SYSTEM_ALERT_WINDOW when the merchant has granted Display Over Other Apps.
 */
class BookingRequestOverlayService : Service() {
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_DISMISS) {
            removeOverlay()
            stopSelf()
            return START_NOT_STICKY
        }

        if (!canDrawOverlays(this)) {
            removeOverlay()
            stopSelf()
            return START_NOT_STICKY
        }

        val payloadJson = intent?.getStringExtra(BookingRequestPayload.EXTRA_PAYLOAD)
        val payload = BookingRequestPayload.fromJsonString(payloadJson)
        if (payload == null) {
            stopSelf()
            return START_NOT_STICKY
        }

        showOverlay(payload)
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        removeOverlay()
        super.onDestroy()
    }

    private fun showOverlay(payload: BookingRequestPayload) {
        removeOverlay()

        val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        windowManager = wm

        val root = buildOverlayView(payload)
        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            y = dp(40)
        }

        try {
            wm.addView(root, params)
            overlayView = root
        } catch (_: Exception) {
            overlayView = null
            stopSelf()
        }
    }

    private fun removeOverlay() {
        val view = overlayView ?: return
        try {
            windowManager?.removeView(view)
        } catch (_: Exception) {
            // View was already detached.
        }
        overlayView = null
    }

    private fun openAppWithAction(payload: BookingRequestPayload, action: String) {
        val launchIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(BookingRequestPayload.EXTRA_PAYLOAD, payload.toJsonString())
            putExtra(BookingRequestPayload.EXTRA_ACTION, action)
        }
        try {
            startActivity(launchIntent)
        } catch (_: Exception) {
            // Ignore launch failures on restricted backgrounds.
        }
        removeOverlay()
        stopSelf()
    }

    private fun buildOverlayView(payload: BookingRequestPayload): View {
        val outer = FrameLayout(this).apply {
            setPadding(dp(16), dp(8), dp(16), dp(8))
        }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(18), dp(16), dp(18), dp(16))
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(22).toFloat()
                setColor(COLOR_SURFACE)
                setStroke(dp(1), COLOR_WARNING_BORDER)
            }
            elevation = dp(12).toFloat()
            setOnClickListener {
                openAppWithAction(payload, BookingRequestPayload.ACTION_VIEW)
            }
        }

        // Top row: badge + booking code + close button
        val headerRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }

        val badge = TextView(this).apply {
            text = "New booking request"
            setTextColor(COLOR_WARNING)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            setPadding(dp(10), dp(4), dp(10), dp(4))
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(12).toFloat()
                setColor(COLOR_WARNING_BG)
            }
        }
        headerRow.addView(badge)

        val spacer = View(this)
        headerRow.addView(spacer, LinearLayout.LayoutParams(0, 0, 1f))

        val codeText = TextView(this).apply {
            text = payload.bookingCode
            setTextColor(COLOR_TEXT_SECONDARY)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            setPadding(dp(8), 0, dp(8), 0)
        }
        headerRow.addView(codeText)

        val closeBtn = TextView(this).apply {
            text = "✕"
            setTextColor(COLOR_TEXT_SECONDARY)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
            gravity = Gravity.CENTER
            minWidth = dp(28)
            minHeight = dp(28)
            setOnClickListener {
                removeOverlay()
                stopSelf()
            }
        }
        headerRow.addView(closeBtn)
        card.addView(headerRow)

        // Customer name
        val customerView = TextView(this).apply {
            text = payload.customerName
            setTextColor(COLOR_TEXT_PRIMARY)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 17f)
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            maxLines = 1
            ellipsize = TextUtils.TruncateAt.END
            setPadding(0, dp(10), 0, dp(2))
        }
        card.addView(customerView)

        // Stylist line
        val stylistView = TextView(this).apply {
            text = if (payload.needsStylistAssignment) {
                "Stylist: Any Stylist • Assign required"
            } else {
                "Stylist: ${payload.displayStylist}"
            }
            setTextColor(if (payload.needsStylistAssignment) COLOR_WARNING else COLOR_TEXT_SECONDARY)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12.5f)
            typeface = Typeface.create(
                Typeface.DEFAULT,
                if (payload.needsStylistAssignment) Typeface.BOLD else Typeface.NORMAL,
            )
            setPadding(0, 0, 0, dp(10))
        }
        card.addView(stylistView)

        // Details container
        val detailsBox = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(12), dp(10), dp(12), dp(10))
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(14).toFloat()
                setColor(COLOR_SAND_BG)
                setStroke(dp(1), COLOR_BORDER)
            }
        }
        detailsBox.addView(buildDetailRow("Service", payload.serviceName, emphasize = false))
        detailsBox.addView(buildVerticalGap(dp(6)))
        detailsBox.addView(buildDetailRow("Date & Time", payload.displayTimeLabel, emphasize = false))
        detailsBox.addView(buildVerticalGap(dp(6)))
        detailsBox.addView(buildDetailRow("Total Amount", payload.formattedPrice, emphasize = true))
        card.addView(detailsBox)

        card.addView(buildVerticalGap(dp(12)))

        // Primary action buttons row: Reject + Accept / Assign & Accept
        val actionRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
        }

        val rejectBtn = TextView(this).apply {
            text = "Reject"
            gravity = Gravity.CENTER
            setTextColor(COLOR_ERROR)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13.5f)
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            setPadding(dp(12), dp(11), dp(12), dp(11))
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(24).toFloat()
                setColor(COLOR_SURFACE)
                setStroke(dp(1), COLOR_ERROR)
            }
            setOnClickListener {
                openAppWithAction(payload, BookingRequestPayload.ACTION_REJECT)
            }
        }
        actionRow.addView(
            rejectBtn,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply {
                marginEnd = dp(8)
            },
        )

        val acceptBtn = TextView(this).apply {
            text = if (payload.needsStylistAssignment) "Assign & Accept" else "Accept"
            gravity = Gravity.CENTER
            setTextColor(COLOR_SURFACE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13.5f)
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            setPadding(dp(12), dp(11), dp(12), dp(11))
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = dp(24).toFloat()
                setColor(COLOR_PRIMARY)
            }
            setOnClickListener {
                openAppWithAction(payload, BookingRequestPayload.ACTION_ACCEPT)
            }
        }
        actionRow.addView(
            acceptBtn,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f),
        )
        card.addView(actionRow)

        // Secondary action: Propose New Time
        val proposeBtn = TextView(this).apply {
            text = "Propose New Time"
            gravity = Gravity.CENTER
            setTextColor(COLOR_PRIMARY)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            setPadding(dp(8), dp(10), dp(8), dp(4))
            setOnClickListener {
                openAppWithAction(payload, BookingRequestPayload.ACTION_PROPOSE)
            }
        }
        card.addView(
            proposeBtn,
            LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ),
        )

        outer.addView(
            card,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
            ),
        )
        return outer
    }

    private fun buildDetailRow(label: String, value: String, emphasize: Boolean): View {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        val labelView = TextView(this).apply {
            text = label
            setTextColor(COLOR_TEXT_SECONDARY)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
        }
        row.addView(labelView)

        val valueView = TextView(this).apply {
            text = value
            gravity = Gravity.END
            maxLines = 2
            ellipsize = TextUtils.TruncateAt.END
            setTextColor(if (emphasize) COLOR_PRIMARY else COLOR_TEXT_PRIMARY)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12.5f)
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        }
        row.addView(
            valueView,
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply {
                marginStart = dp(12)
            },
        )
        return row
    }

    private fun buildVerticalGap(heightPx: Int): View =
        View(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                heightPx,
            )
        }

    private fun dp(value: Int): Int =
        TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value.toFloat(),
            resources.displayMetrics,
        ).toInt()

    companion object {
        const val ACTION_SHOW = "com.naiyo.app.ACTION_SHOW_BOOKING_OVERLAY"
        const val ACTION_DISMISS = "com.naiyo.app.ACTION_DISMISS_BOOKING_OVERLAY"

        // NAIYO brand palette (mirrors AppColorConstants).
        private val COLOR_PRIMARY = Color.parseColor("#234EE0")
        private val COLOR_SURFACE = Color.parseColor("#FFFFFF")
        private val COLOR_SAND_BG = Color.parseColor("#F4F7FF")
        private val COLOR_BORDER = Color.parseColor("#DCE3F2")
        private val COLOR_TEXT_PRIMARY = Color.parseColor("#1A1A1E")
        private val COLOR_TEXT_SECONDARY = Color.parseColor("#6B6E75")
        private val COLOR_WARNING = Color.parseColor("#D9822B")
        private val COLOR_WARNING_BG = Color.parseColor("#FFF3E0")
        private val COLOR_WARNING_BORDER = Color.parseColor("#80D9822B")
        private val COLOR_ERROR = Color.parseColor("#D14343")

        fun canDrawOverlays(context: Context): Boolean {
            return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Settings.canDrawOverlays(context)
            } else {
                true
            }
        }

        fun show(context: Context, payload: BookingRequestPayload): Boolean {
            if (!canDrawOverlays(context)) return false
            val intent = Intent(context, BookingRequestOverlayService::class.java).apply {
                action = ACTION_SHOW
                putExtra(BookingRequestPayload.EXTRA_PAYLOAD, payload.toJsonString())
            }
            return try {
                context.startService(intent)
                true
            } catch (_: Exception) {
                false
            }
        }

        fun dismiss(context: Context) {
            val intent = Intent(context, BookingRequestOverlayService::class.java).apply {
                action = ACTION_DISMISS
            }
            try {
                context.startService(intent)
            } catch (_: Exception) {
                // Service may not be running.
            }
        }
    }
}
