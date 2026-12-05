import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/staff_member_status.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/repositories/owner_dashboard_repository.dart';

class ToggleStaffFloorStatusUseCase
    implements UseCase<StaffMemberStatus, String> {
  const ToggleStaffFloorStatusUseCase(this._repository);

  final OwnerDashboardRepository _repository;

  @override
  Future<Result<StaffMemberStatus>> call(String staffId) {
    return _repository.toggleStaffFloorStatus(staffId);
  }
}
