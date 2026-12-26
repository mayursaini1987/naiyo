import 'dart:convert';

import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_models.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';
import 'package:naiyo/features/shared/bookings/data/booking_request_store.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';

final class CustomerBookingRepositoryImpl implements CustomerBookingRepository {
  CustomerBookingRepositoryImpl({
    ApiClient? apiClient,
    BookingRequestStore? requestStore,
  }) : _api = apiClient,
       _requestStore = requestStore ?? BookingRequestStore();

  final ApiClient? _api;
  final BookingRequestStore _requestStore;

  final List<CustomerBookingItem> _bookings = [
    const CustomerBookingItem(
      id: 'bk_1',
      serviceId: '#HR452SA54',
      dateTimeLabel: 'Aug 25, 2024 - 10:00 AM',
      studioId: 'studio_maison_noir',
      studioName: 'Glamour Haven',
      address: 'G8502 Preston Rd. Inglewood',
      imageAsset: 'assets/images/home/studio_maison_noir.jpg',
      serviceName: 'Atelier Cut & Beard',
      barberName: 'Julien M.',
      dateLabel: 'Aug 25, 2024',
      timeSlot: '10:00 AM',
      totalAmount: 48,
      remindMe: true,
      status: CustomerBookingStatus.upcoming,
    ),
    const CustomerBookingItem(
      id: 'bk_2',
      serviceId: '#HR452SA54',
      dateTimeLabel: 'Aug 28, 2024 - 10:00 AM',
      studioId: 'studio_atelier_lumiere',
      studioName: 'Glamour Haven',
      address: 'G8502 Preston Rd. Inglewood',
      imageAsset: 'assets/images/home/studio_atelier_lumiere.jpg',
      serviceName: 'Signature Skin Fade',
      barberName: 'Elena V.',
      dateLabel: 'Aug 28, 2024',
      timeSlot: '10:00 AM',
      totalAmount: 38,
      remindMe: false,
      status: CustomerBookingStatus.upcoming,
    ),
    const CustomerBookingItem(
      id: 'bk_3',
      serviceId: '#NY4829A12',
      dateTimeLabel: 'Aug 12, 2024 - 2:30 PM',
      studioId: 'studio_maison_noir',
      studioName: 'Maison Noir Grooming',
      address: '142 Mercer St, SoHo, New York',
      imageAsset: 'assets/images/home/service_haircut_fade.jpg',
      serviceName: 'Atelier Cut & Beard',
      barberName: 'Julien M.',
      dateLabel: 'Aug 12, 2024',
      timeSlot: '2:30 PM',
      totalAmount: 48,
      remindMe: false,
      status: CustomerBookingStatus.completed,
    ),
    const CustomerBookingItem(
      id: 'bk_4',
      serviceId: '#KB3018C09',
      dateTimeLabel: 'Jul 29, 2024 - 5:15 PM',
      studioId: 'studio_kronos_barber',
      studioName: 'Kronos Beard & Blade',
      address: '214 Bedford Ave, Brooklyn',
      imageAsset: 'assets/images/home/studio_kronos_blade.jpg',
      serviceName: 'Hot Towel Shave',
      barberName: 'Marcus T.',
      dateLabel: 'Jul 29, 2024',
      timeSlot: '5:15 PM',
      totalAmount: 32,
      remindMe: false,
      status: CustomerBookingStatus.completed,
    ),
    const CustomerBookingItem(
      id: 'bk_5',
      serviceId: '#AL1094X77',
      dateTimeLabel: 'Jul 18, 2024 - 11:00 AM',
      studioId: 'studio_atelier_lumiere',
      studioName: 'Atelier Lumière',
      address: '78 Franklin St, Tribeca, New York',
      imageAsset: 'assets/images/home/service_beard_ritual.jpg',
      serviceName: 'Botanical Scalp Detox',
      barberName: 'Elena V.',
      dateLabel: 'Jul 18, 2024',
      timeSlot: '11:00 AM',
      totalAmount: 45,
      remindMe: false,
      status: CustomerBookingStatus.cancelled,
    ),
  ];

