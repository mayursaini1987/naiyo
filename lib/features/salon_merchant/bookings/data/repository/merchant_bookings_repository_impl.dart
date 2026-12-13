import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_model.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository.dart';

final class MerchantBookingsRepositoryImpl implements MerchantBookingsRepository {
  MerchantBookingsRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;

  final List<MerchantBooking> _items = [
    const MerchantBookingModel(
      id: 'bk_4829',
      bookingCode: '#NYO-4829',
      customerName: 'Aarav Mehta',
      serviceName: 'Atelier Cut & Beard',
      barberName: 'Julien M.',
      timeLabel: 'Today · 4:00 PM',
      price: 48,
      status: MerchantBookingStatus.live,
      chairLabel: 'Chair 02',
      totalMinutes: 45,
      remainingSeconds: (18 * 60) + 42,
    ),
    const MerchantBookingModel(
      id: 'bk_4830',
      bookingCode: '#NYO-4830',
      customerName: 'Rohan Kapoor',
      serviceName: 'Signature Skin Fade',
      barberName: 'Elena V.',
      timeLabel: 'Today · 4:30 PM',
      price: 38,
      status: MerchantBookingStatus.upcoming,
      totalMinutes: 35,
    ),
    const MerchantBookingModel(
      id: 'bk_4831',
      bookingCode: '#NYO-4831',
      customerName: 'Daniel Brooks',
      serviceName: 'Beard Sculpt & Steam',
      barberName: 'Marcus C.',
      timeLabel: 'Today · 5:15 PM',
      price: 28,
      status: MerchantBookingStatus.upcoming,
      totalMinutes: 30,
    ),
    const MerchantBookingModel(
      id: 'bk_4810',
      bookingCode: '#NYO-4810',
      customerName: 'Vikram Sen',
      serviceName: 'Classic Scissor Cut',
      barberName: 'Julien M.',
      timeLabel: 'Today · 1:30 PM',
      price: 42,
      status: MerchantBookingStatus.completed,
      totalMinutes: 40,
    ),
    const MerchantBookingModel(
      id: 'bk_4798',
      bookingCode: '#NYO-4798',
      customerName: 'Liam Parker',
      serviceName: 'Hot Towel Shave',
      barberName: 'Elena V.',
      timeLabel: 'Yesterday · 6:00 PM',
      price: 30,
      status: MerchantBookingStatus.cancelled,
      cancelReason: 'Rescheduled by consumer',
    ),
  ];

