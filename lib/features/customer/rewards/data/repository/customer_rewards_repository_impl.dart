import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/network/api_endpoints.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/rewards/data/models/reward_models.dart';
import 'package:naiyo/features/customer/rewards/data/models/reward_summary.dart';
import 'package:naiyo/features/customer/rewards/data/models/spin_outcome.dart';
import 'package:naiyo/features/customer/rewards/data/repository/customer_rewards_repository.dart';

final class CustomerRewardsRepositoryImpl implements CustomerRewardsRepository {
  CustomerRewardsRepositoryImpl({ApiClient? apiClient}) : _api = apiClient;

  final ApiClient? _api;
  int _freeSpins = 1;

  static const List<String> _prizes = [
    '+50 Coins',
    'Free Massage',
    '+25 Coins',
    '15% Off Cut',
    '+100 Coins',
    'Hot Towel',
  ];

  @override
  Future<Result<RewardSummary>> getRewardSummary() async {
    final api = _api;
    if (api != null) {
      final response = await api.get(ApiEndpoints.rewards);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(RewardSummaryModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      return Success(
        RewardSummaryModel(
          coinsBalance: 240,
          freeSpinsAvailable: _freeSpins,
          wheelPrizes: _prizes,
          referralCode: 'NAIYO-AARAV',
          referralTitle: 'Refer & Earn 100 Coins',
          referralDescription:
              'Friends get \$10 off their first haircut; you earn 100 wallet coins after their QR check-in.',
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Unable to load rewards: $e'));
    }
  }

  @override
  Future<Result<SpinOutcome>> spinWheel() async {
    final api = _api;
    if (api != null) {
      final response = await api.post(ApiEndpoints.rewardsSpin);
      return response.fold(
        onFailure: ResultError.new,
        onSuccess: (envelope) =>
            Success(SpinOutcomeModel.fromJson(extractApiMap(envelope))),
      );
    }

    try {
      if (_freeSpins <= 0) {
        return const ResultError(
          ValidationFailure('No free spins available right now.'),
        );
      }
      _freeSpins -= 1;
      return Success(
        SpinOutcomeModel(
          segmentIndex: 3,
          prizeLabel: '+50 Wallet Coins',
          coinsWon: 50,
          remainingSpins: _freeSpins,
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Spin failed: $e'));
    }
  }
}