  static const List<String> _defaultTimeSlots = [
    '10:00 AM',
    '11:30 AM',
    '1:00 PM',
    '2:30 PM',
    '4:00 PM',
    '5:30 PM',
  ];

  static List<String> _parseStringList(Object? raw) {
    if (raw is List) {
      return raw
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return const [];
      if (trimmed.startsWith('[')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) {
            return _parseStringList(decoded);
          }
        } catch (_) {}
      }
      return trimmed
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static int? _parseTimeToMinutes(String raw) {
    final trimmed = raw.trim().toUpperCase();
    if (trimmed.isEmpty) return null;

    final twelveHour = RegExp(
      r'^(\d{1,2})(?::(\d{2}))?\s*(AM|PM)$',
    ).firstMatch(trimmed);
    if (twelveHour != null) {
      var hour = int.tryParse(twelveHour.group(1)!) ?? -1;
      final minute = int.tryParse(twelveHour.group(2) ?? '0') ?? 0;
      final period = twelveHour.group(3)!;
      if (hour < 1 || hour > 12 || minute < 0 || minute > 59) return null;
      if (period == 'AM') {
        hour = hour == 12 ? 0 : hour;
      } else {
        hour = hour == 12 ? 12 : hour + 12;
      }
      return hour * 60 + minute;
    }

    final twentyFourHour = RegExp(
      r'^(\d{1,2}):(\d{2})(?::\d{2})?$',
    ).firstMatch(trimmed);
    if (twentyFourHour != null) {
      final hour = int.tryParse(twentyFourHour.group(1)!) ?? -1;
      final minute = int.tryParse(twentyFourHour.group(2)!) ?? -1;
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
      return hour * 60 + minute;
    }

    return null;
  }

  static String _formatMinutesToSlot(int totalMinutes) {
    final hour24 = (totalMinutes ~/ 60) % 24;
    final minute = totalMinutes % 60;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:${minute.toString().padLeft(2, '0')} $period';
  }

  static List<String> _resolveTimeSlots(Map<String, dynamic> data) {
    final explicitSlots = _parseStringList(
      data['timeSlots'] ?? data['time_slots'],
    );
    if (explicitSlots.isNotEmpty) {
      return explicitSlots;
    }

    final openRaw = parseJsonString(data['openingTime'] ?? data['opening_time']);
    final closeRaw = parseJsonString(data['closingTime'] ?? data['closing_time']);
    final openMinutes = _parseTimeToMinutes(openRaw);
    final closeMinutes = _parseTimeToMinutes(closeRaw);

    if (openMinutes != null &&
        closeMinutes != null &&
        closeMinutes > openMinutes) {
      final slots = <String>[];
      const stepMinutes = 90;
      for (var t = openMinutes; t < closeMinutes && slots.length < 12; t += stepMinutes) {
        slots.add(_formatMinutesToSlot(t));
      }
      if (slots.isNotEmpty) {
        return slots;
      }
    }

    return _defaultTimeSlots;
  }

  static Set<int> _parseWeeklyOffWeekdays(Map<String, dynamic> data) {
    final rawOff = _parseStringList(
      data['weeklyOffDays'] ?? data['weekly_off_days'] ?? data['weeklyOff'],
    );
    final offDays = <int>{};
    for (final entry in rawOff) {
      final lower = entry.toLowerCase();
      if (lower.startsWith('mon')) offDays.add(DateTime.monday);
      if (lower.startsWith('tue')) offDays.add(DateTime.tuesday);
      if (lower.startsWith('wed')) offDays.add(DateTime.wednesday);
      if (lower.startsWith('thu')) offDays.add(DateTime.thursday);
      if (lower.startsWith('fri')) offDays.add(DateTime.friday);
      if (lower.startsWith('sat')) offDays.add(DateTime.saturday);
      if (lower.startsWith('sun')) offDays.add(DateTime.sunday);
    }
    return offDays;
  }

  static String _toIsoDate(DateTime dt) {
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day';
  }

