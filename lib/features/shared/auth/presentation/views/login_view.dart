import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/features/shared/auth/presentation/views/widgets/auth_widgets.dart';

/// Email/password and social sign-in view supporting Customer and Salon Partner roles.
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
                  SizedBox(height: 36.h),

                  // Header Title & Subtitle
                  Text(
                    'Sign In',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AuthViewPalette.textDark,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "Hi! Welcome back, you've been missed",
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

                  // Email Label & Field
                  const AuthFieldLabel('Email'),
                  SizedBox(height: 8.h),
                  TextFormField(
                    controller: controller.emailController,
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
                    controller: controller.passwordController,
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
                  SizedBox(height: 10.h),

                  // Remember Me & Forgot Password
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _RememberMeCheckbox(
                          checked: controller.rememberMe.value,
                          onToggle: () => controller.toggleRememberMe(),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      GestureDetector(
                        onTap: () async {
                          final msg = await controller.onForgotPassword();
                          if (msg != null && context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(content: Text(msg)));
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.h),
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
                    ],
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
                  SizedBox(height: 24.h),

                  // Sign In Button
                  AuthPrimaryButton(
                    label: 'Sign In',
                    isLoading: controller.isLoading.value,
                    onPressed: controller.signIn,
                  ),
                  SizedBox(height: 28.h),

                  // Divider "Or sign in with"
                  const AuthSocialDivider(label: 'Or sign in with'),
                  SizedBox(height: 20.h),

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
                          : controller.openPhoneLogin,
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

class _RememberMeCheckbox extends StatelessWidget {
  const _RememberMeCheckbox({
    required this.checked,
    required this.onToggle,
  });

  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: checked,
      button: true,
      label: 'Remember me',
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(6.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 20.r,
                height: 20.r,
                decoration: BoxDecoration(
                  color: checked ? AuthViewPalette.primaryCoral : Colors.white,
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(
                    color: checked
                        ? AuthViewPalette.primaryCoral
                        : AuthViewPalette.borderGrey,
                    width: 1.4.r,
                  ),
                ),
                alignment: Alignment.center,
                child: checked
                    ? Icon(
                        Icons.check,
                        size: 14.r,
                        color: Colors.white,
                      )
                    : null,
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  'Remember me',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AuthViewPalette.textDark,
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