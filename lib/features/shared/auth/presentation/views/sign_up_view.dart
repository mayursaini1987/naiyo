import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

class _RoleSelectionRow extends StatelessWidget {
  const _RoleSelectionRow({
    required this.selectedRole,
    required this.onSelectRole,
  });

  final UserRole selectedRole;
  final ValueChanged<UserRole> onSelectRole;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _RoleOptionCard(
            title: 'Customer',
            subtitle: 'Book services',
            icon: Icons.person_outline_rounded,
            isSelected: selectedRole.name == UserRole.consumer.name,
            onTap: () => onSelectRole(UserRole.consumer),
          ),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: _RoleOptionCard(
            title: 'Salon Partner',
            subtitle: 'Manage business',
            icon: Icons.content_cut_rounded,
            isSelected: selectedRole.name == UserRole.merchant.name,
            onTap: () => onSelectRole(UserRole.merchant),
          ),
        ),
      ],
    );
  }
}

/// Account registration screen with role selection, name, email, password, terms agreement, and social sign up.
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
                  SizedBox(height: 12.h),

                  // Back Button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: controller.onBackToSignIn,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        size: 28.r,
                        color: AuthViewPalette.textDark,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Header Title & Subtitle
                  Text(
                    'Create Account',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Fill your information below or register with your\nsocial account.',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AuthViewPalette.textGrey,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Side-by-Side Role Selector Cards
                  _RoleSelectionRow(
                    selectedRole: controller.selectedRole.value,
                    onSelectRole: controller.selectRole,
                  ),
                  SizedBox(height: 24.h),

                  // Name Label & Field
                  const AuthFieldLabel('Name'),
                  SizedBox(height: 8.h),
                  TextFormField(
                    controller: controller.nameController,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    style: authInputTextStyle,
                    decoration: authInputDecoration(
                      hintText: 'Enter your full name',
                    ).copyWith(
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                        color: AuthViewPalette.textGrey,
                        size: 20.r,
                      ),
                    ),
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
                      hintText: 'Enter your email',
                    ).copyWith(
                      prefixIcon: Icon(
                        Icons.mail_outline_rounded,
                        color: AuthViewPalette.textGrey,
                        size: 20.r,
                      ),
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
                      hintText: 'Enter your password',
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isPasswordHidden.value
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AuthViewPalette.textGrey,
                          size: 20.r,
                        ),
                        onPressed: controller.togglePasswordVisibility,
                      ),
                    ).copyWith(
                      prefixIcon: Icon(
                        Icons.lock_outline_rounded,
                        color: AuthViewPalette.textGrey,
                        size: 20.r,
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
                  SizedBox(height: 28.h),

                  // Divider "Or sign up with"
                  const AuthSocialDivider(label: 'Or sign up with'),
                  SizedBox(height: 20.h),

                  // Social Sign Up Buttons
                  AuthSocialButtonsRow(
                    onSocialTap: controller.onSocialSignIn,
                    activeProvider: controller.activeSocialProvider.value,
                    isDisabled: controller.isLoading.value,
                  ),
                  SizedBox(height: 26.h),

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

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title, $subtitle',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: isSelected
                ? AuthViewPalette.primaryCoral.withValues(alpha: 0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: isSelected
                  ? AuthViewPalette.primaryCoral
                  : AuthViewPalette.borderGrey,
              width: isSelected ? 1.5.r : 1.0.r,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Centered icon and labels
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 6.h),
                    Icon(
                      icon,
                      size: 30.r,
                      color: isSelected
                          ? AuthViewPalette.primaryCoral
                          : AuthViewPalette.textGrey,
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: (AppFontSizes.body + 1).sp,
                        fontWeight: FontWeight.w700,
                        color: AuthViewPalette.textDark,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: (AppFontSizes.body - 2).sp,
                        color: AuthViewPalette.textGrey,
                      ),
                    ),
                  ],
                ),
              ),

              // Top-right checkmark badge when selected
              if (isSelected)
                Positioned(
                  top: -6.h,
                  right: -2.w,
                  child: Container(
                    width: 22.r,
                    height: 22.r,
                    decoration: const BoxDecoration(
                      color: AuthViewPalette.primaryCoral,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.check_rounded,
                      size: 14.r,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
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