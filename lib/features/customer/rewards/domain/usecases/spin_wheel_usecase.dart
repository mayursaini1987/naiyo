import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/rewards/domain/entities/spin_outcome.dart';
import 'package:naiyo/features/customer/rewards/domain/repositories/customer_rewards_repository.dart';

class SpinWheelUseCase implements UseCase<SpinOutcome, NoParams> {
  const SpinWheelUseCase(this._repository);

  final CustomerRewardsRepository _repository;

  @override
  Future<Result<SpinOutcome>> call(NoParams params) {
    return _repository.spinWheel();
  }
}
