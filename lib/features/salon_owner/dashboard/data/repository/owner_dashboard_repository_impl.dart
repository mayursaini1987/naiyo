import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/models/owner_dashboard.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/models/owner_dashboard_model.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/models/staff_member_status.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/repository/owner_dashboard_repository.dart';

final class OwnerDashboardRepositoryImpl implements OwnerDashboardRepository {
  bool _isAcceptingBookings = true;
  final List<StaffMemberStatusModel> _staff = [
    const StaffMemberStatusModel(
      id: 'staff_julien',
      name: 'Julien',
      isOnFloor: true,
    ),
    const StaffMemberStatusModel(
      id: 'staff_elena',
      name: 'Elena',
      isOnFloor: true,
    ),
    const StaffMemberStatusModel(
      id: 'staff_marcus',
      name: 'Marcus',
      isOnFloor: true,
    ),
  ];

  @override
  Future<Result<OwnerDashboard>> getDashboard() async {
    try {
      final activeCount = _staff.where((s) => s.isOnFloor).length;
      return Success(
        OwnerDashboardModel(
          studioName: 'Maison Noir',
          isVerified: true,
          isAcceptingBookings: _isAcceptingBookings,
          activeChairsCount: activeCount,
          nextSlot: '4:30 PM',
          staff: List<StaffMemberStatus>.unmodifiable(_staff),
          activeServicesCount: 12,
          serviceScorePercent: 98,
          averageRating: 4.9,
          reviewCount: 240,
          isVerificationDone: true,
          verificationSubtitle: 'GST & bank clear',
          hasUnreadNotifications: true,
          ownerInitial: 'P',
        ),
      );
    } catch (e) {
      return ResultError(ServerFailure('Unable to load studio dashboard: $e'));
    }
  }

  @override
  Future<Result<bool>> toggleStudioAvailability(bool isAcceptingBookings) async {
    try {
      _isAcceptingBookings = isAcceptingBookings;
      return Success(_isAcceptingBookings);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update studio status: $e'));
    }
  }

  @override
  Future<Result<StaffMemberStatus>> toggleStaffFloorStatus(
    String staffId,
  ) async {
    try {
      final index = _staff.indexWhere((s) => s.id == staffId);
      if (index == -1) {
        return const ResultError(ServerFailure('Staff member not found.'));
      }
      final current = _staff[index];
      final updated = StaffMemberStatusModel(
        id: current.id,
        name: current.name,
        isOnFloor: !current.isOnFloor,
        avatarUrl: current.avatarUrl,
      );
      _staff[index] = updated;
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update staff status: $e'));
    }
  }
}
