import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Account registration screen with name, email, password, terms agreement, and social sign up.
class SignUpView extends GetView<AuthController> {
  const SignUpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: controller.signUpFormKey,
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 36),
                  const Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.pageTitle,
                      fontWeight: FontWeight.w700,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Fill your information below or register\nwith your social account.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      color: AuthViewPalette.textGrey,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Name Label & Field
                  const AuthFieldLabel('Name'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: controller.nameController,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    style: authInputTextStyle,
                    decoration: authInputDecoration(hintText: 'John Doe'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Email Label & Field
                  const AuthFieldLabel('Email'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: controller.signUpEmailController,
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
                  const SizedBox(height: 18),

                  // Password Label & Field
                  const AuthFieldLabel('Password'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: controller.signUpPasswordController,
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
                  const SizedBox(height: 14),

                  // Terms & Condition Checkbox Row
                  _TermsAgreementRow(
                    agreed: controller.agreeToTerms.value,
                    onToggle: controller.toggleAgreeToTerms,
                    onViewTerms: () => _showTermsDialog(context),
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
                  ],
                  const SizedBox(height: 24),

                  // Sign Up Button
                  AuthPrimaryButton(
                    label: 'Sign Up',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.signUp,
                  ),
                  const SizedBox(height: 30),

                  // Divider "Or sign up with"
                  const AuthSocialDivider(label: 'Or sign up with'),
                  const SizedBox(height: 24),

                  // Social Sign Up Buttons
                  AuthSocialButtonsRow(
                    onSocialTap: controller.onSocialSignIn,
                    activeProvider: controller.activeSocialProvider.value,
                    isDisabled: controller.isLoading.value,
                  ),
                  const SizedBox(height: 28),

                  // Footer Sign In Link
                  AuthFooterLink(
                    promptText: 'Already have an account? ',
                    linkText: 'Sign In',
                    onTap: controller.onBackToSignIn,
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

  void _showTermsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Terms & Condition',
          style: TextStyle(
            fontSize: AppFontSizes.title,
            fontWeight: FontWeight.w600,
            color: AuthViewPalette.textDark,
          ),
        ),
        content: const Text(
          'By creating a NAIYO account, you agree to our booking policies, '
          'chair-sync notifications, and privacy guidelines for salon reservations.',
          style: TextStyle(
            fontSize: AppFontSizes.body,
            color: AuthViewPalette.textGrey,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Close',
              style: TextStyle(
                fontSize: AppFontSizes.body,
                color: AuthViewPalette.textGrey,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              controller.toggleAgreeToTerms(true);
              Navigator.of(dialogContext).pop();
            },
            child: const Text(
              'Agree',
              style: TextStyle(
                fontSize: AppFontSizes.body,
                color: AuthViewPalette.primaryCoral,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermsAgreementRow extends StatelessWidget {
  const _TermsAgreementRow({
    required this.agreed,
    required this.onToggle,
    required this.onViewTerms,
  });

  final bool agreed;
  final VoidCallback onToggle;
  final VoidCallback onViewTerms;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          checked: agreed,
          label: 'Agree with Terms & Condition',
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: agreed ? AuthViewPalette.primaryCoral : Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: agreed
                        ? AuthViewPalette.primaryCoral
                        : AuthViewPalette.borderGrey,
                    width: 1.4,
                  ),
                ),
                alignment: Alignment.center,
                child: agreed
                    ? const Icon(
                        Icons.check,
                        size: 14,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: onToggle,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Agree with ',
                    style: TextStyle(
                      fontSize: AppFontSizes.label,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: onViewTerms,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Terms & Condition',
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
            ],
          ),
        ),
      ],
    );
  }
}
