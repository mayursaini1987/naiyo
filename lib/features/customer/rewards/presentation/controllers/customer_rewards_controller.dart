import 'package:get/get.dart';
import 'package:naiyo/features/customer/rewards/data/models/reward_summary.dart';
import 'package:naiyo/features/customer/rewards/data/models/spin_outcome.dart';
import 'package:naiyo/features/customer/rewards/data/repository/customer_rewards_repository.dart';

/// GetX Controller managing wallet coins, spin-to-win wheel, and referrals.
class CustomerRewardsController extends GetxController {
  CustomerRewardsController({required this._repository});

  final CustomerRewardsRepository _repository;

  final Rxn<RewardSummary> summary = Rxn<RewardSummary>();
  final RxDouble wheelTurns = 0.0.obs;
  final Rxn<SpinOutcome> lastSpinOutcome = Rxn<SpinOutcome>();

  final RxBool isLoading = false.obs;
  final RxBool isSpinning = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadRewards();
  }

  Future<void> loadRewards() async {
    isLoading.value = true;
    errorMessage.value = null;

    final result = await _repository.getRewardSummary();

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (loaded) => summary.value = loaded,
    );
  }

  void addCoins(int amount) {
    final current = summary.value;
    if (current == null || amount <= 0) return;
    summary.value = current.copyWith(
      coinsBalance: current.coinsBalance + amount,
    );
  }

  Future<SpinOutcome?> spinTheWheel() async {
    final current = summary.value;
    if (current == null ||
        isSpinning.value ||
        current.freeSpinsAvailable <= 0) {
      return null;
    }

    isSpinning.value = true;
    errorMessage.value = null;

    final result = await _repository.spinWheel();
    SpinOutcome? outcome;

    result.fold(
      onFailure: (failure) {
        isSpinning.value = false;
        errorMessage.value = failure.message;
      },
      onSuccess: (spinResult) {
        outcome = spinResult;
        wheelTurns.value += 3.0 + (spinResult.segmentIndex / 6.0);
        lastSpinOutcome.value = spinResult;
        summary.value = current.copyWith(
          coinsBalance: current.coinsBalance + spinResult.coinsWon,
          freeSpinsAvailable: spinResult.remainingSpins,
        );
        isSpinning.value = false;
      },
    );

    return outcome;
  }
}
