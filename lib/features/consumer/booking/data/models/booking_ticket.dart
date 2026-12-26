/// Confirmed booking receipt with unique ID and QR code payload for barber check-in.
class BookingTicket {
  const BookingTicket({
    required this.bookingId,
    required this.qrPayload,
    required this.studioName,
    required this.serviceName,
    required this.dateLabel,
    required this.timeSlot,
    required this.barberName,
    required this.totalAmount,
    this.address = '',
  });

  final String bookingId;
  final String qrPayload;
  final String studioName;
  final String serviceName;
  final String dateLabel;
  final String timeSlot;
  final String barberName;
  final double totalAmount;
  final String address;
}
