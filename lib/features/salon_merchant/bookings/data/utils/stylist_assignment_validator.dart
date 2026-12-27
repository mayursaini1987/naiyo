import 'package:naiyo/core/utils/arrival_date_time_utils.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';

/// Availability status category for a stylist relative to a booking request.
enum StylistAvailabilityStatus {
  available,
  offFloor,
  offShift,
  conflict,
  pastTime,
  notFound,
}

/// Result of validating whether a stylist can be assigned to a booking request.
class StylistAssignmentValidationResult {
  const StylistAssignmentValidationResult({
    required this.isValid,
    required this.status,
    this.reason,
    this.resolvedStaff,
    this.conflictingBooking,
  });

  const StylistAssignmentValidationResult.available(
    MerchantStaffMember staff,
  ) : isValid = true,
      status = StylistAvailabilityStatus.available,
      reason = null,
      resolvedStaff = staff,
      conflictingBooking = null;

  final bool isValid;
  final StylistAvailabilityStatus status;
  final String? reason;
  final MerchantStaffMember? resolvedStaff;
  final MerchantBooking? conflictingBooking;

  String get badgeLabel => switch (status) {
    StylistAvailabilityStatus.available => 'Available',
    StylistAvailabilityStatus.offFloor => 'Off floor',
    StylistAvailabilityStatus.offShift => 'Off shift',
    StylistAvailabilityStatus.conflict => 'Booked',
    StylistAvailabilityStatus.pastTime => 'Past time',
    StylistAvailabilityStatus.notFound => 'Unavailable',
  };
}

/// Parsed booking date and time range in local time.
class _ParsedBookingSchedule {
  const _ParsedBookingSchedule({
    required this.date,
    required this.startMinutes,
    required this.durationMinutes,
  });

  final DateTime date;
  final int startMinutes;
  final int durationMinutes;

  int get endMinutes => startMinutes + durationMinutes;

  DateTime get startDateTime => DateTime(
    date.year,
    date.month,
    date.day,
    startMinutes ~/ 60,
    startMinutes % 60,
  );

  bool sameDateAs(DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;
}

/// Validates stylist availability, shift timings, booking date/time, and
/// overlapping bookings before completing an "Assign & Accept" action.
abstract final class StylistAssignmentValidator {
  static const Map<String, int> _monthMap = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// Validates the booking's own date/time against [now].
  /// Returns an error message if the booking schedule is in the past, or null
  /// if it is valid (or unparseable).
  static String? validateBookingDateTime(
    MerchantBooking booking, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final parsed = _parseBookingSchedule(booking, reference);
    if (parsed == null) return null;
    if (!isCurrentOrFutureArrival(parsed.startDateTime, now: reference)) {
      return 'Booking date and time (${booking.timeLabel}) has already passed. Propose a new time instead.';
    }
    return null;
  }

  /// Validates [stylist] (by id or name) for [booking] against the latest
  /// [latestStaff] and [latestBookings] from the database.
  static StylistAssignmentValidationResult validate({
    required MerchantBooking booking,
    required MerchantStaffMember stylist,
    required List<MerchantStaffMember> latestStaff,
    required List<MerchantBooking> latestBookings,
    DateTime? now,
  }) {
    return validateByIdentity(
      booking: booking,
      barberId: stylist.id,
      barberName: stylist.name,
      latestStaff: latestStaff,
      latestBookings: latestBookings,
      now: now,
    );
  }

