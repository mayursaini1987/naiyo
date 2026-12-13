/// Domain entity representing an active timed grooming session synced via QR.
class ServiceSession {
  const ServiceSession({
    required this.bookingId,
    required this.serviceName,
    required this.chairLabel,
    required this.barberName,
    required this.studioName,
    required this.paidAmount,
    required this.totalMinutes,
    required this.remainingSeconds,
    required this.qrPayload,
    this.isInChair = true,
  });

  final String bookingId;
  final String serviceName;
  final String chairLabel;
  final String barberName;
  final String studioName;
  final double paidAmount;
  final int totalMinutes;
  final int remainingSeconds;
  final String qrPayload;
  final bool isInChair;

  int get totalSeconds => totalMinutes * 60;

  double get progress {
    if (totalSeconds <= 0) return 0;
    final elapsed = totalSeconds - remainingSeconds;
    return (elapsed / totalSeconds).clamp(0.0, 1.0);
  }

  ServiceSession copyWith({
    int? remainingSeconds,
    bool? isInChair,
  }) {
    return ServiceSession(
      bookingId: bookingId,
      serviceName: serviceName,
      chairLabel: chairLabel,
      barberName: barberName,
      studioName: studioName,
      paidAmount: paidAmount,
      totalMinutes: totalMinutes,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      qrPayload: qrPayload,
      isInChair: isInChair ?? this.isInChair,
    );
  }
}