  static bool _isPastIsoDate(String? isoDate) {
    if (isoDate == null || isoDate.trim().isEmpty) return false;
    final parsed = DateTime.tryParse(isoDate.trim());
    if (parsed == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(parsed.year, parsed.month, parsed.day).isBefore(today);
  }

  static bool _isPastTimeOnDate(String slot, String? isoDate) {
    final now = DateTime.now();
    final todayIso = _toIsoDate(now);
    if (isoDate != null && isoDate.trim() != todayIso) return false;
    final minutes = _parseTimeToMinutes(slot);
    if (minutes == null) return false;
    return minutes <= (now.hour * 60 + now.minute);
  }

  static List<BookingDateOptionModel> _upcomingDates({
    Set<int> weeklyOffWeekdays = const {},
    List<String> dailySlots = const [],
  }) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final today = DateTime.now();
    final results = <BookingDateOptionModel>[];
    for (var offset = 0; offset < 14 && results.length < 5; offset++) {
      final dt = today.add(Duration(days: offset));
      if (weeklyOffWeekdays.contains(dt.weekday)) continue;
      if (offset == 0 && dailySlots.isNotEmpty) {
        final hasFutureSlot = dailySlots.any(
          (slot) => !_isPastTimeOnDate(slot, _toIsoDate(dt)),
        );
        if (!hasFutureSlot) continue;
      }
      final dayLabel = weekdays[dt.weekday - 1];
      final monthLabel = months[dt.month - 1];
      results.add(
        BookingDateOptionModel(
          id: 'date_${dt.year}_${dt.month}_${dt.day}',
          topLabel: dayLabel,
          dateLabel: '${dt.day}',
          fullDateLabel: '$dayLabel, $monthLabel ${dt.day}',
          isoDate: _toIsoDate(dt),
        ),
      );
    }
    if (results.isNotEmpty) return results;
    return List.generate(5, (offset) {
      final dt = today.add(Duration(days: offset + 1));
      final dayLabel = weekdays[dt.weekday - 1];
      final monthLabel = months[dt.month - 1];
      return BookingDateOptionModel(
        id: 'date_${dt.year}_${dt.month}_${dt.day}',
        topLabel: dayLabel,
        dateLabel: '${dt.day}',
        fullDateLabel: '$dayLabel, $monthLabel ${dt.day}',
        isoDate: _toIsoDate(dt),
      );
    });
  }

