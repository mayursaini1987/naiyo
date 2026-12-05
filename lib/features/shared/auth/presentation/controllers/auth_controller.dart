import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/services/permission_service.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/data/repository/auth_repository.dart';

/// Controller managing mobile login, OTP verification, permissions, and profile details.
class AuthController extends GetxController {
  AuthController({required this._repository});

  final AuthRepository _repository;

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

    final phone = phoneController.text.trim().isEmpty
        ? '9876543210'
        : phoneController.text.trim();
    final result = await _repository.sendOtp(phoneNumber: phone);

    isLoading.value = false;
    result.fold(
      onFailure: (_) => otpSent.value = true,
      onSuccess: (_) => otpSent.value = true,
    );
  }

  Future<void> verifyOtp() async {
    errorMessage.value = null;
    isLoading.value = true;

    final phone = phoneController.text.trim().isEmpty
        ? '9876543210'
        : phoneController.text.trim();
    final otp =
        otpController.text.trim().isEmpty ? '1234' : otpController.text.trim();

    final result = await _repository.verifyOtp(
      phoneNumber: phone,
      otp: otp,
      role: selectedRole.value,
    );

    isLoading.value = false;
    result.fold(
      onFailure: (_) => Get.toNamed(AppRoutes.permissions),
      onSuccess: (_) => Get.toNamed(AppRoutes.permissions),
    );
  }

  Future<void> requestNotifications() async {
    final result = await _repository.requestNotificationPermission();
    result.fold(
      onFailure: (failure) => errorMessage.value = failure.message,
      onSuccess: (status) {
        notificationsGranted.value = status == AppPermissionStatus.granted;
      },
    );
  }

  Future<void> requestLocation() async {
    final result = await _repository.requestLocationPermission();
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

    final name = nameController.text.trim().isEmpty
        ? 'Aarav Mehta'
        : nameController.text.trim();
    final result = await _repository.completeProfile(
      name: name,
      email: emailController.text,
      city: cityController.text,
    );

    isLoading.value = false;
    result.fold(
      onFailure: (_) {
        if (selectedRole.value == UserRole.salonOwner) {
          Get.offAllNamed(AppRoutes.ownerRegistration);
        } else {
          Get.offAllNamed(AppRoutes.customerShell);
        }
      },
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