  /// Same as [validate] when only [barberId] and/or [barberName] are known.
  static StylistAssignmentValidationResult validateByIdentity({
    required MerchantBooking booking,
    String? barberId,
    String? barberName,
    required List<MerchantStaffMember> latestStaff,
    required List<MerchantBooking> latestBookings,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final displayName = (barberName ?? '').trim().isNotEmpty
        ? barberName!.trim()
        : 'Selected stylist';

    // 1. Validate stylist exists in latest database staff list.
    final matched = _findStaff(
      latestStaff,
      barberId: barberId,
      barberName: barberName,
    );
    if (matched == null) {
      return StylistAssignmentValidationResult(
        isValid: false,
        status: StylistAvailabilityStatus.notFound,
        reason:
            '$displayName is no longer available in your studio staff list.',
      );
    }

    // 2. Validate booking date and time are not in the past.
    final pastError = validateBookingDateTime(booking, now: reference);
    if (pastError != null) {
      return StylistAssignmentValidationResult(
        isValid: false,
        status: StylistAvailabilityStatus.pastTime,
        reason: pastError,
        resolvedStaff: matched,
      );
    }

    // 3. Validate stylist is currently on floor / available.
    if (!matched.isOnFloor) {
      return StylistAssignmentValidationResult(
        isValid: false,
        status: StylistAvailabilityStatus.offFloor,
        reason:
            '${matched.name} is currently unavailable (off floor). Please choose an available stylist.',
        resolvedStaff: matched,
      );
    }

    // 4. Parse booking schedule for shift & overlap validation.
    final targetSchedule = _parseBookingSchedule(booking, reference);
    if (targetSchedule != null) {
      // 4a. Check stylist shift hours.
      final shift = _parseShiftRange(matched.shiftLabel);
      if (shift != null) {
        final startsBeforeShift = targetSchedule.startMinutes < shift.$1;
        final endsAfterShift = targetSchedule.endMinutes > shift.$2;
        if (startsBeforeShift || endsAfterShift) {
          final slotText = booking.timeSlot?.trim().isNotEmpty == true
              ? booking.timeSlot!.trim()
              : booking.timeLabel;
          return StylistAssignmentValidationResult(
            isValid: false,
            status: StylistAvailabilityStatus.offShift,
            reason:
                '${matched.name} is not available at $slotText (shift: ${matched.shiftLabel}).',
            resolvedStaff: matched,
          );
        }
      }

      // 4b. Check overlapping live/upcoming bookings for the same stylist.
      for (final other in latestBookings) {
        if (other.id == booking.id) continue;
        if (other.status != MerchantBookingStatus.live &&
            other.status != MerchantBookingStatus.upcoming) {
          continue;
        }
        if (!_isSameStylist(other, matched)) continue;

        final otherSchedule = _parseBookingSchedule(other, reference);
        if (otherSchedule == null) continue;
        if (!targetSchedule.sameDateAs(otherSchedule.date)) continue;

        final overlaps =
            targetSchedule.startMinutes < otherSchedule.endMinutes &&
            otherSchedule.startMinutes < targetSchedule.endMinutes;
        if (overlaps) {
          return StylistAssignmentValidationResult(
            isValid: false,
            status: StylistAvailabilityStatus.conflict,
            reason:
                '${matched.name} is already booked at ${other.timeLabel} (${other.customerName}). Choose another stylist or propose a new time.',
            resolvedStaff: matched,
            conflictingBooking: other,
          );
        }
      }
    }

    return StylistAssignmentValidationResult.available(matched);
  }

  static MerchantStaffMember? _findStaff(
    List<MerchantStaffMember> staff, {
    String? barberId,
    String? barberName,
  }) {
    final cleanId = (barberId ?? '').trim();
    if (cleanId.isNotEmpty) {
      for (final member in staff) {
        if (member.id.trim() == cleanId) return member;
      }
    }
    final cleanName = (barberName ?? '').trim().toLowerCase();
    if (cleanName.isNotEmpty) {
      for (final member in staff) {
        if (member.name.trim().toLowerCase() == cleanName) return member;
      }
    }
    return null;
  }

  static bool _isSameStylist(
    MerchantBooking booking,
    MerchantStaffMember staff,
  ) {
    final bookingBarberId = (booking.barberId ?? '').trim();
    final staffId = staff.id.trim();
    if (bookingBarberId.isNotEmpty && staffId.isNotEmpty) {
      return bookingBarberId == staffId;
    }
    return booking.barberName.trim().toLowerCase() ==
        staff.name.trim().toLowerCase();
  }

  static _ParsedBookingSchedule? _parseBookingSchedule(
    MerchantBooking booking,
    DateTime now,
  ) {
    final duration = booking.totalMinutes > 0 ? booking.totalMinutes : 30;
    final scheduled = booking.scheduledAt?.toLocal();
    if (scheduled != null) {
      return _ParsedBookingSchedule(
        date: DateTime(scheduled.year, scheduled.month, scheduled.day),
        startMinutes: scheduled.hour * 60 + scheduled.minute,
        durationMinutes: duration,
      );
    }

    String datePart = booking.dateLabel?.trim() ?? '';
    String timePart = booking.timeSlot?.trim() ?? '';

    if (datePart.isEmpty || timePart.isEmpty) {
      final raw = booking.timeLabel.trim();
      if (raw.isEmpty) return null;
      final split = raw.split(RegExp(r'\s*[·•|]\s*|\s+-\s+'));
      if (split.length >= 2) {
        if (datePart.isEmpty) datePart = split.first.trim();
        if (timePart.isEmpty) timePart = split.sublist(1).join(' ').trim();
      } else {
        return null;
      }
    }

    final parsedDate = _parseDate(datePart, now);
    final parsedMinutes = parseTimeToMinutes(timePart);
    if (parsedDate == null || parsedMinutes == null) return null;

    return _ParsedBookingSchedule(
      date: parsedDate,
      startMinutes: parsedMinutes,
      durationMinutes: duration,
    );
  }

  static DateTime? _parseDate(String raw, DateTime now) {
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) return null;
    final today = DateTime(now.year, now.month, now.day);

    if (lower == 'today' || lower.startsWith('today ')) return today;
    if (lower == 'tomorrow' || lower.startsWith('tomorrow ')) {
      return today.add(const Duration(days: 1));
    }
    if (lower == 'yesterday' || lower.startsWith('yesterday ')) {
      return today.subtract(const Duration(days: 1));
    }

    // ISO: YYYY-MM-DD
    final isoMatch = RegExp(r'(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(lower);
    if (isoMatch != null) {
      final y = int.tryParse(isoMatch.group(1)!);
      final m = int.tryParse(isoMatch.group(2)!);
      final d = int.tryParse(isoMatch.group(3)!);
      if (y != null && m != null && d != null && m >= 1 && m <= 12 && d >= 1 && d <= 31) {
        return DateTime(y, m, d);
      }
    }

    // "26 Dec 2026" or "26 Dec"
    final dayMonthYear = RegExp(
      r'(\d{1,2})\s+([a-z]{3})[a-z]*(?:[,\s]+(\d{4}))?',
    ).firstMatch(lower);
    if (dayMonthYear != null) {
      final d = int.tryParse(dayMonthYear.group(1)!);
      final m = _monthMap[dayMonthYear.group(2)!];
      final explicitYear = int.tryParse(dayMonthYear.group(3) ?? '');
      if (d != null && m != null && d >= 1 && d <= 31) {
        return _resolveYear(m, d, explicitYear, today);
      }
    }

    // "Mon, Dec 28" or "Aug 25, 2024" or "Dec 28"
    final monthDayYear = RegExp(
      r'([a-z]{3})[a-z]*\s+(\d{1,2})(?:[,\s]+(\d{4}))?',
    ).firstMatch(lower);
    if (monthDayYear != null) {
      final m = _monthMap[monthDayYear.group(1)!];
      final d = int.tryParse(monthDayYear.group(2)!);
      final explicitYear = int.tryParse(monthDayYear.group(3) ?? '');
      if (m != null && d != null && d >= 1 && d <= 31) {
        return _resolveYear(m, d, explicitYear, today);
      }
    }

    return null;
  }

  static DateTime _resolveYear(
    int month,
    int day,
    int? explicitYear,
    DateTime today,
  ) {
    if (explicitYear != null) {
      return DateTime(explicitYear, month, day);
    }
    var candidate = DateTime(today.year, month, day);
    // Handle year boundary (e.g., today is Dec 27 and booking is Jan 2).
    if (candidate.difference(today).inDays < -180) {
      candidate = DateTime(today.year + 1, month, day);
    }
    return candidate;
  }

  /// Parses shift labels like `10:00 AM – 7:00 PM`, `10:00 AM - 7:00 PM`,
  /// or `10:00-19:00` into `(startMinutes, endMinutes)`.
  static (int, int)? _parseShiftRange(String shiftLabel) {
    final trimmed = shiftLabel.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split(RegExp(r'\s*[–—-]\s*|\s+to\s+', caseSensitive: false));
    if (parts.length != 2) return null;
    final start = parseTimeToMinutes(parts[0]);
    final end = parseTimeToMinutes(parts[1]);
    if (start == null || end == null || end <= start) return null;
    return (start, end);
  }

  /// Parses `10:00 AM`, `4:30 PM`, or `16:30` into minutes since midnight.
  static int? parseTimeToMinutes(String raw) {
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
}
