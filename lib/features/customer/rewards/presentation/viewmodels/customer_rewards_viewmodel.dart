import 'package:get/get.dart';
import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/reward_summary.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/spin_outcome.dart';
import 'package:naiyo/features/customer/rewards/domain/usecases/get_reward_summary_usecase.dart';
import 'package:naiyo/features/customer/rewards/domain/usecases/spin_wheel_usecase.dart';

/// MVVM ViewModel managing wallet coins, spin-to-win wheel, and referrals.
class CustomerRewardsViewModel extends GetxController {
  CustomerRewardsViewModel({
    required this._getRewardSummaryUseCase,
    required this._spinWheelUseCase,
  });

  final GetRewardSummaryUseCase _getRewardSummaryUseCase;
  final SpinWheelUseCase _spinWheelUseCase;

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

    final result = await _getRewardSummaryUseCase(const NoParams());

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
    if (current == null || isSpinning.value || current.freeSpinsAvailable <= 0) {
      return null;
    }

    isSpinning.value = true;
    errorMessage.value = null;

    final result = await _spinWheelUseCase(const NoParams());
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
