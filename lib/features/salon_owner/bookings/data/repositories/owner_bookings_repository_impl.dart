import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/bookings/data/datasources/owner_bookings_remote_datasource.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/entities/owner_booking.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/repositories/owner_bookings_repository.dart';

final class OwnerBookingsRepositoryImpl implements OwnerBookingsRepository {
  const OwnerBookingsRepositoryImpl(this._remoteDataSource);

  final OwnerBookingsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<List<OwnerBooking>>> getBookings() async {
    try {
      final list = await _remoteDataSource.fetchBookings();
      return Success(list);
    } catch (e) {
      return ResultError(ServerFailure('Unable to load bookings: $e'));
    }
  }

  @override
  Future<Result<OwnerBooking>> startSessionByQr(String bookingId) async {
    try {
      final updated = await _remoteDataSource.startSessionByQr(bookingId);
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to start session: $e'));
    }
  }

  @override
  Future<Result<OwnerBooking>> endSessionByQr(String bookingId) async {
    try {
      final updated = await _remoteDataSource.endSessionByQr(bookingId);
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to end session: $e'));
    }
  }

  @override
  Future<Result<OwnerBooking>> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  }) async {
    try {
      final updated = await _remoteDataSource.updateHistoryBooking(
        bookingId: bookingId,
        serviceName: serviceName,
        barberName: barberName,
        price: price,
      );
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update booking: $e'));
    }
  }
}
