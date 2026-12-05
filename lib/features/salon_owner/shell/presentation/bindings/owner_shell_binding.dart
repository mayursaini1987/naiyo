import 'package:get/get.dart';
import 'package:naiyo/features/salon_owner/account/presentation/bindings/owner_account_binding.dart';
import 'package:naiyo/features/salon_owner/bookings/presentation/bindings/owner_bookings_binding.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/bindings/owner_dashboard_binding.dart';
import 'package:naiyo/features/salon_owner/insights/presentation/bindings/owner_insights_binding.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/controllers/owner_shell_controller.dart';

class OwnerShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OwnerShellController>(OwnerShellController.new);
    OwnerDashboardBinding().dependencies();
    OwnerBookingsBinding().dependencies();
    OwnerInsightsBinding().dependencies();
    OwnerAccountBinding().dependencies();
  }
}
