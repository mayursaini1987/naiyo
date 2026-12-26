/// Helpers for scheduling walk-in client arrival dates and times.
library;

/// Returns the next 15-minute slot at or after [now].
///
/// Used as a safe default for walk-in arrivals so the preselected value is
/// always current or in the future.
DateTime nextArrivalSlot([DateTime? now]) {
  final reference = now ?? DateTime.now();
  final totalMinutes = reference.hour * 60 + reference.minute;
  final roundedMinutes = ((totalMinutes + 14) ~/ 15) * 15;
  final slot = DateTime(
    reference.year,
    reference.month,
    reference.day,
  ).add(Duration(minutes: roundedMinutes));
  return slot;
}

/// Whether [arrival] is at the current minute or in the future.
bool isCurrentOrFutureArrival(DateTime arrival, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final currentMinute = DateTime(
    reference.year,
    reference.month,
    reference.day,
    reference.hour,
    reference.minute,
  );
  final arrivalMinute = DateTime(
    arrival.year,
    arrival.month,
    arrival.day,
    arrival.hour,
    arrival.minute,
  );
  return !arrivalMinute.isBefore(currentMinute);
}

/// Formats a date as `26 Dec 2026`.
String formatArrivalDate(DateTime date) {
  const months = <String>[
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
  final day = date.day.toString().padLeft(2, '0');
  final month = months[date.month - 1];
  return '$day $month ${date.year}';
}

/// Formats a time as `04:30 PM`.
String formatArrivalTime(DateTime date) {
  final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour >= 12 ? 'PM' : 'AM';
  return '${hour12.toString().padLeft(2, '0')}:$minute $suffix';
}
