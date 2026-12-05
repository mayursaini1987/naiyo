import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/repositories/owner_dashboard_repository.dart';

class ToggleStudioAvailabilityUseCase implements UseCase<bool, bool> {
  const ToggleStudioAvailabilityUseCase(this._repository);

  final OwnerDashboardRepository _repository;

  @override
  Future<Result<bool>> call(bool isAcceptingBookings) {
    return _repository.toggleStudioAvailability(isAcceptingBookings);
  }
}