  @override
  Future<Result<BookingOptions>> getBookingOptions({
    required String studioId,
    String? studioName,
    bool? isVerified,
  }) async {
    final api = _api;
    if (api != null) {
      var targetStudioId = studioId.trim();
      if (targetStudioId.isEmpty || targetStudioId == 'studio_maison_noir') {
        final listResponse = await api.get(ApiEndpoints.studios);
        listResponse.fold(
          onFailure: (_) {},
          onSuccess: (listEnvelope) {
            final studios = extractApiMapList(listEnvelope);
            if (studios.isNotEmpty) {
              final firstId = parseJsonString(studios.first['id']);
              if (firstId.isNotEmpty) {
                targetStudioId = firstId;
              }
            }
          },
        );
      }
      if (targetStudioId.isEmpty) {
        return const ResultError(
          ServerFailure('No studios available for booking right now.'),
        );
      }

      final response = await api.get(
        ApiEndpoints.studios,
        queryParameters: {'id': targetStudioId},
      );
      return response.fold<Future<Result<BookingOptions>>>(
        onFailure: (failure) async => ResultError(failure),
        onSuccess: (envelope) async {
          final data = extractApiMap(envelope);
          final studioImageUrl = parseJsonFirstNonEmptyString([
            data['imageUrl'],
            data['image_url'],
            data['image_asset'],
          ]);
          final rawServices = data['services'] as List<dynamic>? ?? const [];
          final services = rawServices
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (item) => SalonServiceItemModel.fromJson(
                  Map<String, dynamic>.from(item),
                  fallbackImageUrl: studioImageUrl,
                ),
              )
              .toList();

          final rawStaff = data['staff'] as List<dynamic>? ?? const [];
          final barbers = rawStaff
              .whereType<Map<dynamic, dynamic>>()
              .map(
                (item) => BarberProfileModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();

          final weeklyOffWeekdays = _parseWeeklyOffWeekdays(data);
          var timeSlots = _resolveTimeSlots(data);
          var resolvedDates = _upcomingDates(
            weeklyOffWeekdays: weeklyOffWeekdays,
            dailySlots: timeSlots,
          );
          if (resolvedDates.isNotEmpty &&
              resolvedDates.first.isoDate == _toIsoDate(DateTime.now())) {
            timeSlots = timeSlots
                .where((slot) => !_isPastTimeOnDate(slot, resolvedDates.first.isoDate))
                .toList();
          }
          var slotOptions = const <BookingTimeSlotOptionModel>[];
          String? selectedDateIso;
          String? nextAvailableLabel;

          final resolvedStudioId = parseJsonString(data['id'], targetStudioId);
          final availabilityResult = await getStudioAvailability(
            studioId: resolvedStudioId,
          );
          availabilityResult.fold(
            onFailure: (_) {},
            onSuccess: (availData) {
              final rawDates = availData['dates'];
              if (rawDates is List && rawDates.isNotEmpty) {
                final parsedDates = rawDates
                    .whereType<Map<dynamic, dynamic>>()
                    .map(
                      (item) => BookingDateOptionModel.fromJson(
                        Map<String, dynamic>.from(item),
                      ),
                    )
                    .where((d) => !_isPastIsoDate(d.isoDate))
                    .toList();
                if (parsedDates.isNotEmpty) {
                  resolvedDates = parsedDates;
                }
              }

              final rawSlots = availData['timeSlots'];
              if (rawSlots is List && rawSlots.isNotEmpty) {
                final parsedSlots = rawSlots
                    .whereType<Map<dynamic, dynamic>>()
                    .map(
                      (item) => BookingTimeSlotOptionModel.fromJson(
                        Map<String, dynamic>.from(item),
                      ),
                    )
                    .where((s) => s.time.isNotEmpty && !s.isPast)
                    .toList();
                if (parsedSlots.isNotEmpty) {
                  slotOptions = parsedSlots;
                  timeSlots = parsedSlots.map((s) => s.time).toList();
                }
              }

              selectedDateIso = parseJsonFirstNonEmptyString([
                availData['selectedDate'],
              ]);
              final nextRaw = availData['nextAvailableSlot'];
              if (nextRaw is Map) {
                final nextDate = parseJsonString(nextRaw['fullDateLabel']);
                final nextTime = parseJsonString(nextRaw['time']);
                if (nextTime.isNotEmpty) {
                  nextAvailableLabel = nextDate.isNotEmpty
                      ? '$nextDate · $nextTime'
                      : nextTime;
                }
              }
            },
          );

          return Success(
            BookingOptionsModel(
              studioId: resolvedStudioId,
              studioName: parseJsonString(
                data['name'],
                studioName ?? 'Naiyo Studio',
              ),
              isVerified: parseJsonBool(
                data['is_verified'] ?? data['isVerified'],
                isVerified ?? false,
              ),
              services: services,
              dates: resolvedDates,
              timeSlots: timeSlots,
              slotOptions: slotOptions,
              selectedDateIso: selectedDateIso,
              nextAvailableSlotLabel: nextAvailableLabel,
              barbers: barbers.isNotEmpty
                  ? barbers
                  : const [
                      BarberProfileModel(
                        id: '',
                        name: 'Any Available Stylist',
                        rating: 0.0,
                        reviewCount: 0,
                        availableSlot: '',
                        roleDesignation: 'Studio Stylist',
                      ),
                    ],
            ),
          );
        },
      );
    }

    try {
      return Success(
        BookingOptionsModel(
          studioId: studioId,
          studioName: studioName ?? 'Maison Noir Grooming',
          isVerified: isVerified ?? true,
          services: const [
            SalonServiceItemModel(
              id: 'srv_atelier_cut_beard',
              name: 'Atelier Cut & Beard',
              durationMinutes: 45,
              shortTagline: 'Full grooming ritual',
              fullDescription:
                  'Precision shear & clipper cut, hot towel straight-razor line-up, and cedarwood botanical balm finish. Single-use blades included.',
              price: 48,
              imageAsset: 'assets/images/home/service_haircut_fade.jpg',
            ),
            SalonServiceItemModel(
              id: 'srv_signature_skin_fade',
              name: 'Signature Skin Fade',
              durationMinutes: 35,
              shortTagline: 'Taper & wash',
              fullDescription:
                  'Seamless zero-gap skin fade tailored to your head shape with clarifying scalp wash and matte clay styling. Single-use guards included.',
              price: 38,
              imageAsset: 'assets/images/home/studio_maison_noir.jpg',
            ),
            SalonServiceItemModel(
              id: 'srv_beard_ritual',
              name: 'Beard Sculpt & Steam',
              durationMinutes: 30,
              shortTagline: 'Steam & razor trim',
              fullDescription:
                  'Aromatic hot towel steam, precision beard shaping, straight-razor cheek clean-up, and nourishing cedarwood oil massage.',
              price: 32,
              imageAsset: 'assets/images/home/service_beard_ritual.jpg',
            ),
          ],
          dates: const [
            BookingDateOptionModel(
              id: 'date_mon_12',
              topLabel: 'Mon',
              dateLabel: '12',
              fullDateLabel: 'Mon, Dec 12',
            ),
            BookingDateOptionModel(
              id: 'date_tue_13',
              topLabel: 'Tue',
              dateLabel: '13',
              fullDateLabel: 'Tue, Dec 13',
            ),
            BookingDateOptionModel(
              id: 'date_wed_14',
              topLabel: 'Wed',
              dateLabel: '14',
              fullDateLabel: 'Wed, Dec 14',
            ),
            BookingDateOptionModel(
              id: 'date_thu_15',
              topLabel: 'Thu',
              dateLabel: '15',
              fullDateLabel: 'Thu, Dec 15',
            ),
            BookingDateOptionModel(
              id: 'date_fri_16',
              topLabel: 'Fri',
              dateLabel: '16',
              fullDateLabel: 'Fri, Dec 16',
            ),
          ],
          timeSlots: _defaultTimeSlots,
          barbers: const [
            BarberProfileModel(
              id: 'barber_julien',
              name: 'Julien M.',
              rating: 4.9,
              reviewCount: 42,
              roleDesignation: 'Master Barber',
              specialty: 'Master Fade',
              availableSlot: '10:00 AM',
              avatarUrl: 'assets/images/booking/stylist_julien.jpg',
            ),
            BarberProfileModel(
              id: 'barber_elena',
              name: 'Elena V.',
              rating: 4.8,
              reviewCount: 36,
              roleDesignation: 'Senior Stylist',
              specialty: 'Editorial Cut',
              availableSlot: '11:30 AM',
              avatarUrl: 'assets/images/booking/stylist_elena.jpg',
            ),
            BarberProfileModel(
              id: 'barber_marcus',
              name: 'Marcus C.',
              rating: 4.9,
              reviewCount: 29,
              roleDesignation: 'Beard Specialist',
              specialty: 'Beard Sculpt',
              availableSlot: '1:00 PM',
              avatarUrl: 'assets/images/booking/stylist_marcus.jpg',
            ),
          ],
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Failed to load booking options: $e'));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getStudioAvailability({
    required String studioId,
    String? date,
    String? staffId,
  }) async {
    final api = _api;
    if (api == null || studioId.trim().isEmpty) {
      return const Success(<String, dynamic>{});
    }
    final response = await api.get(
      ApiEndpoints.bookingsAvailability,
      queryParameters: {
        'studioId': studioId.trim(),
        if (date != null && date.trim().isNotEmpty) 'date': date.trim(),
        if (staffId != null && staffId.trim().isNotEmpty)
          'staffId': staffId.trim(),
      },
    );
    return response.fold(
      onFailure: ResultError.new,
      onSuccess: (envelope) => Success(extractApiMap(envelope)),
    );
  }

  @override
  Future<Result<CustomerBookingItem>> requestBooking({
    required String studioId,
    required String studioName,
    required String customerName,
    required String serviceId,
    required String serviceName,
    required String dateLabel,
    required String timeSlot,
    required String barberId,
    required String barberName,
    required double totalAmount,
    int totalMinutes = 45,
    String? paymentMethod,
    String? promoCode,
  }) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsRequest,
        body: {
          'studioId': studioId,
          'studioName': studioName,
          'customerName': customerName,
          'serviceId': serviceId,
          'serviceName': serviceName,
          'barberId': barberId,
          'barberName': barberName,
          'dateLabel': dateLabel,
          'timeSlot': timeSlot,
          'totalAmount': totalAmount,
          'totalMinutes': totalMinutes,
          if (promoCode != null && promoCode.trim().isNotEmpty)
            'promoCode': promoCode.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final data = extractApiMap(envelope);
          final parsed = CustomerBookingItem.fromJson({
            ...data,
            if (data['status'] == null) 'status': 'pending',
            if (data['isPaid'] == null &&
                data['is_paid'] == null &&
                data['isPrepaid'] == null &&
                data['is_prepaid'] == null &&
                data['paymentStatus'] == null &&
                data['payment_status'] == null)
              'isPaid': false,
          });
          return Success(parsed);
        },
      );
    }

