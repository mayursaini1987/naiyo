import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/reward_summary.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/spin_outcome.dart';

/// Contract for wallet coins, spin wheel perks, and referral rewards.
abstract interface class CustomerRewardsRepository {
  Future<Result<RewardSummary>> getRewardSummary();
  Future<Result<SpinOutcome>> spinWheel();
}
