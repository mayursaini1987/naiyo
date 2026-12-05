import 'package:naiyo/core/errors/exceptions.dart';
import 'package:naiyo/features/customer/rewards/data/models/reward_models.dart';

/// Remote API contract for Customer Rewards, Spin Wheel, and Referral codes.
abstract interface class CustomerRewardsRemoteDataSource {
  Future<RewardSummaryModel> fetchRewardSummary();
  Future<SpinOutcomeModel> executeSpin();
}

final class CustomerRewardsRemoteDataSourceImpl
    implements CustomerRewardsRemoteDataSource {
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
  Future<RewardSummaryModel> fetchRewardSummary() async {
    return RewardSummaryModel(
      coinsBalance: 240,
      freeSpinsAvailable: _freeSpins,
      wheelPrizes: _prizes,
      referralCode: 'NAIYO-AARAV',
      referralTitle: 'Refer & Earn 100 Coins',
      referralDescription:
          'Friends get \$10 off their first haircut; you earn 100 wallet coins after their QR check-in.',
    );
  }

  @override
  Future<SpinOutcomeModel> executeSpin() async {
    if (_freeSpins <= 0) {
      throw const ValidationException('No free spins available right now.');
    }
    _freeSpins -= 1;
    return SpinOutcomeModel(
      segmentIndex: 3,
      prizeLabel: '+50 Wallet Coins',
      coinsWon: 50,
      remainingSpins: _freeSpins,
    );
  }
}
