import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/reward_summary.dart';
import 'package:naiyo/features/customer/rewards/domain/repositories/customer_rewards_repository.dart';

class GetRewardSummaryUseCase implements UseCase<RewardSummary, NoParams> {
  const GetRewardSummaryUseCase(this._repository);

  final CustomerRewardsRepository _repository;

  @override
  Future<Result<RewardSummary>> call(NoParams params) {
    return _repository.getRewardSummary();
  }
}
