import 'package:naiyo/core/utils/profile_validators.dart';

/// A haircut service's base price and the gender it is offered to.
class HaircutPrice {
  const HaircutPrice({required this.amount, this.gender});

  final double amount;
  final String? gender;

  static HaircutPrice? fromService(Map<String, dynamic> json) {
    final name = (json['name'] ?? json['service_name'] ?? '')
        .toString()
        .toLowerCase();
    final category = (json['category'] ?? '').toString().toLowerCase();
    final haircut =
        RegExp(r'hair\s*cut|hair\s*cutting').hasMatch(name) ||
        RegExp(r'hair\s*cut').hasMatch(category);
    if (!haircut) return null;

    final raw = json['base_price'] ?? json['basePrice'] ?? json['price'];
    final amount = raw is num
        ? raw.toDouble()
        : double.tryParse(raw?.toString() ?? '');
    if (amount == null || !amount.isFinite || amount < 0) return null;

    final explicit =
        (json['gender'] ?? json['target_gender'] ?? json['targetGender'])
            ?.toString()
            .trim()
            .toLowerCase();
    final description = '$name $category';
    String? gender;
    if (explicit != null &&
        explicit.isNotEmpty &&
        !const ['unisex', 'all', 'both', 'any'].contains(explicit)) {
      gender = ProfileValidators.normalizeGender(explicit);
      if (gender == null) return null;
    } else if (explicit == null || explicit.isEmpty) {
      if (RegExp(r'\b(women|womens|female|ladies)\b').hasMatch(description)) {
        gender = 'Female';
      } else if (RegExp(r'\b(men|mens|male|gents)\b').hasMatch(description)) {
        gender = 'Male';
      }
    }
    return HaircutPrice(amount: amount, gender: gender);
  }

  static double? forGender(Iterable<HaircutPrice> prices, String? userGender) {
    final normalized = ProfileValidators.normalizeGender(userGender);
    final matching = prices.where(
      (p) => p.gender == normalized && normalized != null,
    );
    final candidates = matching.isNotEmpty
        ? matching
        : prices.where((p) => p.gender == null);
    if (candidates.isEmpty) return null;
    return candidates.map((p) => p.amount).reduce((a, b) => a < b ? a : b);
  }
}
