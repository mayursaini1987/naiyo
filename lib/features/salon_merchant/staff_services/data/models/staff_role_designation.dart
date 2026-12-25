class StaffRoleDesignation {
  const StaffRoleDesignation({
    required this.id,
    required this.name,
    this.displayOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final int displayOrder;
  final bool isActive;

  factory StaffRoleDesignation.fromJson(Map<String, dynamic> json) {
    return StaffRoleDesignation(
      id: json['id']?.toString().trim() ?? '',
      name: json['name']?.toString().trim() ?? '',
      displayOrder:
          int.tryParse(json['displayOrder']?.toString() ?? '') ??
          int.tryParse(json['display_order']?.toString() ?? '') ??
          0,
      isActive:
          json['isActive'] == true ||
          json['is_active'] == true ||
          json['isActive']?.toString() == '1' ||
          json['is_active']?.toString() == '1',
    );
  }
}
