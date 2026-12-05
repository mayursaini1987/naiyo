import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/entities/owner_booking.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/repositories/owner_bookings_repository.dart';

final class UpdateHistoryBookingParams {
  const UpdateHistoryBookingParams({
    required this.bookingId,
    required this.serviceName,
    required this.barberName,
    required this.price,
  });

  final String bookingId;
  final String serviceName;
  final String barberName;
  final double price;
}

class UpdateHistoryBookingUseCase
    implements UseCase<OwnerBooking, UpdateHistoryBookingParams> {
  const UpdateHistoryBookingUseCase(this._repository);

  final OwnerBookingsRepository _repository;

  @override
  Future<Result<OwnerBooking>> call(UpdateHistoryBookingParams params) {
    return _repository.updateHistoryBooking(
      bookingId: params.bookingId,
      serviceName: params.serviceName,
      barberName: params.barberName,
      price: params.price,
    );
  }
}