  @override
  Future<Result<List<MerchantBooking>>> getBookings() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.bookings);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final list = extractApiMapList(envelope)
              .map(MerchantBookingModel.fromJson)
              .toList();
          return Success(list);
        },
      );
    }

    try {
      return Success(List<MerchantBooking>.unmodifiable(_items));
    } catch (e) {
      return ResultError(ServerFailure('Unable to load bookings: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> startSessionByQr(String bookingId) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsStart,
        body: {'bookingId': bookingId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final index = _items.indexWhere(
        (b) => _matchesBookingLookup(b, bookingId),
      );
      if (index == -1) {
        return const ResultError(
          ServerFailure('Booking not found for QR scan.'),
        );
      }
      final current = _items[index];
      final updated = MerchantBookingModel(
        id: current.id,
        bookingCode: current.bookingCode,
        customerName: current.customerName,
        serviceName: current.serviceName,
        barberName: current.barberName,
        timeLabel: current.timeLabel,
        price: current.price,
        status: MerchantBookingStatus.live,
        chairLabel: current.chairLabel ?? 'Chair 01',
        totalMinutes: current.totalMinutes,
        remainingSeconds: current.totalMinutes * 60,
        isPrepaid: current.isPrepaid,
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to start session: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> endSessionByQr(String bookingId) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsEnd,
        body: {'bookingId': bookingId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final index = _items.indexWhere(
        (b) => _matchesBookingLookup(b, bookingId),
      );
      if (index == -1) {
        return const ResultError(ServerFailure('Live booking not found.'));
      }
      final current = _items[index];
      final updated = MerchantBookingModel(
        id: current.id,
        bookingCode: current.bookingCode,
        customerName: current.customerName,
        serviceName: current.serviceName,
        barberName: current.barberName,
        timeLabel: current.timeLabel,
        price: current.price,
        status: MerchantBookingStatus.completed,
        chairLabel: current.chairLabel,
        totalMinutes: current.totalMinutes,
        remainingSeconds: 0,
        isPrepaid: current.isPrepaid,
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to end session: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  }) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsUpdate,
        body: {
          'bookingId': bookingId,
          'serviceName': serviceName.trim(),
          'barberName': barberName.trim(),
          'price': price,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final index = _items.indexWhere(
        (b) => _matchesBookingLookup(b, bookingId),
      );
      if (index == -1) {
        return const ResultError(ServerFailure('History booking not found.'));
      }
      final current = _items[index];
      final updated = MerchantBookingModel(
        id: current.id,
        bookingCode: current.bookingCode,
        customerName: current.customerName,
        serviceName: serviceName.trim(),
        barberName: barberName.trim(),
        timeLabel: current.timeLabel,
        price: price,
        status: current.status,
        chairLabel: current.chairLabel,
        totalMinutes: current.totalMinutes,
        remainingSeconds: current.remainingSeconds,
        isPrepaid: current.isPrepaid,
        cancelReason: current.cancelReason,
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update booking: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> createWalkInBooking({
    required String customerName,
    required String serviceName,
    required String barberName,
    required double price,
    required int totalMinutes,
  }) async {
    if (customerName.trim().isEmpty) {
      return const ResultError(
        ValidationFailure('Consumer name is required.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsWalkIn,
        body: {
          'customerName': customerName.trim(),
          'serviceName': serviceName.trim().isEmpty
              ? 'Atelier Cut & Beard'
              : serviceName.trim(),
          'barberName':
              barberName.trim().isEmpty ? 'Any barber' : barberName.trim(),
          'price': price,
          'totalMinutes': totalMinutes,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final suffix = DateTime.now().millisecondsSinceEpoch % 9000 + 1000;
      final created = MerchantBookingModel(
        id: 'bk_walkin_$suffix',
        bookingCode: '#NYO-$suffix',
        customerName: customerName.trim(),
        serviceName: serviceName.trim().isEmpty
            ? 'Atelier Cut & Beard'
            : serviceName.trim(),
        barberName: barberName.trim().isEmpty ? 'Julien M.' : barberName.trim(),
        timeLabel: 'Walk-In · Now',
        price: price,
        status: MerchantBookingStatus.upcoming,
        totalMinutes: totalMinutes,
        isPrepaid: false,
      );
      _items.insert(0, created);
      return Success(created);
    } catch (e) {
      return ResultError(ServerFailure('Unable to add walk-in booking: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> cancelBooking({
    required String bookingId,
    required String reason,
  }) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsCancel,
        body: {
          'bookingId': bookingId,
          'reason': reason.trim().isEmpty ? 'Cancelled by studio' : reason.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final index = _items.indexWhere(
        (b) => _matchesBookingLookup(b, bookingId),
      );
      if (index == -1) {
        return const ResultError(ServerFailure('Booking not found.'));
      }
      final current = _items[index];
      final updated = MerchantBookingModel(
        id: current.id,
        bookingCode: current.bookingCode,
        customerName: current.customerName,
        serviceName: current.serviceName,
        barberName: current.barberName,
        timeLabel: current.timeLabel,
        price: current.price,
        status: MerchantBookingStatus.cancelled,
        chairLabel: current.chairLabel,
        totalMinutes: current.totalMinutes,
        remainingSeconds: 0,
        isPrepaid: current.isPrepaid,
        cancelReason: reason.trim().isEmpty
            ? 'Cancelled by studio'
            : reason.trim(),
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to cancel booking: $e'));
    }
  }

  bool _matchesBookingLookup(MerchantBooking booking, String lookup) {
    final normalized = lookup.trim();
    if (normalized.isEmpty) return false;
    final clean = normalized.startsWith('#')
        ? normalized.substring(1)
        : normalized;
    final codeWithoutHash = booking.bookingCode.startsWith('#')
        ? booking.bookingCode.substring(1)
        : booking.bookingCode;
    return booking.id == normalized ||
        booking.bookingCode == normalized ||
        codeWithoutHash.toLowerCase() == clean.toLowerCase();
  }
}
