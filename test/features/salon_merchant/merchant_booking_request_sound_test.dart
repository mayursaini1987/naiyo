import 'package:flutter_test/flutter_test.dart';
import 'package:naiyo/core/services/booking_request_sound_service.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/shared/bookings/data/booking_request_store.dart';

class _FakeBookingRequestSoundService extends BookingRequestSoundService {
  int playCalls = 0;

  @override
  Future<void> play() async {
    playCalls++;
  }
}

Future<void> _createBookingRequest(
  CustomerBookingRepositoryImpl repository, {
  required String serviceName,
}) async {
  final result = await repository.requestBooking(
    studioId: 'studio_1',
    studioName: 'Maison Noir',
    customerName: 'Ananya Sharma',
    serviceId: 'srv_1',
    serviceName: serviceName,
    dateLabel: 'Fri, Dec 26',
    timeSlot: '10:00 AM',
    barberId: 'b_1',
    barberName: 'Julien M.',
    totalAmount: 48,
  );
  expect(result, isA<Success<CustomerBookingItem>>());
}

void main() {
  test('plays the tone only when a new pending booking request arrives', () async {
    final store = BookingRequestStore();
    final soundService = _FakeBookingRequestSoundService();
    final merchantRepo = MerchantBookingsRepositoryImpl(requestStore: store);
    final customerRepo = CustomerBookingRepositoryImpl(requestStore: store);
    final controller = MerchantBookingsController(
      repository: merchantRepo,
      soundService: soundService,
    );

    await controller.loadBookings();
    expect(soundService.playCalls, 0);

    await _createBookingRequest(customerRepo, serviceName: 'Skin Fade');
    await controller.loadBookings();
    expect(soundService.playCalls, 1);

    // Refreshing the same pending request should not replay the tone.
    await controller.loadBookings();
    expect(soundService.playCalls, 1);

    await _createBookingRequest(customerRepo, serviceName: 'Beard Trim');
    await controller.loadBookings();
    expect(soundService.playCalls, 2);
  });

  test('suppresses the in-app tone when the push notification handles it', () async {
    final store = BookingRequestStore();
    final soundService = _FakeBookingRequestSoundService();
    final merchantRepo = MerchantBookingsRepositoryImpl(requestStore: store);
    final customerRepo = CustomerBookingRepositoryImpl(requestStore: store);
    final controller = MerchantBookingsController(
      repository: merchantRepo,
      soundService: soundService,
    );

    await controller.loadBookings();
    await _createBookingRequest(customerRepo, serviceName: 'Skin Fade');
    await controller.loadBookings(playSoundForNewRequests: false);
    expect(soundService.playCalls, 0);

    // The request is now part of the known baseline.
    await controller.loadBookings();
    expect(soundService.playCalls, 0);
  });
}
