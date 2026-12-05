import 'package:get/get.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/datasources/owner_dashboard_remote_datasource.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/repositories/owner_dashboard_repository_impl.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/repositories/owner_dashboard_repository.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/usecases/get_owner_dashboard_usecase.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/usecases/toggle_staff_floor_status_usecase.dart';
import 'package:naiyo/features/salon_owner/dashboard/domain/usecases/toggle_studio_availability_usecase.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/viewmodels/owner_dashboard_viewmodel.dart';

class OwnerDashboardBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OwnerDashboardRemoteDataSource>()) {
      Get.lazyPut<OwnerDashboardRemoteDataSource>(
        OwnerDashboardRemoteDataSourceImpl.new,
      );
    }
    if (!Get.isRegistered<OwnerDashboardRepository>()) {
      Get.lazyPut<OwnerDashboardRepository>(
        () => OwnerDashboardRepositoryImpl(
          Get.find<OwnerDashboardRemoteDataSource>(),
        ),
      );
    }
    if (!Get.isRegistered<GetOwnerDashboardUseCase>()) {
      Get.lazyPut(
        () => GetOwnerDashboardUseCase(Get.find<OwnerDashboardRepository>()),
      );
    }
    if (!Get.isRegistered<ToggleStudioAvailabilityUseCase>()) {
      Get.lazyPut(
        () => ToggleStudioAvailabilityUseCase(
          Get.find<OwnerDashboardRepository>(),
        ),
      );
    }
    if (!Get.isRegistered<ToggleStaffFloorStatusUseCase>()) {
      Get.lazyPut(
        () => ToggleStaffFloorStatusUseCase(
          Get.find<OwnerDashboardRepository>(),
        ),
      );
    }
    if (!Get.isRegistered<OwnerDashboardViewModel>()) {
      Get.lazyPut<OwnerDashboardViewModel>(
        () => OwnerDashboardViewModel(
          getOwnerDashboardUseCase: Get.find<GetOwnerDashboardUseCase>(),
          toggleStudioAvailabilityUseCase:
              Get.find<ToggleStudioAvailabilityUseCase>(),
          toggleStaffFloorStatusUseCase:
              Get.find<ToggleStaffFloorStatusUseCase>(),
        ),
      );
    }
  }
}
