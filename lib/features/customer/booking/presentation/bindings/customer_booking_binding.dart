import 'package:get/get.dart';
import 'package:naiyo/features/customer/booking/data/datasources/customer_booking_remote_datasource.dart';
import 'package:naiyo/features/customer/booking/data/repositories/customer_booking_repository_impl.dart';
import 'package:naiyo/features/customer/booking/domain/repositories/customer_booking_repository.dart';
import 'package:naiyo/features/customer/booking/domain/usecases/confirm_booking_usecase.dart';
import 'package:naiyo/features/customer/booking/domain/usecases/get_booking_options_usecase.dart';
import 'package:naiyo/features/customer/booking/presentation/viewmodels/customer_booking_viewmodel.dart';

/// Registers dependencies across the Customer Booking & QR Ticket flow.
class CustomerBookingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CustomerBookingRemoteDataSource>()) {
      Get.lazyPut<CustomerBookingRemoteDataSource>(
        CustomerBookingRemoteDataSourceImpl.new,
      );
    }
    if (!Get.isRegistered<CustomerBookingRepository>()) {
      Get.lazyPut<CustomerBookingRepository>(
        () => CustomerBookingRepositoryImpl(
          Get.find<CustomerBookingRemoteDataSource>(),
        ),
      );
    }
    if (!Get.isRegistered<GetBookingOptionsUseCase>()) {
      Get.lazyPut(
        () => GetBookingOptionsUseCase(Get.find<CustomerBookingRepository>()),
      );
    }
    if (!Get.isRegistered<ConfirmBookingUseCase>()) {
      Get.lazyPut(
        () => ConfirmBookingUseCase(Get.find<CustomerBookingRepository>()),
      );
    }
    if (!Get.isRegistered<CustomerBookingViewModel>()) {
      Get.lazyPut<CustomerBookingViewModel>(
        () => CustomerBookingViewModel(
          getBookingOptionsUseCase: Get.find<GetBookingOptionsUseCase>(),
          confirmBookingUseCase: Get.find<ConfirmBookingUseCase>(),
        ),
      );
    }
  }
}
