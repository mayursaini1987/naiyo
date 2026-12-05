import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/entities/owner_booking.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/repositories/owner_bookings_repository.dart';

class GetOwnerBookingsUseCase implements UseCase<List<OwnerBooking>, NoParams> {
  const GetOwnerBookingsUseCase(this._repository);

  final OwnerBookingsRepository _repository;

  @override
  Future<Result<List<OwnerBooking>>> call(NoParams params) {
    return _repository.getBookings();
  }
}
