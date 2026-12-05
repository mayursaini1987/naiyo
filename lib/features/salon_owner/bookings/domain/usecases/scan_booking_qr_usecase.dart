import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/entities/owner_booking.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/repositories/owner_bookings_repository.dart';

class StartBookingByQrUseCase implements UseCase<OwnerBooking, String> {
  const StartBookingByQrUseCase(this._repository);

  final OwnerBookingsRepository _repository;

  @override
  Future<Result<OwnerBooking>> call(String bookingId) {
    return _repository.startSessionByQr(bookingId);
  }
}

class EndBookingByQrUseCase implements UseCase<OwnerBooking, String> {
  const EndBookingByQrUseCase(this._repository);

  final OwnerBookingsRepository _repository;

  @override
  Future<Result<OwnerBooking>> call(String bookingId) {
    return _repository.endSessionByQr(bookingId);
  }
}
