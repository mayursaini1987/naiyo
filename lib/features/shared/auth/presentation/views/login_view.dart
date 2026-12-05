import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/core/utils/validators.dart';
import 'package:naiyo/core/widgets/primary_button.dart';
import 'package:naiyo/features/shared/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:naiyo/features/shared/auth/presentation/widgets/role_selector_tile.dart';

/// Mobile number + OTP login view for both End-Users and Salon Owners.
class LoginView extends GetView<AuthViewModel> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Choose your account type',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 12),
                  RoleSelectorTile(
                    selectedRole: controller.selectedRole.value,
                    onSelect: controller.selectRole,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: controller.phoneController,
                    keyboardType: TextInputType.phone,
                    validator: Validators.phoneNumber,
                    decoration: const InputDecoration(
                      labelText: 'Mobile Number',
                      hintText: 'Enter 10-digit mobile number',
                      prefixIcon: Icon(Icons.phone_android_rounded),
                    ),
                  ),
                  if (controller.otpSent.value) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: controller.otpController,
                      keyboardType: TextInputType.number,
                      validator: Validators.otpCode,
                      decoration: const InputDecoration(
                        labelText: 'OTP Code',
                        hintText: 'Enter 4 or 6 digit OTP',
                        prefixIcon: Icon(Icons.lock_outline_rounded),
                      ),
                    ),
                  ],
                  if (controller.errorMessage.value != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      controller.errorMessage.value!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: controller.otpSent.value ? 'Verify & Continue' : 'Send OTP',
                    isLoading: controller.isLoading.value,
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      if (controller.otpSent.value) {
                        controller.verifyOtp();
                      } else {
                        controller.sendOtp();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
