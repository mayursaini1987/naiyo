import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/features/shared/auth/domain/entities/user_role.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/complete_profile_usecase.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/request_permissions_usecase.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/send_otp_usecase.dart';
import 'package:naiyo/features/shared/auth/domain/usecases/verify_otp_usecase.dart';

/// ViewModel managing mobile login, OTP verification, permissions, and profile details.
class AuthViewModel extends GetxController {
  AuthViewModel({
    required this._sendOtpUseCase,
    required this._verifyOtpUseCase,
    required this._requestNotificationPermissionUseCase,
    required this._requestLocationPermissionUseCase,
    required this._completeProfileUseCase,
  });

  final SendOtpUseCase _sendOtpUseCase;
  final VerifyOtpUseCase _verifyOtpUseCase;
  final RequestNotificationPermissionUseCase
      _requestNotificationPermissionUseCase;
  final RequestLocationPermissionUseCase _requestLocationPermissionUseCase;
  final CompleteProfileUseCase _completeProfileUseCase;

  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final cityController = TextEditingController();

  final Rx<UserRole> selectedRole = UserRole.customer.obs;
  final RxBool otpSent = false.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  final RxBool notificationsGranted = false.obs;
  final RxBool locationGranted = false.obs;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is String) {
      selectedRole.value = UserRole.fromString(arg);
    } else if (arg is UserRole) {
      selectedRole.value = arg;
    }
  }

  void selectRole(UserRole role) {
    selectedRole.value = role;
  }

  Future<void> sendOtp() async {
    errorMessage.value = null;
    isLoading.value = true;

    final result = await _sendOtpUseCase(
      SendOtpParams(phoneNumber: phoneController.text),
    );

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (_) => otpSent.value = true,
    );
  }

  Future<void> verifyOtp() async {
    errorMessage.value = null;
    isLoading.value = true;

    final result = await _verifyOtpUseCase(
      VerifyOtpParams(
        phoneNumber: phoneController.text,
        otp: otpController.text,
        role: selectedRole.value,
      ),
    );

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (_) => Get.toNamed(AppRoutes.permissions),
    );
  }

  Future<void> requestNotifications() async {
    final result = await _requestNotificationPermissionUseCase(const NoParams());
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (status) {
        notificationsGranted.value = status == AppPermissionStatus.granted;
      },
    );
  }

  Future<void> requestLocation() async {
    final result = await _requestLocationPermissionUseCase(const NoParams());
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (status) {
        locationGranted.value = status == AppPermissionStatus.granted;
      },
    );
  }

  void continueFromPermissions() {
    if (selectedRole.value == UserRole.salonOwner) {
      Get.offAllNamed(AppRoutes.ownerRegistration);
      return;
    }
    Get.toNamed(AppRoutes.userDetails);
  }

  Future<void> submitUserDetails() async {
    errorMessage.value = null;
    isLoading.value = true;

    final result = await _completeProfileUseCase(
      CompleteProfileParams(
        name: nameController.text,
        email: emailController.text,
        city: cityController.text,
      ),
    );

    isLoading.value = false;
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (user) {
        if (user.role == UserRole.salonOwner) {
          Get.offAllNamed(AppRoutes.ownerRegistration);
        } else {
          Get.offAllNamed(AppRoutes.customerShell);
        }
      },
    );
  }

  @override
  void onClose() {
    phoneController.dispose();
    otpController.dispose();
    nameController.dispose();
    emailController.dispose();
    cityController.dispose();
    super.onClose();
  }
}
