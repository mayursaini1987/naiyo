import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/widgets/primary_button.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/role_selector_tile.dart';

/// Mobile number + OTP login view for both End-Users and Salon Owners.
class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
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
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    hintText: 'Enter 10-digit mobile number (optional for demo)',
                    prefixIcon: Icon(Icons.phone_android_rounded),
                  ),
                ),
                if (controller.otpSent.value) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: controller.otpController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'OTP Code',
                      hintText: 'Enter OTP (optional for demo)',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                ],
                if (controller.errorMessage.value != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value!,
                    style: const TextStyle(color: AppColorConstants.error),
                  ),
                ],
                const SizedBox(height: 24),
                PrimaryButton(
                  label: controller.otpSent.value
                      ? 'Verify & Continue'
                      : 'Send OTP',
                  isLoading: controller.isLoading.value,
                  onPressed: () {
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
    );
  }
}
