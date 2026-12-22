/// Represents a barber/staff member's live floor availability on the merchant dashboard.
class StaffMemberStatus {
  const StaffMemberStatus({
    required this.id,
    required this.name,
    required this.isOnFloor,
    this.roleDesignation,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final bool isOnFloor;
  final String? roleDesignation;
  final String? avatarUrl;

  StaffMemberStatus copyWith({
    bool? isOnFloor,
    String? roleDesignation,
  }) {
    return StaffMemberStatus(
      id: id,
      name: name,
      isOnFloor: isOnFloor ?? this.isOnFloor,
      roleDesignation: roleDesignation ?? this.roleDesignation,
      avatarUrl: avatarUrl,
    );
  }
}
