import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/studio_service_pricing.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/walk_in_client_lookup.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

/// Contract for loading salon bookings, approving consumer booking requests,
/// QR check-in/out, and history editing.
abstract interface class MerchantBookingsRepository {
  Future<Result<List<MerchantBooking>>> getBookings();

  /// Accepts a pending consumer booking request so it becomes an upcoming booking.
  /// When the request has no specific stylist ("Any"), [barberId] and/or
  /// [barberName] must be provided to assign one.
  Future<Result<MerchantBooking>> acceptBooking(
    String bookingId, {
    String? barberId,
    String? barberName,
  });

  /// Rejects a pending consumer booking request.
  Future<Result<MerchantBooking>> rejectBooking({
    required String bookingId,
    String reason,
  });

  /// Proposes a new date/time to the consumer instead of accepting or rejecting.
  Future<Result<MerchantBooking>> proposeNewTime({
    required String bookingId,
    required String dateLabel,
    required String timeSlot,
    String? note,
  });

  Future<Result<ServiceCatalog>> getServiceCatalog();

  Future<Result<List<MerchantServiceItem>>> getServices();

  Future<Result<List<MerchantStaffMember>>> getStaff();

  Future<Result<StudioServicePricing>> getStudioServicePrice({
    String? studioId,
    required String serviceId,
  });

  Future<Result<MerchantBooking>> startSessionByQr(String bookingId);

  Future<Result<MerchantBooking>> endSessionByQr(String bookingId);

  Future<Result<MerchantBooking>> updateHistoryBooking({
    required String bookingId,
    required String serviceName,
    required String barberName,
    required double price,
  });

  Future<Result<WalkInClientLookup>> getClientByPhoneNumber(String phoneNumber);

  Future<Result<MerchantBooking>> createWalkInBooking({
    required String customerName,
    String? customerPhone,
    String? clientType,
    required String serviceName,
    required String barberName,
    required double price,
    DateTime? scheduledAt,
    required int totalMinutes,
    String? studioServiceId,
    String? masterServiceId,
  });

  Future<Result<MerchantBooking>> cancelBooking({
    required String bookingId,
    required String reason,
  });

  /// Marks an upcoming booking as a no-show when no Chair Pass QR scan occurred.
  Future<Result<MerchantBooking>> markNoShow({
    required String bookingId,
    String reason = 'Marked as No-Show (no QR scan)',
  });
}
