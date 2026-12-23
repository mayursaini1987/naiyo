import 'dart:convert';

import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_models.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_options.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_ticket.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/data/repository/customer_booking_repository.dart';

final class CustomerBookingRepositoryImpl implements CustomerBookingRepository {
  CustomerBookingRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;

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

  static List<BookingDateOptionModel> _upcomingDates({
    Set<int> weeklyOffWeekdays = const {},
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
      final dayLabel = weekdays[dt.weekday - 1];
      final monthLabel = months[dt.month - 1];
      results.add(
        BookingDateOptionModel(
          id: 'date_${dt.year}_${dt.month}_${dt.day}',
          topLabel: dayLabel,
          dateLabel: '${dt.day}',
          fullDateLabel: '$dayLabel, $monthLabel ${dt.day}',
        ),
      );
    }
    if (results.isNotEmpty) return results;
    return List.generate(5, (offset) {
      final dt = today.add(Duration(days: offset));
      final dayLabel = weekdays[dt.weekday - 1];
      final monthLabel = months[dt.month - 1];
      return BookingDateOptionModel(
        id: 'date_${dt.year}_${dt.month}_${dt.day}',
        topLabel: dayLabel,
        dateLabel: '${dt.day}',
        fullDateLabel: '$dayLabel, $monthLabel ${dt.day}',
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
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) {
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
          final timeSlots = _resolveTimeSlots(data);

          return Success(
            BookingOptionsModel(
              studioId: parseJsonString(data['id'], targetStudioId),
              studioName: parseJsonString(
                data['name'],
                studioName ?? 'Naiyo Studio',
              ),
              isVerified: parseJsonBool(
                data['is_verified'] ?? data['isVerified'],
                isVerified ?? false,
              ),
              services: services,
              dates: _upcomingDates(weeklyOffWeekdays: weeklyOffWeekdays),
              timeSlots: timeSlots,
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
    final api = _api;
    if (api != null) {
      final response = await api.post(
        ApiEndpoints.bookingsConfirm,
        body: {
          'studioId': studioId,
          'serviceId': serviceId,
          'barberId': barberId,
          'barberName': barberName,
          'dateLabel': dateLabel,
          'timeSlot': timeSlot,
          'totalAmount': totalAmount,
        },
      );
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(BookingTicketModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      final suffix = DateTime.now().millisecondsSinceEpoch % 10000;
      final bookingId = 'NY-${suffix.toString().padLeft(4, '0')}';

      final ticket = BookingTicketModel(
        bookingId: bookingId,
        qrPayload: 'NAIYO|$bookingId|$studioId|$serviceId|$barberId|$timeSlot',
        studioName: studioName,
        serviceName: serviceName,
        dateLabel: dateLabel,
        timeSlot: timeSlot,
        barberName: barberName,
        totalAmount: totalAmount,
      );

      _bookings.insert(
        0,
        CustomerBookingItem(
          id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
          serviceId: '#$bookingId',
          dateTimeLabel: '$dateLabel - $timeSlot',
          studioId: studioId,
          studioName: studioName,
          address: '142 Mercer St, SoHo, New York',
          imageAsset: 'assets/images/home/studio_maison_noir.jpg',
          serviceName: serviceName,
          barberName: barberName,
          dateLabel: dateLabel,
          timeSlot: timeSlot,
          totalAmount: totalAmount,
          remindMe: true,
          status: CustomerBookingStatus.upcoming,
        ),
      );

      return Success(ticket);
    } catch (e) {
      return ResultError(ServerFailure('Booking confirmation failed: $e'));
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
      return Success(List<CustomerBookingItem>.unmodifiable(_bookings));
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
      final idx = _bookings.indexWhere((b) => b.id == bookingId);
      if (idx == -1) {
        return const ResultError(ServerFailure('Booking not found'));
      }
      final updated = _bookings[idx].copyWith(
        status: CustomerBookingStatus.cancelled,
        remindMe: false,
      );
      _bookings[idx] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Failed to cancel booking: $e'));
    }
  }
}
