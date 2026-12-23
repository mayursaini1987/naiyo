import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/utils/validators.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/role_selector_tile.dart';

/// Phone number & OTP sign-in screen wired to AuthController's OTP methods.
class PhoneLoginView extends StatefulWidget {
  const PhoneLoginView({super.key});

  @override
  State<PhoneLoginView> createState() => _PhoneLoginViewState();
}

class _PhoneLoginViewState extends State<PhoneLoginView> {
  final _formKey = GlobalKey<FormState>();
  bool _hasSubmitted = false;

  AuthController get controller => Get.find<AuthController>();

  void _onSubmit() {
    setState(() => _hasSubmitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (controller.otpSent.value) {
      controller.verifyOtp();
    } else {
      controller.sendOtp();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Obx(
            () => Form(
              key: _formKey,
              autovalidateMode: _hasSubmitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 16.h),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AuthBackButton(onTap: Get.back<void>),
                  ),
                  SizedBox(height: 28.h),
                  Text(
                    'Phone Sign In',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    'Sign in quickly using your mobile number\nand a 4-digit OTP code.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AuthViewPalette.textGrey,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 28.h),
                  const AuthFieldLabel('Continue as'),
                  SizedBox(height: 8.h),
                  RoleSelectorTile(
                    selectedRole: controller.selectedRole.value,
                    onSelect: controller.selectRole,
                  ),
                  SizedBox(height: 22.h),
                  const AuthFieldLabel('Mobile Number *'),
                  SizedBox(height: 8.h),
                  TextFormField(
                    controller: controller.phoneController,
                    keyboardType: TextInputType.phone,
                    style: authInputTextStyle,
                    decoration: authInputDecoration(
                      hintText: '+1 (212) 555-0194',
                    ),
                    validator: Validators.phoneNumber,
                  ),
                  if (controller.otpSent.value) ...[
                    SizedBox(height: 18.h),
                    const AuthFieldLabel('4-Digit OTP *'),
                    SizedBox(height: 8.h),
                    TextFormField(
                      controller: controller.otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      style: authInputTextStyle,
                      decoration: authInputDecoration(
                        hintText: '1234',
                      ).copyWith(counterText: ''),
                      validator: Validators.otpCode,
                    ),
                  ],
                  if (controller.errorMessage.value != null) ...[
                    SizedBox(height: 12.h),
                    Text(
                      controller.errorMessage.value!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                  SizedBox(height: 28.h),
                  AuthPrimaryButton(
                    label: controller.otpSent.value
                        ? 'Verify & Continue'
                        : 'Send OTP',
                    isLoading: controller.isLoading.value,
                    onPressed: _onSubmit,
                  ),
                  if (controller.otpSent.value) ...[
                    SizedBox(height: 12.h),
                    TextButton(
                      onPressed:
                          controller.isLoading.value ? null : controller.sendOtp,
                      child: Text(
                        'Resend OTP',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AuthViewPalette.primaryCoral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
