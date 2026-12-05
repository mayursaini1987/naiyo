import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_options.dart';
import 'package:naiyo/features/customer/booking/domain/repositories/customer_booking_repository.dart';

final class GetBookingOptionsParams {
  const GetBookingOptionsParams({
    required this.studioId,
    this.studioName,
    this.isVerified,
  });

  final String studioId;
  final String? studioName;
  final bool? isVerified;
}

class GetBookingOptionsUseCase
    implements UseCase<BookingOptions, GetBookingOptionsParams> {
  const GetBookingOptionsUseCase(this._repository);

  final CustomerBookingRepository _repository;

  @override
  Future<Result<BookingOptions>> call(GetBookingOptionsParams params) {
    return _repository.getBookingOptions(
      studioId: params.studioId,
      studioName: params.studioName,
      isVerified: params.isVerified,
    );
  }
}
