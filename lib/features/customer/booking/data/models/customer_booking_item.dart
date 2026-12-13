import 'package:naiyo/core/network/json_parsers.dart';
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

  factory CustomerBookingItem.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        parseJsonString(json['status'], 'upcoming').toLowerCase();
    final parsedStatus = switch (rawStatus) {
      'completed' => CustomerBookingStatus.completed,
      'cancelled' => CustomerBookingStatus.cancelled,
      _ => CustomerBookingStatus.upcoming,
    };

    final rawImage =
        parseJsonString(json['imageAsset'] ?? json['image_asset']);
    final code = parseJsonString(
      json['bookingCode'] ?? json['booking_code'] ?? json['serviceId'],
    );
    final displayServiceId = code.startsWith('#') ? code : '#$code';
    final dateLabel = parseJsonString(json['dateLabel'] ?? json['date_label']);
    final timeSlot = parseJsonString(json['timeSlot'] ?? json['time_slot']);
    final dateTimeLabel = parseJsonString(
      json['dateTimeLabel'] ?? json['date_time_label'],
      [dateLabel, timeSlot].where((s) => s.isNotEmpty).join(' - '),
    );

    return CustomerBookingItem(
      id: parseJsonString(json['id']),
      serviceId: displayServiceId == '#' ? '#NYO' : displayServiceId,
      dateTimeLabel: dateTimeLabel,
      studioId: parseJsonString(json['studioId'] ?? json['studio_id']),
      studioName: parseJsonString(
        json['studioName'] ?? json['studio_name'],
        'Naiyo Studio',
      ),
      address: parseJsonString(json['address']),
      imageAsset: rawImage.isNotEmpty
          ? rawImage
          : 'assets/images/home/studio_maison_noir.jpg',
      serviceName:
          parseJsonString(json['serviceName'] ?? json['service_name']),
      barberName: parseJsonString(
        json['barberName'] ?? json['barber_name'],
        'Any barber',
      ),
      dateLabel: dateLabel,
      timeSlot: timeSlot,
      totalAmount: parseJsonDouble(json['totalAmount'] ?? json['price']),
      remindMe: parseJsonBool(json['remindMe'] ?? json['remind_me']),
      status: parsedStatus,
    );
  }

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
