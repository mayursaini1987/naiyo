import 'package:get/get.dart';
import 'package:naiyo/features/customer/home/data/datasources/customer_home_remote_datasource.dart';
import 'package:naiyo/features/customer/home/data/repositories/customer_home_repository_impl.dart';
import 'package:naiyo/features/customer/home/domain/repositories/customer_home_repository.dart';
import 'package:naiyo/features/customer/home/domain/usecases/get_home_feed_usecase.dart';
import 'package:naiyo/features/customer/home/domain/usecases/get_search_suggestions_usecase.dart';
import 'package:naiyo/features/customer/home/presentation/viewmodels/customer_home_viewmodel.dart';

/// Registers dependencies for the Customer Home discovery feature.
class CustomerHomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerHomeRemoteDataSource>()) {
      Get.lazyPut<CustomerHomeRemoteDataSource>(
        CustomerHomeRemoteDataSourceImpl.new,
      );
    }
    if (!Get.isRegistered<CustomerHomeRepository>()) {
      Get.lazyPut<CustomerHomeRepository>(
        () => CustomerHomeRepositoryImpl(
          Get.find<CustomerHomeRemoteDataSource>(),
        ),
      );
    }
    if (!Get.isRegistered<GetHomeFeedUseCase>()) {
      Get.lazyPut(
        () => GetHomeFeedUseCase(Get.find<CustomerHomeRepository>()),
      );
    }
    if (!Get.isRegistered<GetSearchSuggestionsUseCase>()) {
      Get.lazyPut(
        () => GetSearchSuggestionsUseCase(Get.find<CustomerHomeRepository>()),
      );
    }
    if (!Get.isRegistered<CustomerHomeViewModel>()) {
      Get.lazyPut<CustomerHomeViewModel>(
        () => CustomerHomeViewModel(
          getHomeFeedUseCase: Get.find<GetHomeFeedUseCase>(),
          getSearchSuggestionsUseCase: Get.find<GetSearchSuggestionsUseCase>(),
        ),
      );
    }
  }
}
