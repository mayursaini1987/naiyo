/// Represents a barber/staff member's live floor availability on the merchant dashboard.
class StaffMemberStatus {
  const StaffMemberStatus({
    required this.id,
    required this.name,
    required this.isOnFloor,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final bool isOnFloor;
  final String? avatarUrl;

  StaffMemberStatus copyWith({bool? isOnFloor}) {
    return StaffMemberStatus(
      id: id,
      name: name,
      isOnFloor: isOnFloor ?? this.isOnFloor,
      avatarUrl: avatarUrl,
    );
  }
}
