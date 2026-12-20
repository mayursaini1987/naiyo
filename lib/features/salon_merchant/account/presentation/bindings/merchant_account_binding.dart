import 'package:get/get.dart';
import 'package:naiyo/core/network/api_client.dart';
import 'package:naiyo/core/services/storage_service.dart';
import 'package:naiyo/features/salon_merchant/account/data/repository/merchant_account_repository.dart';
import 'package:naiyo/features/salon_merchant/account/data/repository/merchant_account_repository_impl.dart';
import 'package:naiyo/features/salon_merchant/account/presentation/controllers/merchant_account_controller.dart';
import 'package:naiyo/features/shared/auth/data/services/social_auth_service.dart';

class MerchantAccountBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MerchantAccountRepository>()) {
      Get.lazyPut<MerchantAccountRepository>(
        () => MerchantAccountRepositoryImpl(
          apiClient: Get.isRegistered<ApiClient>()
              ? Get.find<ApiClient>()
              : null,
          storageService: Get.isRegistered<StorageService>()
              ? Get.find<StorageService>()
              : null,
          socialAuthService: Get.isRegistered<SocialAuthService>()
              ? Get.find<SocialAuthService>()
              : null,
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<MerchantAccountController>()) {
      Get.lazyPut<MerchantAccountController>(
        () => MerchantAccountController(
          repository: Get.find<MerchantAccountRepository>(),
        ),
      );
    }
  }
}
