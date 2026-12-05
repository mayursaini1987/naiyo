/// Visual highlight state for each bar in the bookings chart.
enum BarHighlight { regular, peak, current }

/// Single bar point rendered inside the Studio Insights bookings chart.
class BookingBarPoint {
  const BookingBarPoint({
    required this.label,
    required this.value,
    this.highlight = BarHighlight.regular,
  });

  final String label;
  final int value;
  final BarHighlight highlight;
}
