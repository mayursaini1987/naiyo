import 'package:get/get.dart';
import 'package:naiyo/features/customer/rewards/data/datasources/customer_rewards_remote_datasource.dart';
import 'package:naiyo/features/customer/rewards/data/repositories/customer_rewards_repository_impl.dart';
import 'package:naiyo/features/customer/rewards/domain/repositories/customer_rewards_repository.dart';
import 'package:naiyo/features/customer/rewards/domain/usecases/get_reward_summary_usecase.dart';
import 'package:naiyo/features/customer/rewards/domain/usecases/spin_wheel_usecase.dart';
import 'package:naiyo/features/customer/rewards/presentation/viewmodels/customer_rewards_viewmodel.dart';

class CustomerRewardsBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerRewardsRemoteDataSource>()) {
      Get.lazyPut<CustomerRewardsRemoteDataSource>(
        CustomerRewardsRemoteDataSourceImpl.new,
      );
    }
    if (!Get.isRegistered<CustomerRewardsRepository>()) {
      Get.lazyPut<CustomerRewardsRepository>(
        () => CustomerRewardsRepositoryImpl(
          Get.find<CustomerRewardsRemoteDataSource>(),
        ),
      );
    }
    if (!Get.isRegistered<GetRewardSummaryUseCase>()) {
      Get.lazyPut(
        () => GetRewardSummaryUseCase(Get.find<CustomerRewardsRepository>()),
      );
    }
    if (!Get.isRegistered<SpinWheelUseCase>()) {
      Get.lazyPut(
        () => SpinWheelUseCase(Get.find<CustomerRewardsRepository>()),
      );
    }
    if (!Get.isRegistered<CustomerRewardsViewModel>()) {
      Get.lazyPut<CustomerRewardsViewModel>(
        () => CustomerRewardsViewModel(
          getRewardSummaryUseCase: Get.find<GetRewardSummaryUseCase>(),
          spinWheelUseCase: Get.find<SpinWheelUseCase>(),
        ),
      );
    }
  }
}
