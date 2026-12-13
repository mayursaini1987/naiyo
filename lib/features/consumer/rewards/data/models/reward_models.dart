import 'package:naiyo/core/network/json_parsers.dart';
import 'package:naiyo/features/consumer/rewards/data/models/reward_summary.dart';
import 'package:naiyo/features/consumer/rewards/data/models/spin_outcome.dart';

class RewardSummaryModel extends RewardSummary {
  const RewardSummaryModel({
    required super.coinsBalance,
    required super.freeSpinsAvailable,
    required super.wheelPrizes,
    required super.referralCode,
    required super.referralTitle,
    required super.referralDescription,
  });

  factory RewardSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawPrizes = json['wheelPrizes'] as List<dynamic>? ?? const [];
    final prizes = rawPrizes.map((p) => p.toString()).toList();
    return RewardSummaryModel(
      coinsBalance: parseJsonInt(json['coinsBalance'] ?? json['points']),
      freeSpinsAvailable: parseJsonInt(json['freeSpinsAvailable'], 1),
      wheelPrizes: prizes.isNotEmpty
          ? prizes
          : const [
              '+50 Coins',
              'Free Massage',
              '+25 Coins',
              '15% Off Cut',
              '+100 Coins',
              'Hot Towel',
            ],
      referralCode: parseJsonString(json['referralCode'], 'NAIYO-REF'),
      referralTitle: parseJsonString(
        json['referralTitle'],
        'Refer & Earn 100 Coins',
      ),
      referralDescription: parseJsonString(
        json['referralDescription'],
        'Friends get \$10 off their first haircut; you earn 100 wallet coins after their QR check-in.',
      ),
    );
  }
}

class SpinOutcomeModel extends SpinOutcome {
  const SpinOutcomeModel({
    required super.segmentIndex,
    required super.prizeLabel,
    required super.coinsWon,
    required super.remainingSpins,
  });

  factory SpinOutcomeModel.fromJson(Map<String, dynamic> json) {
    return SpinOutcomeModel(
      segmentIndex: parseJsonInt(json['segmentIndex']),
      prizeLabel: parseJsonString(
        json['prizeLabel'] ?? json['label'] ?? json['prize'],
      ),
      coinsWon: parseJsonInt(json['coinsWon']),
      remainingSpins: parseJsonInt(json['remainingSpins']),
    );
  }
}
