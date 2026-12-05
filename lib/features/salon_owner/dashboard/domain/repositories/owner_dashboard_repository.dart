import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/owner_dashboard.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/entities/staff_member_status.dart';

/// Contract for Salon Owner Home dashboard data and availability toggles.
abstract interface class OwnerDashboardRepository {
  Future<Result<OwnerDashboard>> getDashboard();
  Future<Result<bool>> toggleStudioAvailability(bool isAcceptingBookings);
  Future<Result<StaffMemberStatus>> toggleStaffFloorStatus(String staffId);
}
