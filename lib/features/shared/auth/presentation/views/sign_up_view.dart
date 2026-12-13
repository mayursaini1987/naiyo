import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Form(
            key: controller.signUpFormKey,
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 36.h),
                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Fill your information below or register\nwith your social account.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AuthViewPalette.textGrey,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 28.h),

                  // Name Label & Field
                  const AuthFieldLabel('Name'),
                  SizedBox(height: 8.h),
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
                  SizedBox(height: 18.h),

                  // Email Label & Field
                  const AuthFieldLabel('Email'),
                  SizedBox(height: 8.h),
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
                  SizedBox(height: 18.h),

                  // Password Label & Field
                  const AuthFieldLabel('Password'),
                  SizedBox(height: 8.h),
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
                  SizedBox(height: 14.h),

                  // Terms & Condition Checkbox Row
                  _TermsAgreementRow(
                    agreed: controller.agreeToTerms.value,
                    onToggle: controller.toggleAgreeToTerms,
                    onViewTerms: () => _showTermsDialog(context),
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
                  ],
                  SizedBox(height: 24.h),

                  // Sign Up Button
                  AuthPrimaryButton(
                    label: 'Sign Up',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.signUp,
                  ),
                  SizedBox(height: 30.h),

                  // Divider "Or sign up with"
                  const AuthSocialDivider(label: 'Or sign up with'),
                  SizedBox(height: 24.h),

                  // Social Sign Up Buttons
                  AuthSocialButtonsRow(
                    onSocialTap: controller.onSocialSignIn,
                    activeProvider: controller.activeSocialProvider.value,
                    isDisabled: controller.isLoading.value,
                  ),
                  SizedBox(height: 28.h),

                  // Footer Sign In Link
                  AuthFooterLink(
                    promptText: 'Already have an account? ',
                    linkText: 'Sign In',
                    onTap: controller.onBackToSignIn,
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

  void _showTermsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Terms & Condition',
          style: TextStyle(
            fontSize: AppFontSizes.heading.sp,
            fontWeight: FontWeight.w600,
            color: AuthViewPalette.textDark,
          ),
        ),
        content: Text(
          'By creating a NAIYO account, you agree to our booking policies, '
          'chair-sync notifications, and privacy guidelines for salon reservations.',
          style: TextStyle(
            fontSize: AppFontSizes.body.sp,
            color: AuthViewPalette.textGrey,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Close',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                color: AuthViewPalette.textGrey,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              controller.toggleAgreeToTerms(true);
              Navigator.of(dialogContext).pop();
            },
            child: Text(
              'Agree',
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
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
            borderRadius: BorderRadius.circular(6.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 20.r,
                height: 20.r,
                decoration: BoxDecoration(
                  color: agreed ? AuthViewPalette.primaryCoral : Colors.white,
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(
                    color: agreed
                        ? AuthViewPalette.primaryCoral
                        : AuthViewPalette.borderGrey,
                    width: 1.4.r,
                  ),
                ),
                alignment: Alignment.center,
                child: agreed
                    ? Icon(
                        Icons.check,
                        size: 14.r,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GestureDetector(
                onTap: onToggle,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Text(
                    'Agree with ',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: onViewTerms,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Text(
                    'Terms & Condition',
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
            ],
          ),
        ),
      ],
    );
  }
}
