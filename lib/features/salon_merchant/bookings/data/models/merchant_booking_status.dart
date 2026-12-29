/// Tabs on the Salon Merchant Bookings screen.
enum MerchantBookingsTab { upcoming, requests, history, cancelled }

/// Lifecycle status of a salon booking from the barber/merchant perspective.
enum MerchantBookingStatus {
  pending,
  live,
  upcoming,
  completed,
  cancelled,
  noShow,
}
