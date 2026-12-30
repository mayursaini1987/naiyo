/// Barber or stylist profile selectable for a booked appointment slot.
class BarberProfile {
  const BarberProfile({
    required this.id,
    required this.name,
    required this.rating,
    required this.availableSlot,
    this.reviewCount = 0,
    this.roleDesignation,
    this.specialty,
    this.avatarUrl,
    this.experienceYears,
    this.bio,
    this.isOnFloor = false,
    this.isVerified = false,
  });

  final String id;
  final String name;
  final double rating;
  final String availableSlot;
  final int reviewCount;
  final String? roleDesignation;
  final String? specialty;
  final String? avatarUrl;
  final int? experienceYears;
  final String? bio;
  final bool isOnFloor;
  final bool isVerified;
}
