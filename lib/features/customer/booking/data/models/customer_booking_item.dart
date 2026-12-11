import 'package:naiyo/features/customer/booking/data/models/booking_ticket.dart';

/// Lifecycle tabs shown on the customer Bookings screen.
enum CustomerBookingStatus {
  upcoming,
  completed,
  cancelled,
}

/// Customer booking entry displayed in the Upcoming, Completed, or Cancelled tabs.
class CustomerBookingItem {
  const CustomerBookingItem({
    required this.id,
    required this.serviceId,
    required this.dateTimeLabel,
    required this.studioId,
    required this.studioName,
    required this.address,
    required this.imageAsset,
    required this.serviceName,
    required this.barberName,
    required this.dateLabel,
    required this.timeSlot,
    required this.totalAmount,
    required this.remindMe,
    required this.status,
  });

  final String id;
  final String serviceId;
  final String dateTimeLabel;
  final String studioId;
  final String studioName;
  final String address;
  final String imageAsset;
  final String serviceName;
  final String barberName;
  final String dateLabel;
  final String timeSlot;
  final double totalAmount;
  final bool remindMe;
  final CustomerBookingStatus status;

  CustomerBookingItem copyWith({
    String? dateLabel,
    String? timeSlot,
    String? dateTimeLabel,
    bool? remindMe,
    CustomerBookingStatus? status,
  }) {
    return CustomerBookingItem(
      id: id,
      serviceId: serviceId,
      dateTimeLabel: dateTimeLabel ?? this.dateTimeLabel,
      studioId: studioId,
      studioName: studioName,
      address: address,
      imageAsset: imageAsset,
      serviceName: serviceName,
      barberName: barberName,
      dateLabel: dateLabel ?? this.dateLabel,
      timeSlot: timeSlot ?? this.timeSlot,
      totalAmount: totalAmount,
      remindMe: remindMe ?? this.remindMe,
      status: status ?? this.status,
    );
  }

  /// Converts this booking into a [BookingTicket] for viewing the QR E-Receipt.
  BookingTicket toTicket() {
    final cleanCode = serviceId.replaceFirst('#', '');
    return BookingTicket(
      bookingId: cleanCode,
      qrPayload: 'NAIYO|$cleanCode|$studioId|$serviceName|$barberName|$timeSlot',
      studioName: studioName,
      serviceName: serviceName,
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      barberName: barberName,
      totalAmount: totalAmount,
    );
  }
}
