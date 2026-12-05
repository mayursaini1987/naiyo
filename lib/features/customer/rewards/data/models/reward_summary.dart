/// Domain entity representing the customer's wallet coins, spin availability, and referral perks.
class RewardSummary {
  const RewardSummary({
    required this.coinsBalance,
    required this.freeSpinsAvailable,
    required this.wheelPrizes,
    required this.referralCode,
    required this.referralTitle,
    required this.referralDescription,
  });

  final int coinsBalance;
  final int freeSpinsAvailable;
  final List<String> wheelPrizes;
  final String referralCode;
  final String referralTitle;
  final String referralDescription;

  RewardSummary copyWith({
    int? coinsBalance,
    int? freeSpinsAvailable,
  }) {
    return RewardSummary(
      coinsBalance: coinsBalance ?? this.coinsBalance,
      freeSpinsAvailable: freeSpinsAvailable ?? this.freeSpinsAvailable,
      wheelPrizes: wheelPrizes,
      referralCode: referralCode,
      referralTitle: referralTitle,
      referralDescription: referralDescription,
    );
  }
}
