/// Domain entity representing a service item in the salon's catalog.
class OwnerServiceItem {
  const OwnerServiceItem({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMinutes,
    required this.price,
    required this.description,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String category;
  final int durationMinutes;
  final double price;
  final String description;
  final bool isActive;

  OwnerServiceItem copyWith({
    String? name,
    String? category,
    int? durationMinutes,
    double? price,
    String? description,
    bool? isActive,
  }) {
    return OwnerServiceItem(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }
}
