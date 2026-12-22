/// Barber or stylist profile selectable for a booked appointment slot.
class BarberProfile {
  const BarberProfile({
    required this.id,
    required this.name,
    required this.rating,
    required this.availableSlot,
    this.reviewCount = 42,
    this.roleDesignation,
    this.specialty,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final double rating;
  final String availableSlot;
  final int reviewCount;
  final String? roleDesignation;
  final String? specialty;
  final String? avatarUrl;
}
