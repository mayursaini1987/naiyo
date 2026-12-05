import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/booking/data/datasources/customer_booking_remote_datasource.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_options.dart';
import 'package:naiyo/features/customer/booking/domain/entities/booking_ticket.dart';
import 'package:naiyo/features/customer/booking/domain/repositories/customer_booking_repository.dart';

final class CustomerBookingRepositoryImpl implements CustomerBookingRepository {
  const CustomerBookingRepositoryImpl(this._remoteDataSource);

  final CustomerBookingRemoteDataSource _remoteDataSource;

  @override
  Future<Result<BookingOptions>> getBookingOptions({
    required String studioId,
    String? studioName,
    bool? isVerified,
  }) async {
    try {
      final options = await _remoteDataSource.fetchBookingOptions(
        studioId: studioId,
        studioName: studioName,
        isVerified: isVerified,
      );
      return Success(options);
    } catch (e) {
      return ResultError(ServerFailure('Failed to load booking options: $e'));
    }
  }

  @override
  Future<Result<BookingTicket>> confirmBooking({
    required String studioId,
    required String studioName,
    required String serviceId,
    required String serviceName,
    required String dateLabel,
    required String timeSlot,
    required String barberId,
    required String barberName,
    required double totalAmount,
  }) async {
    try {
      final ticket = await _remoteDataSource.createBooking(
        studioId: studioId,
        studioName: studioName,
        serviceId: serviceId,
        serviceName: serviceName,
        dateLabel: dateLabel,
        timeSlot: timeSlot,
        barberId: barberId,
        barberName: barberName,
        totalAmount: totalAmount,
      );
      return Success(ticket);
    } catch (e) {
      return ResultError(ServerFailure('Booking confirmation failed: $e'));
    }
  }
}
