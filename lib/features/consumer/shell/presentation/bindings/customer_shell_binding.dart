import 'package:get/get.dart';
import 'package:naiyo/features/consumer/booking/presentation/bindings/customer_booking_binding.dart';
import 'package:naiyo/features/consumer/home/presentation/bindings/customer_home_binding.dart';
import 'package:naiyo/features/consumer/profile/presentation/bindings/customer_profile_binding.dart';
import 'package:naiyo/features/consumer/rewards/presentation/bindings/customer_rewards_binding.dart';
import 'package:naiyo/features/consumer/shell/presentation/controllers/customer_shell_controller.dart';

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
