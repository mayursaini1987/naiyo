import 'package:naiyo/core/errors/failures.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/datasources/owner_dashboard_remote_datasource.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/owner_dashboard.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/staff_member_status.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/repositories/owner_dashboard_repository.dart';

final class OwnerDashboardRepositoryImpl implements OwnerDashboardRepository {
  const OwnerDashboardRepositoryImpl(this._remoteDataSource);

  final OwnerDashboardRemoteDataSource _remoteDataSource;

  @override
  Future<Result<OwnerDashboard>> getDashboard() async {
    try {
      final dashboard = await _remoteDataSource.fetchDashboard();
      return Success(dashboard);
    } catch (e) {
      return ResultError(ServerFailure('Unable to load studio dashboard: $e'));
    }
  }

  @override
  Future<Result<bool>> toggleStudioAvailability(bool isAcceptingBookings) async {
    try {
      final updated = await _remoteDataSource.setStudioAvailability(
        isAcceptingBookings,
      );
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update studio status: $e'));
    }
  }

  @override
  Future<Result<StaffMemberStatus>> toggleStaffFloorStatus(
    String staffId,
  ) async {
    try {
      final updated = await _remoteDataSource.toggleStaffFloorStatus(staffId);
      return Success(updated);
    } catch (e) {
      return ResultError(ServerFailure('Unable to update staff status: $e'));
    }
  }
}
