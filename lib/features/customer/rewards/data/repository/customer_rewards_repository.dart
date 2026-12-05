import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/rewards/data/models/reward_summary.dart';
import 'package:naiyo/features/customer/rewards/data/models/spin_outcome.dart';

/// Contract for wallet coins, spin wheel perks, and referral rewards.
abstract interface class CustomerRewardsRepository {
  Future<Result<RewardSummary>> getRewardSummary();
  Future<Result<SpinOutcome>> spinWheel();
}
