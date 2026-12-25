/// The identifying details and price used to select a studio's list-card price.
class SalonServicePrice {
  const SalonServicePrice({
    required this.id,
    required this.name,
    required this.amount,
  });

  final String id;
  final String name;
  final double amount;

  static SalonServicePrice? fromJson(Map<String, dynamic> json) {
    final id = (json['service_id'] ?? json['serviceId'] ?? json['id'] ?? '')
        .toString()
        .trim();
    final name =
        (json['service_name'] ?? json['serviceName'] ?? json['name'] ?? '')
            .toString()
            .trim();
    final rawAmount =
        json['base_price'] ?? json['basePrice'] ?? json['price'];
    final amount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '');

    if (name.isEmpty || amount == null || !amount.isFinite || amount < 0) {
      return null;
    }

    return SalonServicePrice(id: id, name: name, amount: amount);
  }
}
