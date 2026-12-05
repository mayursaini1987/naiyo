import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/owner_dashboard.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/repositories/owner_dashboard_repository.dart';

class GetOwnerDashboardUseCase implements UseCase<OwnerDashboard, NoParams> {
  const GetOwnerDashboardUseCase(this._repository);

  final OwnerDashboardRepository _repository;

  @override
  Future<Result<OwnerDashboard>> call(NoParams params) {
    return _repository.getDashboard();
  }
}
