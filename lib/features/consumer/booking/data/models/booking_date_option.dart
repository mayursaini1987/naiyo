/// Date chip item shown in the booking date selector.
class BookingDateOption {
  const BookingDateOption({
    required this.id,
    required this.topLabel,
    required this.dateLabel,
    this.fullDateLabel,
  });

  final String id;
  final String topLabel;
  final String dateLabel;
  final String? fullDateLabel;

  /// Compact single-line pill label (e.g. "Mon 12").
  String get chipLabel => '$topLabel $dateLabel';

  /// Expanded date label shown in receipts and checkout summaries.
  String get ticketLabel => fullDateLabel ?? '$topLabel, $dateLabel';
}
