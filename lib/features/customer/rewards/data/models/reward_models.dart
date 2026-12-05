import 'package:naiyo/features/customer/rewards/domain/entities/reward_summary.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/spin_outcome.dart';

class RewardSummaryModel extends RewardSummary {
  const RewardSummaryModel({
    required super.coinsBalance,
    required super.freeSpinsAvailable,
    required super.wheelPrizes,
    required super.referralCode,
    required super.referralTitle,
    required super.referralDescription,
  });
}

class SpinOutcomeModel extends SpinOutcome {
  const SpinOutcomeModel({
    required super.segmentIndex,
    required super.prizeLabel,
    required super.coinsWon,
    required super.remainingSpins,
  });
}
