import 'package:get/get.dart';
import 'package:naiyo/features/salon_owner/account/data/repository/owner_account_repository.dart';
import 'package:naiyo/features/salon_owner/account/data/repository/owner_account_repository_impl.dart';
import 'package:naiyo/features/salon_owner/account/presentation/controllers/owner_account_controller.dart';

class OwnerAccountBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OwnerAccountRepository>()) {
      Get.lazyPut<OwnerAccountRepository>(
        OwnerAccountRepositoryImpl.new,
        fenix: true,
      );
    }
    if (!Get.isRegistered<OwnerAccountController>()) {
      Get.lazyPut<OwnerAccountController>(
        () => OwnerAccountController(
          repository: Get.find<OwnerAccountRepository>(),
        ),
      );
    }
  }
}
