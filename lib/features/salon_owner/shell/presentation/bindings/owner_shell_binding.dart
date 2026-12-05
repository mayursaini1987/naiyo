import 'package:get/get.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/bindings/owner_dashboard_binding.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/viewmodels/owner_shell_viewmodel.dart';

class OwnerShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OwnerShellViewModel>(OwnerShellViewModel.new);
    OwnerDashboardBinding().dependencies();
  }
}
