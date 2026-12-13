import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/models/merchant_dashboard.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/models/staff_member_status.dart';

/// Contract for Salon Merchant Home dashboard data and availability toggles.
abstract interface class MerchantDashboardRepository {
  Future<Result<MerchantDashboard>> getDashboard();
  Future<Result<bool>> toggleStudioAvailability(bool isAcceptingBookings);
  Future<Result<StaffMemberStatus>> toggleStaffFloorStatus(String staffId);
}
