import 'package:flutter/material.dart';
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
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: controller.formKey,
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 44),
                  // Header
                  const Text(
                    'Sign In',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.pageTitle,
                      fontWeight: FontWeight.w700,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Hi! Welcome back, you've been missed",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AuthViewPalette.textGrey,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // User Role Selector (Customer / Salon Owner)
                  const AuthFieldLabel('Continue as'),
                  const SizedBox(height: 8),
                  RoleSelectorTile(
                    selectedRole: controller.selectedRole.value,
                    onSelect: controller.selectRole,
                  ),
                  const SizedBox(height: 24),

                  // Email Label & Field
                  const AuthFieldLabel('Email'),
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 20),

                  // Password Label & Field
                  const AuthFieldLabel('Password'),
                  const SizedBox(height: 8),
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
                          size: 20,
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
                  const SizedBox(height: 10),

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
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: AppFontSizes.label,
                          color: AuthViewPalette.primaryCoral,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                          decorationColor: AuthViewPalette.primaryCoral,
                        ),
                      ),
                    ),
                  ),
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
                  ] else if (controller.statusMessage.value != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      controller.statusMessage.value!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: AppFontSizes.label,
                        color: AuthViewPalette.primaryCoral,
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),

                  // Sign In Button
                  AuthPrimaryButton(
                    label: 'Sign In',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.signIn,
                  ),
                  const SizedBox(height: 34),

                  // Divider "Or sign in with"
                  const AuthSocialDivider(label: 'Or sign in with'),
                  const SizedBox(height: 26),

                  // Social Sign In Buttons
                  AuthSocialButtonsRow(
                    onSocialTap: controller.onSocialSignIn,
                    activeProvider: controller.activeSocialProvider.value,
                    isDisabled: controller.isLoading.value,
                  ),
                  const SizedBox(height: 16),

                  Center(
                    child: TextButton.icon(
                      onPressed: controller.isLoading.value
                          ? null
                          : () {
                              controller.errorMessage.value = null;
                              controller.otpSent.value = false;
                              Get.toNamed(AppRoutes.phoneLogin);
                            },
                      icon: const Icon(
                        Icons.phone_iphone_rounded,
                        size: 16,
                        color: AuthViewPalette.primaryCoral,
                      ),
                      label: const Text(
                        'Sign in with Phone OTP',
                        style: TextStyle(
                          fontSize: AppFontSizes.label,
                          color: AuthViewPalette.primaryCoral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Footer Sign Up Link
                  AuthFooterLink(
                    promptText: "Don't have an account? ",
                    linkText: 'Sign Up',
                    onTap: controller.onSignUp,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