    try {
      final now = DateTime.now();
      final suffix = now.millisecondsSinceEpoch % 10000;
      final bookingId = 'bk_req_${now.millisecondsSinceEpoch}';
      final bookingCode = '#NYO-${suffix.toString().padLeft(4, '0')}';

      final request = BookingRequest(
        id: bookingId,
        bookingCode: bookingCode,
        studioId: studioId,
        studioName: studioName,
        customerName: customerName.trim().isEmpty
            ? 'Consumer'
            : customerName.trim(),
        serviceId: serviceId,
        serviceName: serviceName,
        barberId: barberId,
        barberName: barberName,
        dateLabel: dateLabel,
        timeSlot: timeSlot,
        totalAmount: totalAmount,
        totalMinutes: totalMinutes,
        isPrepaid: false,
        status: BookingRequestStatus.pending,
        address: '142 Mercer St, SoHo, New York',
        imageAsset: 'assets/images/home/studio_maison_noir.jpg',
        createdAt: now,
      );
      _requestStore.upsert(request);
      final item = _mapRequestToItem(request);
      _upsertLocalBooking(item);
      return Success(item);
    } catch (e) {
      return ResultError(
        ServerFailure('Booking request failed: $e'),
      );
    }
  }

  @override
  Future<Result<CustomerBookingItem>> respondToTimeProposal({
    required String bookingId,
    required bool accept,
  }) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsRespondProposal,
        body: {
          'bookingId': bookingId,
          'accept': accept,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) => Success(
          CustomerBookingItem.fromJson(extractApiMap(envelope)),
        ),
      );
    }

    try {
      final current = _requestStore.findByLookup(bookingId);
      if (current == null) {
        return const ResultError(
          ServerFailure('Booking request not found.'),
        );
      }
      if (!current.hasProposedTime) {
        return const ResultError(
          ValidationFailure('No new time has been proposed for this booking.'),
        );
      }
      final updated = _requestStore.update(current.id, (request) {
        if (accept) {
          return request.copyWith(
            status: BookingRequestStatus.accepted,
            dateLabel: request.proposedDateLabel,
            timeSlot: request.proposedTimeSlot,
            clearProposal: true,
            clearDeclineReason: true,
          );
        }
        return request.copyWith(
          status: BookingRequestStatus.rejected,
          declineReason: 'Proposed time declined by consumer',
          clearProposal: true,
        );
      });
      if (updated == null) {
        return const ResultError(
          ServerFailure('Booking request not found.'),
        );
      }
      final item = _mapRequestToItem(updated);
      _upsertLocalBooking(item);
      return Success(item);
    } catch (e) {
      return ResultError(
        ServerFailure('Unable to respond to the proposed time: $e'),
      );
    }
  }

  CustomerBookingItem _mapRequestToItem(BookingRequest request) {
    final status = switch (request.status) {
      BookingRequestStatus.pending => CustomerBookingStatus.pending,
      BookingRequestStatus.timeProposed => CustomerBookingStatus.timeProposed,
      BookingRequestStatus.accepted => CustomerBookingStatus.upcoming,
      BookingRequestStatus.rejected ||
      BookingRequestStatus.cancelled => CustomerBookingStatus.cancelled,
    };
    final code = request.bookingCode.startsWith('#')
        ? request.bookingCode
        : '#${request.bookingCode}';
    return CustomerBookingItem(
      id: request.id,
      serviceId: code,
      dateTimeLabel: '${request.dateLabel} - ${request.timeSlot}',
      studioId: request.studioId,
      studioName: request.studioName,
      address: request.address.isEmpty
          ? '142 Mercer St, SoHo, New York'
          : request.address,
      imageAsset: request.imageAsset.isEmpty
          ? 'assets/images/home/studio_maison_noir.jpg'
          : request.imageAsset,
      serviceName: request.serviceName,
      barberName: request.barberName,
      dateLabel: request.dateLabel,
      timeSlot: request.timeSlot,
      totalAmount: request.totalAmount,
      remindMe: true,
      status: status,
      proposedDateLabel: request.proposedDateLabel,
      proposedTimeSlot: request.proposedTimeSlot,
      merchantNote: request.merchantNote,
      cancelReason: request.declineReason,
      isPaid: request.isPrepaid,
      paymentMethod: request.paymentMethod,
    );
  }

  void _upsertLocalBooking(CustomerBookingItem item) {
    final index = _bookings.indexWhere((b) => b.id == item.id);
    if (index == -1) {
      _bookings.insert(0, item);
    } else {
      _bookings[index] = item;
    }
  }

  @override
  Future<Result<List<CustomerBookingItem>>> getCustomerBookings() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.bookings);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final items = extractApiMapList(envelope)
              .map(CustomerBookingItem.fromJson)
              .toList();
          return Success(items);
        },
      );
    }

    try {
      final merged = <String, CustomerBookingItem>{
        for (final item in _bookings) item.id: item,
      };
      for (final request in _requestStore.requests) {
        final existing = merged[request.id];
        final mapped = _mapRequestToItem(request);
        merged[request.id] = existing == null
            ? mapped
            : mapped.copyWith(remindMe: existing.remindMe);
      }
      return Success(List<CustomerBookingItem>.unmodifiable(merged.values));
    } catch (e) {
      return ResultError(ServerFailure('Failed to load bookings: $e'));
    }
  }

  @override
  Future<Result<CustomerBookingItem>> toggleRemindMe({
    required String bookingId,
    required bool remindMe,
  }) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsRemind,
        body: {
          'bookingId': bookingId,
          'remindMe': remindMe,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(CustomerBookingItem.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx == -1) {
        final stored = _requestStore.findByLookup(bookingId);
        if (stored != null) {
          final item = _mapRequestToItem(stored).copyWith(remindMe: remindMe);
          _upsertLocalBooking(item);
          return Success(item);
        }
        return const ResultError(ServerFailure('Booking not found'));
      }
      final updated = _bookings[idx].copyWith(remindMe: remindMe);
      _bookings[idx] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Failed to update reminder: $e'));
    }
  }

  @override
  Future<Result<CustomerBookingItem>> rescheduleBooking({
    required String bookingId,
    required String dateLabel,
    required String timeSlot,
  }) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsReschedule,
        body: {
          'bookingId': bookingId,
          'dateLabel': dateLabel,
          'timeSlot': timeSlot,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(CustomerBookingItem.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final stored = _requestStore.findByLookup(bookingId);
      if (stored != null) {
        final updatedRequest = _requestStore.update(
          stored.id,
          (request) => request.copyWith(
            dateLabel: dateLabel,
            timeSlot: timeSlot,
          ),
        );
        if (updatedRequest != null) {
          final item = _mapRequestToItem(updatedRequest);
          _upsertLocalBooking(item);
          return Success(item);
        }
      }
      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx == -1) {
        return const ResultError(ServerFailure('Booking not found'));
      }
      final updated = _bookings[idx].copyWith(
        dateLabel: dateLabel,
        timeSlot: timeSlot,
        dateTimeLabel: '$dateLabel - $timeSlot',
      );
      _bookings[idx] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Failed to reschedule booking: $e'));
    }
  }

  @override
  Future<Result<CustomerBookingItem>> cancelBooking(String bookingId) async {
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsCancel,
        body: {'bookingId': bookingId},
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(CustomerBookingItem.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final stored = _requestStore.findByLookup(bookingId);
      if (stored != null) {
        final updatedRequest = _requestStore.update(
          stored.id,
          (request) => request.copyWith(
            status: BookingRequestStatus.cancelled,
            declineReason: 'Cancelled by consumer',
            clearProposal: true,
          ),
        );
        if (updatedRequest != null) {
          final item = _mapRequestToItem(updatedRequest);
          _upsertLocalBooking(item);
          return Success(item);
        }
      }
      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx == -1) {
        return const ResultError(ServerFailure('Booking not found'));
      }
      final updated = _bookings[idx].copyWith(
        status: CustomerBookingStatus.cancelled,
        remindMe: false,
        cancelReason: 'Cancelled by consumer',
      );
      _bookings[idx] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Failed to cancel booking: $e'));
    }
  }

  @override
  Future<Result<CustomerBookingItem>> payForBooking({
    required String bookingId,
    required String paymentMethod,
    String? promoCode,
  }) async {
    final normalizedMethod = paymentMethod.trim();
    if (normalizedMethod.isEmpty) {
      return const ResultError(
        ValidationFailure('Please select a payment method.'),
      );
    }

    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsConfirm,
        body: {
          'bookingId': bookingId,
          'paymentMethod': normalizedMethod,
          if (promoCode != null && promoCode.trim().isNotEmpty)
            'promoCode': promoCode.trim(),
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
          final data = extractApiMap(envelope);
          return Success(
            CustomerBookingItem.fromJson({
              ...data,
              if (data['status'] == null) 'status': 'upcoming',
              if (data['isPaid'] == null &&
                  data['is_paid'] == null &&
                  data['paymentStatus'] == null &&
                  data['payment_status'] == null)
                'isPaid': true,
              if (data['paymentMethod'] == null &&
                  data['payment_method'] == null)
                'paymentMethod': normalizedMethod,
            }),
          );
        },
      );
    }

    try {
      final stored = _requestStore.findByLookup(bookingId);
      if (stored != null) {
        if (stored.status != BookingRequestStatus.accepted) {
          return const ResultError(
            ValidationFailure(
              'Payment can only be completed after the salon confirms your booking.',
            ),
          );
        }
        final updatedRequest = _requestStore.update(
          stored.id,
          (request) => request.copyWith(
            isPrepaid: true,
            paymentMethod: normalizedMethod,
          ),
        );
        if (updatedRequest != null) {
          final item = _mapRequestToItem(updatedRequest);
          _upsertLocalBooking(item);
          return Success(item);
        }
      }

      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx == -1) {
        return const ResultError(ServerFailure('Booking not found'));
      }
      final current = _bookings[idx];
      if (current.status != CustomerBookingStatus.upcoming) {
        return const ResultError(
          ValidationFailure(
            'Payment can only be completed after the salon confirms your booking.',
          ),
        );
      }
      final updated = current.copyWith(
        isPaid: true,
        paymentMethod: normalizedMethod,
      );
      _bookings[idx] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Failed to complete payment: $e'));
    }
  }
}
