import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Password reset screen for creating and confirming a new password.
class NewPasswordView extends GetView<AuthController> {
  const NewPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: controller.newPasswordFormKey,
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AuthBackButton(
                      onTap: controller.onBackFromNewPassword,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'New Password',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.pageTitle,
                      fontWeight: FontWeight.w700,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your new password must be different\nfrom previously used passwords.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AuthViewPalette.textGrey,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _NewPasswordField(
                    label: 'Password',
                    controller: controller.newPasswordController,
                    obscureText: controller.isNewPasswordHidden.value,
                    onToggleVisibility: controller.toggleNewPasswordVisibility,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _NewPasswordField(
                    label: 'Confirm Password',
                    controller: controller.confirmPasswordController,
                    obscureText: controller.isConfirmPasswordHidden.value,
                    onToggleVisibility:
                        controller.toggleConfirmPasswordVisibility,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => controller.createNewPassword(),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != controller.newPasswordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                  if (controller.errorMessage.value != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      controller.errorMessage.value!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: AppFontSizes.label,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  AuthPrimaryButton(
                    label: 'Create New Password',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.createNewPassword,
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

class _NewPasswordField extends StatelessWidget {
  const _NewPasswordField({
    required this.label,
    required this.controller,
    required this.obscureText,
    required this.onToggleVisibility,
    required this.textInputAction,
    required this.validator,
    this.onFieldSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback onToggleVisibility;
  final TextInputAction textInputAction;
  final FormFieldValidator<String> validator;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFieldLabel(label),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          obscuringCharacter: '•',
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
          style: authInputTextStyle,
          decoration: authInputDecoration(
            hintText: '••••••••••••••••',
            suffixIcon: IconButton(
              icon: Icon(
                obscureText
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AuthViewPalette.textDark,
                size: 20,
              ),
              onPressed: onToggleVisibility,
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}
