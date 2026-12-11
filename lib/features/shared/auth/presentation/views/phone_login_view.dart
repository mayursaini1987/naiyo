import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/role_selector_tile.dart';

/// Phone number & OTP sign-in screen wired to AuthController's OTP methods.
class PhoneLoginView extends GetView<AuthController> {
  const PhoneLoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AuthBackButton(onTap: Get.back<void>),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Phone Sign In',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.pageTitle,
                    fontWeight: FontWeight.w700,
                    color: AuthViewPalette.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sign in quickly using your mobile number\nand a 4-digit OTP code.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    color: AuthViewPalette.textGrey,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 28),
                const AuthFieldLabel('Continue as'),
                const SizedBox(height: 8),
                RoleSelectorTile(
                  selectedRole: controller.selectedRole.value,
                  onSelect: controller.selectRole,
                ),
                const SizedBox(height: 22),
                const AuthFieldLabel('Mobile Number'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  style: authInputTextStyle,
                  decoration: authInputDecoration(
                    hintText: '+1 (212) 555-0194',
                  ),
                ),
                if (controller.otpSent.value) ...[
                  const SizedBox(height: 18),
                  const AuthFieldLabel('4-Digit OTP'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: controller.otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    style: authInputTextStyle,
                    decoration: authInputDecoration(
                      hintText: '1234',
                    ).copyWith(counterText: ''),
                  ),
                ],
                if (controller.errorMessage.value != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: AppFontSizes.label,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                AuthPrimaryButton(
                  label: controller.otpSent.value
                      ? 'Verify & Continue'
                      : 'Send OTP',
                  isLoading: controller.isLoading.value,
                  onPressed: controller.otpSent.value
                      ? controller.verifyOtp
                      : controller.sendOtp,
                ),
                if (controller.otpSent.value) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed:
                        controller.isLoading.value ? null : controller.sendOtp,
                    child: const Text(
                      'Resend OTP',
                      style: TextStyle(
                        fontSize: AppFontSizes.label,
                        color: AuthViewPalette.primaryCoral,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
