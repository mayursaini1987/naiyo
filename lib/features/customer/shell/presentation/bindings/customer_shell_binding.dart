import 'package:get/get.dart';
import 'package:naiyo/features/customer/home/presentation/bindings/customer_home_binding.dart';
import 'package:naiyo/features/customer/rewards/presentation/bindings/customer_rewards_binding.dart';
import 'package:naiyo/features/customer/shell/presentation/viewmodels/customer_shell_viewmodel.dart';

class CustomerShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CustomerShellViewModel>(CustomerShellViewModel.new);
    CustomerHomeBinding().dependencies();
    CustomerRewardsBinding().dependencies();
  }
}
