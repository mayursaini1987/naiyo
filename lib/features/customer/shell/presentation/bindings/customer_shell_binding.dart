import 'package:get/get.dart';
import 'package:naiyo/features/customer/booking/presentation/bindings/customer_booking_binding.dart';
import 'package:naiyo/features/customer/home/presentation/bindings/customer_home_binding.dart';
import 'package:naiyo/features/customer/profile/presentation/bindings/customer_profile_binding.dart';
import 'package:naiyo/features/customer/rewards/presentation/bindings/customer_rewards_binding.dart';
import 'package:naiyo/features/customer/shell/presentation/controllers/customer_shell_controller.dart';

class CustomerShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerShellController>(CustomerShellController.new);
    CustomerHomeBinding().dependencies();
    CustomerRewardsBinding().dependencies();
    CustomerBookingBinding().dependencies();
    CustomerProfileBinding().dependencies();
  }
}
