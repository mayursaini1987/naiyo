/// Service offering selectable during customer booking.
class SalonServiceItem {
  const SalonServiceItem({
    required this.id,
    required this.name,
    required this.durationMinutes,
    required this.shortTagline,
    required this.fullDescription,
    required this.price,
    this.imageAsset,
  });

  final String id;
  final String name;
  final int durationMinutes;
  final String shortTagline;
  final String fullDescription;
  final double price;
  final String? imageAsset;
}
