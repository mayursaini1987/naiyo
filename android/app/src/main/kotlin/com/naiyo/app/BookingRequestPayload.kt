package com.naiyo.app

import android.content.Intent
import android.os.Bundle
import org.json.JSONObject

/**
 * Normalized payload for a merchant booking request notification used across
 * the Display Over Other Apps overlay card and the Flutter popup dialog.
 */
data class BookingRequestPayload(
    val bookingId: String,
    val bookingCode: String,
    val customerName: String,
    val serviceName: String,
    val serviceCategory: String,
    val barberName: String,
    val dateLabel: String,
    val timeSlot: String,
    val timeLabel: String,
    val price: Double,
    val title: String,
    val body: String,
    val rawDataJson: String,
) {
    val needsStylistAssignment: Boolean
        get() {
            val normalized = barberName.trim().lowercase()
            return normalized.isEmpty() ||
                normalized == "any" ||
                normalized == "any stylist" ||
                normalized == "any barber" ||
                normalized == "unassigned"
        }

    val displayStylist: String
        get() = if (needsStylistAssignment) "Any Stylist" else barberName.trim()

    val displayTimeLabel: String
        get() {
            if (timeLabel.isNotBlank()) return timeLabel
            val parts = listOf(dateLabel.trim(), timeSlot.trim()).filter { it.isNotEmpty() }
            return if (parts.isNotEmpty()) parts.joinToString(" · ") else "See details"
        }

    val formattedPrice: String
        get() {
            if (price <= 0.0) return "—"
            return if (price % 1.0 == 0.0) {
                "₹${price.toInt()}"
            } else {
                "₹${String.format(java.util.Locale.ROOT, "%.2f", price)}"
            }
        }

    fun toJsonString(): String {
        val obj = JSONObject()
        obj.put("bookingId", bookingId)
        obj.put("bookingCode", bookingCode)
        obj.put("customerName", customerName)
        obj.put("serviceName", serviceName)
        obj.put("serviceCategory", serviceCategory)
        obj.put("barberName", barberName)
        obj.put("dateLabel", dateLabel)
        obj.put("timeSlot", timeSlot)
        obj.put("timeLabel", timeLabel)
        obj.put("price", price)
        obj.put("title", title)
        obj.put("body", body)
        obj.put("rawDataJson", rawDataJson)
        return obj.toString()
    }

    companion object {
        const val ACTION_VIEW = "view"
        const val ACTION_ACCEPT = "accept"
        const val ACTION_REJECT = "reject"
        const val ACTION_PROPOSE = "propose"

        const val EXTRA_PAYLOAD = "com.naiyo.app.EXTRA_BOOKING_REQUEST_PAYLOAD"
        const val EXTRA_ACTION = "com.naiyo.app.EXTRA_BOOKING_REQUEST_ACTION"

        fun fromJsonString(json: String?): BookingRequestPayload? {
            if (json.isNullOrBlank()) return null
            return try {
                val obj = JSONObject(json)
                val map = mutableMapOf<String, String>()
                val keys = obj.keys()
                while (keys.hasNext()) {
                    val key = keys.next()
                    if (!obj.isNull(key)) {
                        map[key] = obj.optString(key, "")
                    }
                }
                fromMap(
                    data = map,
                    title = obj.optString("title", ""),
                    body = obj.optString("body", ""),
                    rawDataJson = obj.optString("rawDataJson", json),
                )
            } catch (_: Exception) {
                null
            }
        }

        fun fromIntent(intent: Intent?): BookingRequestPayload? {
            val extras = intent?.extras ?: return null
            val directJson = extras.getString(EXTRA_PAYLOAD)
            if (!directJson.isNullOrBlank()) {
                return fromJsonString(directJson)
            }
            return fromBundle(extras)
        }

        fun fromBundle(extras: Bundle): BookingRequestPayload? {
            val data = mutableMapOf<String, String>()
            for (key in extras.keySet()) {
                val value = extras.get(key)
                if (value != null) {
                    data[key] = value.toString()
                }
            }
            val title = firstNonBlank(
                data,
                "gcm.notification.title",
                "title",
                "notificationTitle",
            )
            val body = firstNonBlank(
                data,
                "gcm.notification.body",
                "body",
                "message",
                "notificationBody",
            )
            val rawObj = JSONObject()
            for ((k, v) in data) {
                rawObj.put(k, v)
            }
            return fromMap(data, title, body, rawObj.toString())
        }

        fun fromMap(
            data: Map<String, String>,
            title: String = "",
            body: String = "",
            rawDataJson: String = "{}",
        ): BookingRequestPayload {
            val bookingId = firstNonBlank(
                data,
                "bookingId",
                "booking_id",
                "id",
                "requestId",
                "request_id",
            )
            val bookingCode = firstNonBlank(
                data,
                "bookingCode",
                "booking_code",
                "code",
                "serviceId",
                "service_id",
            ).ifBlank { if (bookingId.isNotBlank()) "#$bookingId" else "NEW" }
            val customerName = firstNonBlank(
                data,
                "customerName",
                "customer_name",
                "clientName",
                "client_name",
                "userName",
                "user_name",
                "customer",
            ).ifBlank { "New Client" }
            val serviceName = firstNonBlank(
                data,
                "serviceName",
                "service_name",
                "services",
                "service",
            ).ifBlank { body.ifBlank { "Booking request" } }
            val serviceCategory = firstNonBlank(
                data,
                "serviceCategory",
                "service_category",
                "category",
            )
            val barberName = firstNonBlank(
                data,
                "barberName",
                "barber_name",
                "stylistName",
                "stylist_name",
                "stylist",
            )
            val dateLabel = firstNonBlank(
                data,
                "dateLabel",
                "date_label",
                "bookingDate",
                "booking_date",
                "date",
            )
            val timeSlot = firstNonBlank(
                data,
                "timeSlot",
                "time_slot",
                "bookingTime",
                "booking_time",
                "slot",
                "time",
            )
            val timeLabel = firstNonBlank(
                data,
                "timeLabel",
                "time_label",
                "dateTimeLabel",
                "date_time_label",
                "scheduledLabel",
                "scheduled_label",
            )
            val priceRaw = firstNonBlank(
                data,
                "price",
                "totalAmount",
                "total_amount",
                "amount",
            ).replace("₹", "").replace(",", "").trim()
            val price = priceRaw.toDoubleOrNull() ?: 0.0

            return BookingRequestPayload(
                bookingId = bookingId,
                bookingCode = bookingCode,
                customerName = customerName,
                serviceName = serviceName,
                serviceCategory = serviceCategory,
                barberName = barberName,
                dateLabel = dateLabel,
                timeSlot = timeSlot,
                timeLabel = timeLabel,
                price = price,
                title = title,
                body = body,
                rawDataJson = rawDataJson,
            )
        }

        fun isMerchantNewBookingRequest(
            data: Map<String, String>,
            title: String,
            body: String,
            userRole: String?,
        ): Boolean {
            val normalizedRole = userRole?.trim()?.lowercase()
            if (!normalizedRole.isNullOrEmpty() && normalizedRole != "merchant") {
                return false
            }

            val keys = listOf(
                "event",
                "eventType",
                "event_type",
                "type",
                "notificationType",
                "notification_type",
                "action",
                "status",
                "bookingStatus",
                "booking_status",
            )
            val rawValues = keys.mapNotNull { key ->
                data[key]?.trim()?.lowercase()?.takeIf { it.isNotEmpty() }
            }

            val nonNewKeywords = listOf(
                "accept",
                "reject",
                "declin",
                "cancel",
                "propos",
                "reschedul",
                "confirm",
                "complet",
                "paid",
                "payment",
            )
            if (rawValues.any { value -> nonNewKeywords.any { value.contains(it) } }) {
                return false
            }

            if (rawValues.any { value ->
                    value.contains("booking_request") ||
                        value.contains("new_booking") ||
                        value.contains("newbooking") ||
                        value.contains("request_received") ||
                        value.contains("booking_created") ||
                        value == "booking_requested" ||
                        value == "new_request" ||
                        value == "pending" ||
                        value == "request"
                }
            ) {
                return true
            }

            val text = "$title $body".lowercase()
            val nonNewText = Regex(
                """\b(accepted|rejected|declined|cancelled|canceled|proposed|rescheduled|completed|confirmed|paid)\b""",
            )
            if (nonNewText.containsMatchIn(text)) return false
            return text.contains("new booking") ||
                ((text.contains("booking") || text.contains("appointment")) &&
                    text.contains("request") &&
                    (text.contains("new") || text.contains("received")))
        }

        private fun firstNonBlank(data: Map<String, String>, vararg keys: String): String {
            for (key in keys) {
                val value = data[key]?.trim()
                if (!value.isNullOrEmpty()) return value
            }
            return ""
        }
    }
}
