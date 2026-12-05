import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_ticket.dart';
import 'package:naiyo/features/customer/booking/domain/repositories/customer_booking_repository.dart';

final class ConfirmBookingParams {
  const ConfirmBookingParams({
    required this.studioId,
    required this.studioName,
    required this.serviceId,
    required this.serviceName,
    required this.dateLabel,
    required this.timeSlot,
    required this.barberId,
    required this.barberName,
    required this.totalAmount,
  });

  final String studioId;
  final String studioName;
  final String serviceId;
  final String serviceName;
  final String dateLabel;
  final String timeSlot;
  final String barberId;
  final String barberName;
  final double totalAmount;
}

class ConfirmBookingUseCase
    implements UseCase<BookingTicket, ConfirmBookingParams> {
  const ConfirmBookingUseCase(this._repository);

  final CustomerBookingRepository _repository;

  @override
  Future<Result<BookingTicket>> call(ConfirmBookingParams params) {
    return _repository.confirmBooking(
      studioId: params.studioId,
      studioName: params.studioName,
      serviceId: params.serviceId,
      serviceName: params.serviceName,
      dateLabel: params.dateLabel,
      timeSlot: params.timeSlot,
      barberId: params.barberId,
      barberName: params.barberName,
      totalAmount: params.totalAmount,
    );
  }
}
