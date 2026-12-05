import 'package:naiyo/core/errors/exceptions.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking_model.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/entities/owner_booking.dart';
import 'package:naiyo/features/salon_owner/bookings/domain/entities/owner_booking_status.dart';

abstract interface class OwnerBookingsRemoteDataSource {
  Future<List<OwnerBookingModel>> fetchBookings();

  Future<OwnerBookingModel> startSessionByQr(String bookingId);

  Future<OwnerBookingModel> endSessionByQr(String bookingId);

  Future<OwnerBookingModel> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  });
}

final class OwnerBookingsRemoteDataSourceImpl
    implements OwnerBookingsRemoteDataSource {
  final List<OwnerBooking> _items = [
    const OwnerBookingModel(
      id: 'bk_4829',
      bookingCode: '#NYO-4829',
      customerName: 'Aarav Mehta',
      serviceName: 'Atelier Cut & Beard',
      barberName: 'Julien M.',
      timeLabel: 'Today · 4:00 PM',
      price: 48,
      status: OwnerBookingStatus.live,
      chairLabel: 'Chair 02',
      totalMinutes: 45,
      remainingSeconds: (18 * 60) + 42,
    ),
    const OwnerBookingModel(
      id: 'bk_4830',
      bookingCode: '#NYO-4830',
      customerName: 'Rohan Kapoor',
      serviceName: 'Signature Skin Fade',
      barberName: 'Elena V.',
      timeLabel: 'Today · 4:30 PM',
      price: 38,
      status: OwnerBookingStatus.upcoming,
      totalMinutes: 35,
    ),
    const OwnerBookingModel(
      id: 'bk_4831',
      bookingCode: '#NYO-4831',
      customerName: 'Daniel Brooks',
      serviceName: 'Beard Sculpt & Steam',
      barberName: 'Marcus C.',
      timeLabel: 'Today · 5:15 PM',
      price: 28,
      status: OwnerBookingStatus.upcoming,
      totalMinutes: 30,
    ),
    const OwnerBookingModel(
      id: 'bk_4810',
      bookingCode: '#NYO-4810',
      customerName: 'Vikram Sen',
      serviceName: 'Classic Scissor Cut',
      barberName: 'Julien M.',
      timeLabel: 'Today · 1:30 PM',
      price: 42,
      status: OwnerBookingStatus.completed,
      totalMinutes: 40,
    ),
    const OwnerBookingModel(
      id: 'bk_4798',
      bookingCode: '#NYO-4798',
      customerName: 'Liam Parker',
      serviceName: 'Hot Towel Shave',
      barberName: 'Elena V.',
      timeLabel: 'Yesterday · 6:00 PM',
      price: 30,
      status: OwnerBookingStatus.cancelled,
      cancelReason: 'Rescheduled by customer',
    ),
  ];

  @override
  Future<List<OwnerBookingModel>> fetchBookings() async {
    return _items
        .map(
          (b) => OwnerBookingModel(
            id: b.id,
            bookingCode: b.bookingCode,
            customerName: b.customerName,
            serviceName: b.serviceName,
            barberName: b.barberName,
            timeLabel: b.timeLabel,
            price: b.price,
            status: b.status,
            chairLabel: b.chairLabel,
            totalMinutes: b.totalMinutes,
            remainingSeconds: b.remainingSeconds,
            isPrepaid: b.isPrepaid,
            cancelReason: b.cancelReason,
          ),
        )
        .toList();
  }

  @override
  Future<OwnerBookingModel> startSessionByQr(String bookingId) async {
    final index = _items.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw const ServerException('Booking not found for QR scan.');
    }
    final current = _items[index];
    final updated = OwnerBookingModel(
      id: current.id,
      bookingCode: current.bookingCode,
      customerName: current.customerName,
      serviceName: current.serviceName,
      barberName: current.barberName,
      timeLabel: current.timeLabel,
      price: current.price,
      status: OwnerBookingStatus.live,
      chairLabel: current.chairLabel ?? 'Chair 01',
      totalMinutes: current.totalMinutes,
      remainingSeconds: current.totalMinutes * 60,
      isPrepaid: current.isPrepaid,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<OwnerBookingModel> endSessionByQr(String bookingId) async {
    final index = _items.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw const ServerException('Live booking not found.');
    }
    final current = _items[index];
    final updated = OwnerBookingModel(
      id: current.id,
      bookingCode: current.bookingCode,
      customerName: current.customerName,
      serviceName: current.serviceName,
      barberName: current.barberName,
      timeLabel: current.timeLabel,
      price: current.price,
      status: OwnerBookingStatus.completed,
      chairLabel: current.chairLabel,
      totalMinutes: current.totalMinutes,
      remainingSeconds: 0,
      isPrepaid: current.isPrepaid,
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<OwnerBookingModel> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  }) async {
    final index = _items.indexWhere((b) => b.id == bookingId);
    if (index == -1) {
      throw const ServerException('History booking not found.');
    }
    final current = _items[index];
    final updated = OwnerBookingModel(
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
    return updated;
  }
}
