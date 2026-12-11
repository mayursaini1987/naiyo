/// Domain entity representing a barber or stylist on a salon owner's roster.
class OwnerStaffMember {
  const OwnerStaffMember({
    required this.id,
    required this.name,
    required this.specialty,
    required this.experienceYears,
    required this.rating,
    required this.shiftLabel,
    required this.isOnFloor,
    required this.isIdVerified,
    required this.isSelfieVerified,
  });

  final String id;
  final String name;
  final String specialty;
  final int experienceYears;
  final double rating;
  final String shiftLabel;
  final bool isOnFloor;
  final bool isIdVerified;
  final bool isSelfieVerified;

  bool get isFullyVerified => isIdVerified && isSelfieVerified;

  OwnerStaffMember copyWith({
    String? name,
    String? specialty,
    int? experienceYears,
    double? rating,
    String? shiftLabel,
    bool? isOnFloor,
    bool? isIdVerified,
    bool? isSelfieVerified,
  }) {
    return OwnerStaffMember(
      id: id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      experienceYears: experienceYears ?? this.experienceYears,
      rating: rating ?? this.rating,
      shiftLabel: shiftLabel ?? this.shiftLabel,
      isOnFloor: isOnFloor ?? this.isOnFloor,
      isIdVerified: isIdVerified ?? this.isIdVerified,
      isSelfieVerified: isSelfieVerified ?? this.isSelfieVerified,
    );
  }
}
