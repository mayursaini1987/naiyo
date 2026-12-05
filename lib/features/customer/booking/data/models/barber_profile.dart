/// Barber profile selectable for a booked appointment slot.
class BarberProfile {
  const BarberProfile({
    required this.id,
    required this.name,
    required this.rating,
    required this.availableSlot,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final double rating;
  final String availableSlot;
  final String? avatarUrl;
}
