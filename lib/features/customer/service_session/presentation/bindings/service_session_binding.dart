import 'package:get/get.dart';
import 'package:naiyo/features/customer/service_session/data/datasources/service_session_remote_datasource.dart';
import 'package:naiyo/features/customer/service_session/data/repositories/service_session_repository_impl.dart';
import 'package:naiyo/features/customer/service_session/domain/repositories/service_session_repository.dart';
import 'package:naiyo/features/customer/service_session/domain/usecases/get_active_session_usecase.dart';
import 'package:naiyo/features/customer/service_session/domain/usecases/submit_session_feedback_usecase.dart';
import 'package:naiyo/features/customer/service_session/presentation/viewmodels/service_session_viewmodel.dart';

class ServiceSessionBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ServiceSessionRemoteDataSource>()) {
      Get.lazyPut<ServiceSessionRemoteDataSource>(
        ServiceSessionRemoteDataSourceImpl.new,
      );
    }
    if (!Get.isRegistered<ServiceSessionRepository>()) {
      Get.lazyPut<ServiceSessionRepository>(
        () => ServiceSessionRepositoryImpl(
          Get.find<ServiceSessionRemoteDataSource>(),
        ),
      );
    }
    if (!Get.isRegistered<GetActiveSessionUseCase>()) {
      Get.lazyPut(
        () => GetActiveSessionUseCase(Get.find<ServiceSessionRepository>()),
      );
    }
    if (!Get.isRegistered<SubmitSessionFeedbackUseCase>()) {
      Get.lazyPut(
        () => SubmitSessionFeedbackUseCase(
          Get.find<ServiceSessionRepository>(),
        ),
      );
    }
    if (!Get.isRegistered<CustomerServiceSessionViewModel>()) {
      Get.lazyPut<CustomerServiceSessionViewModel>(
        () => CustomerServiceSessionViewModel(
          getActiveSessionUseCase: Get.find<GetActiveSessionUseCase>(),
          submitSessionFeedbackUseCase:
              Get.find<SubmitSessionFeedbackUseCase>(),
        ),
      );
    }
  }
}
