import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/role_selector_tile.dart';

/// Email/password and social sign-in view supporting Customer and Salon Owner roles.
class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Form(
            key: controller.formKey,
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 44.h),
                  // Header
                  Text(
                    'Sign In',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    "Hi! Welcome back, you've been missed",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AuthViewPalette.textGrey,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 28.h),

                  // User Role Selector (Customer / Salon Owner)
                  const AuthFieldLabel('Continue as'),
                  SizedBox(height: 8.h),
                  RoleSelectorTile(
                    selectedRole: controller.selectedRole.value,
                    onSelect: controller.selectRole,
                  ),
                  SizedBox(height: 24.h),

                  // Email Label & Field
                  const AuthFieldLabel('Email'),
                  SizedBox(height: 8.h),
                  TextFormField(
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: authInputTextStyle,
                    decoration: authInputDecoration(
                      hintText: 'example@gmail.com',
                    ),
                    validator: (value) {
                      if (value == null || !GetUtils.isEmail(value.trim())) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),

                  // Password Label & Field
                  const AuthFieldLabel('Password'),
                  SizedBox(height: 8.h),
                  TextFormField(
                    controller: controller.passwordController,
                    obscureText: controller.isPasswordHidden.value,
                    obscuringCharacter: '•',
                    style: authInputTextStyle,
                    decoration: authInputDecoration(
                      hintText: '••••••••••••••••',
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isPasswordHidden.value
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AuthViewPalette.textDark,
                          size: 20.r,
                        ),
                        onPressed: controller.togglePasswordVisibility,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 10.h),

                  // Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () async {
                        final msg = await controller.onForgotPassword();
                        if (msg != null && context.mounted) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text(msg)));
                        }
                      },
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AuthViewPalette.primaryCoral,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                          decorationColor: AuthViewPalette.primaryCoral,
                        ),
                      ),
                    ),
                  ),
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
                  ] else if (controller.statusMessage.value != null) ...[
                    SizedBox(height: 12.h),
                    Text(
                      controller.statusMessage.value!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AuthViewPalette.primaryCoral,
                      ),
                    ),
                  ],
                  SizedBox(height: 28.h),

                  // Sign In Button
                  AuthPrimaryButton(
                    label: 'Sign In',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.signIn,
                  ),
                  SizedBox(height: 34.h),

                  // Divider "Or sign in with"
                  const AuthSocialDivider(label: 'Or sign in with'),
                  SizedBox(height: 26.h),

                  // Social Sign In Buttons
                  AuthSocialButtonsRow(
                    onSocialTap: controller.onSocialSignIn,
                    activeProvider: controller.activeSocialProvider.value,
                    isDisabled: controller.isLoading.value,
                  ),
                  SizedBox(height: 16.h),

                  Center(
                    child: TextButton.icon(
                      onPressed: controller.isLoading.value
                          ? null
                          : () {
                              controller.errorMessage.value = null;
                              controller.otpSent.value = false;
                              Get.toNamed(AppRoutes.phoneLogin);
                            },
                      icon: Icon(
                        Icons.phone_iphone_rounded,
                        size: 16.r,
                        color: AuthViewPalette.primaryCoral,
                      ),
                      label: Text(
                        'Sign in with Phone OTP',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AuthViewPalette.primaryCoral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Footer Sign Up Link
                  AuthFooterLink(
                    promptText: "Don't have an account? ",
                    linkText: 'Sign Up',
                    onTap: controller.onSignUp,
                  ),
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
