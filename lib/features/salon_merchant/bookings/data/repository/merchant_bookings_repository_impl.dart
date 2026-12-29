import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/arrival_date_time_utils.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_model.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/studio_service_pricing.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/walk_in_client_lookup.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/repository/merchant_bookings_repository.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/utils/stylist_assignment_validator.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_service_item.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/shared/bookings/data/booking_request_store.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

final class MerchantBookingsRepositoryImpl
    implements MerchantBookingsRepository {
  MerchantBookingsRepositoryImpl({
    ApiClient? apiClient,
    BookingRequestStore? requestStore,
  }) : _api = apiClient,
       _requestStore = requestStore ?? BookingRequestStore();

  final ApiClient? _api;
  final BookingRequestStore _requestStore;

  static final ServiceCatalog _offlineServiceCatalog = ServiceCatalog.fromNames(
    const [
      'Atelier Cut & Beard',
      'Signature Skin Fade',
      'Beard Sculpt & Steam',
      'Hot Towel Shave',
      'Botanical Scalp Detox',
      'Classic Scissor Cut',
    ],
  );

  static const List<MerchantServiceItem> _offlineServices = [
    MerchantServiceItem(
      id: 'srv_1',
      masterServiceId: 'srv_1',
      name: 'Atelier Cut & Beard',
      category: 'Hair & Beard',
      durationMinutes: 45,
      price: 48,
      description: 'Precision shear cut, razor line-up & hot towel ritual.',
    ),
    MerchantServiceItem(
      id: 'srv_2',
      masterServiceId: 'srv_2',
      name: 'Signature Skin Fade',
      category: 'Haircut',
      durationMinutes: 35,
      price: 38,
      description: 'Zero-gap skin fade with clarifying scalp wash.',
    ),
    MerchantServiceItem(
      id: 'srv_3',
      masterServiceId: 'srv_3',
      name: 'Beard Sculpt & Steam',
      category: 'Beard Ritual',
      durationMinutes: 30,
      price: 28,
      description: 'Aromatic steam, straight razor trim & cedarwood oil.',
    ),
    MerchantServiceItem(
      id: 'srv_4',
      masterServiceId: 'srv_4',
      name: 'Hot Towel Shave',
      category: 'Hot Towel',
      durationMinutes: 30,
      price: 30,
      description: 'Classic lather shave with soothing eucalyptus towel.',
    ),
    MerchantServiceItem(
      id: 'srv_5',
      masterServiceId: 'srv_5',
      name: 'Botanical Scalp Detox',
      category: 'Treatments',
      durationMinutes: 40,
      price: 45,
      description: 'Exfoliating clay mask, mist therapy & acupressure massage.',
    ),
    MerchantServiceItem(
      id: 'srv_6',
      masterServiceId: 'srv_6',
      name: 'Classic Scissor Cut',
      category: 'Haircut',
      durationMinutes: 40,
      price: 42,
      description: 'Tailored scissor-over-comb cut and matte finish.',
    ),
  ];

  static const List<MerchantStaffMember> _offlineStaff = [
    MerchantStaffMember(
      id: 'staff_julien',
      name: 'Julien M.',
      roleDesignationId: '10000000-0000-4000-8000-000000000002',
      roleDesignation: 'Master Barber',
      specialty: 'Master Fade & Scissor Cut',
      experienceYears: 7,
      rating: 4.9,
      shiftLabel: '10:00 AM – 7:00 PM',
      isOnFloor: true,
      isIdVerified: true,
      isSelfieVerified: true,
    ),
    MerchantStaffMember(
      id: 'staff_elena',
      name: 'Elena V.',
      roleDesignationId: '10000000-0000-4000-8000-000000000003',
      roleDesignation: 'Senior Stylist',
      specialty: 'Editorial Styling & Skin Fade',
      experienceYears: 5,
      rating: 4.8,
      shiftLabel: '11:00 AM – 8:00 PM',
      isOnFloor: true,
      isIdVerified: true,
      isSelfieVerified: true,
    ),
    MerchantStaffMember(
      id: 'staff_marcus',
      name: 'Marcus C.',
      roleDesignationId: '10000000-0000-4000-8000-000000000005',
      roleDesignation: 'Beard Specialist',
      specialty: 'Beard Sculpt & Hot Towel',
      experienceYears: 4,
      rating: 4.9,
      shiftLabel: '12:00 PM – 9:00 PM',
      isOnFloor: true,
      isIdVerified: true,
      isSelfieVerified: true,
    ),
  ];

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
      id: 'bk_req_4832',
      bookingCode: '#NYO-4832',
      customerName: 'Meera Iyer',
      serviceName: 'Signature Skin Fade',
      barberName: 'Elena V.',
      timeLabel: 'Tomorrow · 11:30 AM',
      price: 38,
      status: MerchantBookingStatus.pending,
      totalMinutes: 35,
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
      final merged = <String, MerchantBooking>{
        for (final item in _items) item.id: item,
      };
      for (final request in _requestStore.requests) {
        final existing = merged[request.id];
        if (existing != null &&
            existing.status != MerchantBookingStatus.pending) {
          continue;
        }
        merged[request.id] = _mapRequestToMerchant(request);
      }
      return Success(List<MerchantBooking>.unmodifiable(merged.values));
    } catch (e) {
      return ResultError(ServerFailure('Unable to load bookings: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> acceptBooking(
    String bookingId, {
    String? barberId,
    String? barberName,
  }) async {
    final cleanBarberId = barberId?.trim() ?? '';
    final cleanBarberName = barberName?.trim() ?? '';
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsAccept,
        body: {
          'bookingId': bookingId,
          if (cleanBarberId.isNotEmpty) 'barberId': cleanBarberId,
          if (cleanBarberId.isNotEmpty) 'staffId': cleanBarberId,
          if (cleanBarberName.isNotEmpty) 'barberName': cleanBarberName,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final stored = _requestStore.findByLookup(bookingId);
      if (stored != null) {
        final effectiveBarberId =
            cleanBarberId.isNotEmpty ? cleanBarberId : stored.barberId;
        final effectiveBarberName =
            cleanBarberName.isNotEmpty ? cleanBarberName : stored.barberName;
        if (isAnyStylistSelection(
          effectiveBarberName,
          barberId: effectiveBarberId,
        )) {
          return const ResultError(
            ValidationFailure(
              'Please assign a stylist before accepting this booking.',
            ),
          );
        }
        final targetBooking = _mapRequestToMerchant(stored);
        final allBookings = _mergedBookings();
        final validation = StylistAssignmentValidator.validateByIdentity(
          booking: targetBooking,
          barberId: effectiveBarberId,
          barberName: effectiveBarberName,
          latestStaff: _offlineStaff,
          latestBookings: allBookings,
        );
        if (!validation.isValid) {
          return ResultError(
            ValidationFailure(
              validation.reason ??
                  'Selected stylist is not available for this date and time.',
            ),
          );
        }
        final resolvedStaff = validation.resolvedStaff;
        final updated = _requestStore.update(
          stored.id,
          (request) => request.copyWith(
            status: BookingRequestStatus.accepted,
            barberId: resolvedStaff?.id ?? effectiveBarberId,
            barberName: resolvedStaff?.name ?? effectiveBarberName,
            clearProposal: true,
            clearDeclineReason: true,
          ),
        );
        if (updated == null) {
          return const ResultError(ServerFailure('Booking request not found.'));
        }
        final mapped = _mapRequestToMerchant(updated);
        _upsertItem(mapped);
        return Success(mapped);
      }

      final index = _items.indexWhere(
        (b) => _matchesBookingLookup(b, bookingId),
      );
      if (index == -1) {
        return const ResultError(ServerFailure('Booking request not found.'));
      }
      final current = _items[index];
      if (current.status != MerchantBookingStatus.pending) {
        return const ResultError(
          ValidationFailure('Only pending booking requests can be accepted.'),
        );
      }
      final effectiveBarberId =
          cleanBarberId.isNotEmpty ? cleanBarberId : current.barberId;
      final effectiveBarberName =
          cleanBarberName.isNotEmpty ? cleanBarberName : current.barberName;
      if (isAnyStylistSelection(
        effectiveBarberName,
        barberId: effectiveBarberId,
      )) {
        return const ResultError(
          ValidationFailure(
            'Please assign a stylist before accepting this booking.',
          ),
        );
      }
      final validation = StylistAssignmentValidator.validateByIdentity(
        booking: current,
        barberId: effectiveBarberId,
        barberName: effectiveBarberName,
        latestStaff: _offlineStaff,
        latestBookings: _mergedBookings(),
      );
      if (!validation.isValid) {
        return ResultError(
          ValidationFailure(
            validation.reason ??
                'Selected stylist is not available for this date and time.',
          ),
        );
      }
      final resolvedStaff = validation.resolvedStaff;
      final updated = MerchantBookingModel(
        id: current.id,
        bookingCode: current.bookingCode,
        customerName: current.customerName,
        serviceName: current.serviceName,
        serviceCategory: current.serviceCategory,
        barberId: resolvedStaff?.id ?? effectiveBarberId,
        barberName: resolvedStaff?.name ?? effectiveBarberName,
        timeLabel: current.timeLabel,
        dateLabel: current.dateLabel,
        timeSlot: current.timeSlot,
        scheduledAt: current.scheduledAt,
        price: current.price,
        status: MerchantBookingStatus.upcoming,
        chairLabel: current.chairLabel,
        totalMinutes: current.totalMinutes,
        remainingSeconds: current.remainingSeconds,
        isPrepaid: current.isPrepaid,
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to accept booking: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> rejectBooking({
    required String bookingId,
    String reason = 'Rejected by salon',
  }) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsReject,
        body: {
          'bookingId': bookingId,
          'reason': reason.trim().isEmpty ? 'Rejected by salon' : reason.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final resolvedReason = reason.trim().isEmpty
          ? 'Rejected by salon'
          : reason.trim();
      final stored = _requestStore.findByLookup(bookingId);
      if (stored != null) {
        final updated = _requestStore.update(
          stored.id,
          (request) => request.copyWith(
            status: BookingRequestStatus.rejected,
            declineReason: resolvedReason,
            clearProposal: true,
          ),
        );
        if (updated == null) {
          return const ResultError(ServerFailure('Booking request not found.'));
        }
        final mapped = _mapRequestToMerchant(updated);
        _upsertItem(mapped);
        return Success(mapped);
      }

      final index = _items.indexWhere(
        (b) => _matchesBookingLookup(b, bookingId),
      );
      if (index == -1) {
        return const ResultError(ServerFailure('Booking request not found.'));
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
        remainingSeconds: current.remainingSeconds,
        isPrepaid: current.isPrepaid,
        cancelReason: resolvedReason,
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to reject booking: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> proposeNewTime({
    required String bookingId,
    required String dateLabel,
    required String timeSlot,
    String? note,
  }) async {
    final cleanDate = dateLabel.trim();
    final cleanSlot = timeSlot.trim();
    if (cleanDate.isEmpty || cleanSlot.isEmpty) {
      return const ResultError(
        ValidationFailure('A proposed date and time are required.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsProposeTime,
        body: {
          'bookingId': bookingId,
          'dateLabel': cleanDate,
          'timeSlot': cleanSlot,
          if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final cleanNote = note?.trim();
      final stored = _requestStore.findByLookup(bookingId);
      if (stored != null) {
        final updated = _requestStore.update(
          stored.id,
          (request) => request.copyWith(
            status: BookingRequestStatus.timeProposed,
            proposedDateLabel: cleanDate,
            proposedTimeSlot: cleanSlot,
            merchantNote: cleanNote,
          ),
        );
        if (updated == null) {
          return const ResultError(ServerFailure('Booking request not found.'));
        }
        final mapped = _mapRequestToMerchant(updated);
        _upsertItem(mapped);
        return Success(mapped);
      }

      final index = _items.indexWhere(
        (b) => _matchesBookingLookup(b, bookingId),
      );
      if (index == -1) {
        return const ResultError(ServerFailure('Booking request not found.'));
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
        status: MerchantBookingStatus.pending,
        chairLabel: current.chairLabel,
        totalMinutes: current.totalMinutes,
        remainingSeconds: current.remainingSeconds,
        isPrepaid: current.isPrepaid,
        cancelReason: current.cancelReason,
        proposedDateLabel: cleanDate,
        proposedTimeSlot: cleanSlot,
        merchantNote: cleanNote,
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to propose new time: $e'));
    }
  }

  @override
  Future<Result<ServiceCatalog>> getServiceCatalog() async {
    final api = _api;
    if (api == null) {
      return Success(_offlineServiceCatalog);
    }

    final response = await api.get(ApiEndpoints.serviceCatalog);
    return response.fold(
      onFailure: ResultError.new,
      onSuccess: (envelope) =>
          Success(ServiceCatalog.fromJson(extractApiMap(envelope))),
    );
  }

  @override
  Future<Result<List<MerchantServiceItem>>> getServices() async {
    final api = _api;
    if (api == null) {
      return const Success(_offlineServices);
    }

    final response = await api.get(ApiEndpoints.services);
    return response.fold(
      onFailure: ResultError.new,
      onSuccess: (envelope) => Success(
        extractApiMapList(envelope)
            .map(MerchantServiceItem.fromJson)
            .where((service) => service.isActive && service.name.trim().isNotEmpty)
            .toList(growable: false),
      ),
    );
  }

  @override
  Future<Result<List<MerchantStaffMember>>> getStaff() async {
    final api = _api;
    if (api == null) {
      return const Success(_offlineStaff);
    }

    final response = await api.get(ApiEndpoints.staff);
    return response.fold(
      onFailure: ResultError.new,
      onSuccess: (envelope) => Success(
        extractApiMapList(envelope)
            .map(MerchantStaffMember.fromJson)
            .where((member) => member.name.trim().isNotEmpty)
            .toList(growable: false),
      ),
    );
  }

  @override
  Future<Result<StudioServicePricing>> getStudioServicePrice({
    String? studioId,
    required String serviceId,
  }) async {
    final cleanServiceId = serviceId.trim();
    if (cleanServiceId.isEmpty) {
      return const ResultError(
        ValidationFailure('Studio service is required to fetch price.'),
      );
    }

    final api = _api;
    if (api != null) {
      final cleanStudioId = studioId?.trim() ?? '';
      final response = await api.get(
        ApiEndpoints.servicesPrice,
        queryParameters: {
          'serviceId': cleanServiceId,
          if (cleanStudioId.isNotEmpty) 'studioId': cleanStudioId,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(StudioServicePricing.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final serviceName =
          _findOfflineServiceName(cleanServiceId) ?? cleanServiceId;
      MerchantBooking? matchingBooking;
      for (final booking in _items) {
        if (booking.serviceName.trim().toLowerCase() ==
            serviceName.trim().toLowerCase()) {
          matchingBooking = booking;
          break;
        }
      }
      return Success(
        StudioServicePricing(
          studioId: 'offline_studio',
          serviceId: cleanServiceId,
          masterServiceId: cleanServiceId,
          name: serviceName,
          category: 'Popular services',
          subcategoryName: 'Services',
          price: matchingBooking?.price ?? 48,
          durationMinutes: matchingBooking?.totalMinutes ?? 35,
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Unable to load service price: $e'));
    }
  }

  String? _findOfflineServiceName(String serviceId) {
    for (final category in _offlineServiceCatalog.categories) {
      for (final subcategory in category.subcategories) {
        for (final service in subcategory.services) {
          if (service.id == serviceId) return service.name;
        }
      }
    }
    return null;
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
        qrScannedAt: current.qrScannedAt ?? DateTime.now(),
        qrScannedBy: current.qrScannedBy ?? 'merchant',
        isQrScanned: true,
        attendanceStatus: 'checked_in',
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
  Future<Result<WalkInClientLookup>> getClientByPhoneNumber(
    String phoneNumber,
  ) async {
    final cleanPhone = phoneNumber.trim();
    final digits = cleanPhone.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.isEmpty || digits.length < 7 || digits.length > 15) {
      return const ResultError(
        ValidationFailure('Enter a valid phone number.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.get(
        ApiEndpoints.bookingsClientByPhone,
        queryParameters: {'phoneNumber': cleanPhone},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(WalkInClientLookup.fromJson(extractApiMap(envelope))),
      );
    }

    return Success(
      WalkInClientLookup(found: false, phoneNumber: cleanPhone),
    );
  }

  @override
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
  }) async {
    if (customerName.trim().isEmpty) {
      return const ResultError(ValidationFailure('Consumer name is required.'));
    }

    final arrival = scheduledAt ?? DateTime.now();
    if (!isCurrentOrFutureArrival(arrival)) {
      return const ResultError(
        ValidationFailure(
          'Arrival date and time cannot be in the past. '
          'Select a current or future date and time.',
        ),
      );
    }

    final dateLabel = formatArrivalDate(arrival);
    final timeSlot = formatArrivalTime(arrival);
    final dateTimeLabel = '$dateLabel · $timeSlot';
    final normalizedService = serviceName.trim().isEmpty
        ? 'Atelier Cut & Beard'
        : serviceName.trim();
    final normalizedBarber = barberName.trim().isEmpty
        ? 'Any barber'
        : barberName.trim();

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsWalkIn,
        body: {
          'customerName': customerName.trim(),
          if (customerPhone != null && customerPhone.trim().isNotEmpty)
            'phoneNumber': customerPhone.trim(),
          if (clientType != null && clientType.trim().isNotEmpty)
            'clientType': clientType.trim(),
          'serviceName': normalizedService,
          'barberName': normalizedBarber,
          'price': price,
          'totalMinutes': totalMinutes,
          'scheduledAt': arrival.toUtc().toIso8601String(),
          'dateLabel': dateLabel,
          'timeSlot': timeSlot,
          'dateTimeLabel': dateTimeLabel,
          if (studioServiceId != null && studioServiceId.trim().isNotEmpty)
            'serviceId': studioServiceId.trim(),
          if (masterServiceId != null && masterServiceId.trim().isNotEmpty)
            'masterServiceId': masterServiceId.trim(),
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
        serviceName: normalizedService,
        barberName: barberName.trim().isEmpty ? 'Julien M.' : barberName.trim(),
        timeLabel: dateTimeLabel,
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
          'reason': reason.trim().isEmpty
              ? 'Cancelled by studio'
              : reason.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(MerchantBookingModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final resolvedReason = reason.trim().isEmpty
          ? 'Cancelled by studio'
          : reason.trim();
      final stored = _requestStore.findByLookup(bookingId);
      if (stored != null) {
        final updatedRequest = _requestStore.update(
          stored.id,
          (request) => request.copyWith(
            status: BookingRequestStatus.cancelled,
            declineReason: resolvedReason,
            clearProposal: true,
          ),
        );
        if (updatedRequest != null) {
          final mapped = _mapRequestToMerchant(updatedRequest);
          _upsertItem(mapped);
          return Success(mapped);
        }
      }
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
        cancelReason: resolvedReason,
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to cancel booking: $e'));
    }
  }

  @override
  Future<Result<MerchantBooking>> markNoShow({
    required String bookingId,
    String reason = 'Marked as No-Show (no QR scan)',
  }) async {
    final resolvedReason = reason.trim().isEmpty
        ? 'Marked as No-Show (no QR scan)'
        : reason.trim();
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsNoShow,
        body: {
          'bookingId': bookingId,
          'reason': resolvedReason,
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
      if (current.isQrScanned ||
          current.qrScannedAt != null ||
          current.status == MerchantBookingStatus.live) {
        return const ResultError(
          ValidationFailure(
            'Cannot mark as no-show after the Chair Pass QR code has been scanned.',
          ),
        );
      }
      final updated = MerchantBookingModel(
        id: current.id,
        bookingCode: current.bookingCode,
        customerName: current.customerName,
        serviceName: current.serviceName,
        serviceCategory: current.serviceCategory,
        barberId: current.barberId,
        barberName: current.barberName,
        timeLabel: current.timeLabel,
        dateLabel: current.dateLabel,
        timeSlot: current.timeSlot,
        scheduledAt: current.scheduledAt,
        price: current.price,
        status: MerchantBookingStatus.noShow,
        chairLabel: current.chairLabel,
        totalMinutes: current.totalMinutes,
        remainingSeconds: 0,
        isPrepaid: current.isPrepaid,
        cancelReason: resolvedReason,
        noShowMarkedAt: DateTime.now(),
        attendanceStatus: 'no_show',
      );
      _items[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to mark booking as no-show: $e'));
    }
  }

  List<MerchantBooking> _mergedBookings() {
    final merged = <String, MerchantBooking>{
      for (final item in _items) item.id: item,
    };
    for (final request in _requestStore.requests) {
      final existing = merged[request.id];
      if (existing != null &&
          existing.status != MerchantBookingStatus.pending) {
        continue;
      }
      merged[request.id] = _mapRequestToMerchant(request);
    }
    return List<MerchantBooking>.unmodifiable(merged.values);
  }

  MerchantBooking _mapRequestToMerchant(BookingRequest request) {
    final status = switch (request.status) {
      BookingRequestStatus.pending ||
      BookingRequestStatus.timeProposed => MerchantBookingStatus.pending,
      BookingRequestStatus.accepted => MerchantBookingStatus.upcoming,
      BookingRequestStatus.rejected ||
      BookingRequestStatus.cancelled => MerchantBookingStatus.cancelled,
    };
    return MerchantBookingModel(
      id: request.id,
      bookingCode: request.bookingCode.startsWith('#')
          ? request.bookingCode
          : '#${request.bookingCode}',
      customerName: request.customerName,
      serviceName: request.serviceName,
      barberId: request.barberId.trim().isEmpty ? null : request.barberId.trim(),
      barberName: request.barberName,
      timeLabel: '${request.dateLabel} · ${request.timeSlot}',
      dateLabel: request.dateLabel,
      timeSlot: request.timeSlot,
      price: request.totalAmount,
      status: status,
      totalMinutes: request.totalMinutes,
      isPrepaid: request.isPrepaid,
      cancelReason: request.declineReason,
      proposedDateLabel: request.proposedDateLabel,
      proposedTimeSlot: request.proposedTimeSlot,
      merchantNote: request.merchantNote,
    );
  }

  void _upsertItem(MerchantBooking booking) {
    final index = _items.indexWhere(
      (item) => item.id == booking.id || item.bookingCode == booking.bookingCode,
    );
    if (index == -1) {
      _items.insert(0, booking);
    } else {
      _items[index] = booking;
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
