import 'package:naiyo/core/errors/exceptions.dart';
import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/rewards/data/datasources/customer_rewards_remote_datasource.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/reward_summary.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/spin_outcome.dart';
import 'package:naiyo/features/customer/rewards/domain/repositories/customer_rewards_repository.dart';

final class CustomerRewardsRepositoryImpl implements CustomerRewardsRepository {
  const CustomerRewardsRepositoryImpl(this._remoteDataSource);

  final CustomerRewardsRemoteDataSource _remoteDataSource;

  @override
  Future<Result<RewardSummary>> getRewardSummary() async {
    try {
      final summary = await _remoteDataSource.fetchRewardSummary();
      return Success(summary);
    } catch (e) {
      return ResultError(ServerFailure('Unable to load rewards: $e'));
    }
  }

  @override
  Future<Result<SpinOutcome>> spinWheel() async {
    try {
      final outcome = await _remoteDataSource.executeSpin();
      return Success(outcome);
    } on ValidationException catch (e) {
      return ResultError(ValidationFailure(e.message));
    } catch (e) {
      return ResultError(ServerFailure('Spin failed: $e'));
    }
  }
}
