import 'package:get/get.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/bindings/merchant_account_binding.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/bindings/merchant_bookings_binding.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/bindings/merchant_dashboard_binding.dart';
import 'package:naiyo/features/salon_merchant/insights/presentation/bindings/merchant_insights_binding.dart';
import 'package:naiyo/features/salon_merchant/shell/presentation/controllers/merchant_shell_controller.dart';

class MerchantShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MerchantShellController>(MerchantShellController.new);
    MerchantDashboardBinding().dependencies();
    MerchantBookingsBinding().dependencies();
    MerchantInsightsBinding().dependencies();
    MerchantAccountBinding().dependencies();
  }
}
