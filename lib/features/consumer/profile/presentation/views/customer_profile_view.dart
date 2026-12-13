import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/profile/data/models/customer_profile.dart';
import 'package:naiyo/features/consumer/profile/presentation/controllers/customer_profile_controller.dart';
import 'package:naiyo/features/consumer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';

/// Consumer Profile & Settings tab presenting profile details, membership, favorites,
/// notifications, payment methods, help, and account actions.
class CustomerProfileView extends GetView<CustomerProfileController> {
  const CustomerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.profile.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final profile = controller.profile.value;
          if (profile == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ?? 'Unable to load profile.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.loadProfile,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 28.h),
            children: [
              Text(
                'Profile & Settings',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),
              _ProfileHeaderCard(
                profile: profile,
                onEditTap: () => _openEditProfileSheet(context, profile),
              ),
              SizedBox(height: 16.h),
              _ProfileActionCard(
                icon: Icons.workspace_premium_outlined,
                iconColor: AppColorConstants.accent,
                iconBg: AppColorConstants.creamBadge,
                title: 'Naiyo Membership',
                subtitle: 'VIP discounts, priority slots & 2x coins',
                onTap: () => Get.toNamed<void>(AppRoutes.customerMembership),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.favorite_outline_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Saved Studios & Treatments',
                subtitle: 'Quickly rebook your favorite spots',
                onTap: () => Get.toNamed<void>(AppRoutes.customerFavorites),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.notifications_none_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Notifications',
                subtitle: 'Chair sync updates, booking alerts & offers',
                onTap: () => Get.toNamed<void>(
                  AppRoutes.notifications,
                  arguments: UserRole.consumer,
                ),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.credit_card_outlined,
                iconColor: AppColorConstants.verifiedGreen,
                iconBg: AppColorConstants.verifiedBg,
                title: 'Payment Methods',
                subtitle: profile.savedPaymentMethod,
                onTap: () => _openPaymentMethodSheet(context, profile),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.card_giftcard_outlined,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Naiyo Rewards & Wallet',
                subtitle: 'Coins, spin wheel & referrals',
                onTap: () {
                  if (Get.isRegistered<CustomerShellController>()) {
                    Get.find<CustomerShellController>().changeTab(1);
                  }
                },
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.help_outline_rounded,
                iconColor: AppColorConstants.textPrimary,
                iconBg: AppColorConstants.warmBeige,
                title: 'Help & Support',
                subtitle: 'FAQs, refunds & grooming concierge',
                onTap: () => Get.toNamed<void>(AppRoutes.customerHelp),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.storefront_outlined,
                iconColor: AppColorConstants.verifiedGreen,
                iconBg: AppColorConstants.verifiedBg,
                title: 'Switch to Salon Merchant Flow',
                subtitle: 'Manage studio, bookings & insights',
                onTap: () => Get.offAllNamed<void>(AppRoutes.merchantShell),
              ),
              SizedBox(height: 12.h),
              _ProfileActionCard(
                icon: Icons.logout_rounded,
                iconColor: AppColorConstants.primary,
                iconBg: AppColorConstants.secondaryContainer,
                title: 'Back to Sign In',
                subtitle: 'Sign out and return to login',
                onTap: controller.signOut,
              ),
            ],
          );
        }),
      ),
    );
  }

  void _openEditProfileSheet(BuildContext context, CustomerProfile profile) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _EditCustomerProfileSheet(
        profile: profile,
        onSave: (name, email, phone, location) => controller.updateProfile(
          name: name,
          email: email,
          phoneNumber: phone,
          location: location,
        ),
        getErrorMessage: () => controller.errorMessage.value,
      ),
    );
  }

  void _openPaymentMethodSheet(BuildContext context, CustomerProfile profile) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(22.w, 20.h, 22.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Default Payment Method',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 12.h),
              ...CustomerProfileController.paymentMethodOptions.map((option) {
                final selected = profile.savedPaymentMethod == option;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected
                        ? AppColorConstants.primary
                        : AppColorConstants.textSecondary,
                  ),
                  title: Text(
                    option,
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    final ok = await controller.selectPaymentMethod(option);
                    if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                    if (!ok && context.mounted) {
                      final message =
                          controller.errorMessage.value ??
                          'Unable to update payment method.';
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(message)));
                    }
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.profile,
    required this.onEditTap,
  });

  final CustomerProfile profile;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26.r,
            backgroundColor: AppColorConstants.primary,
            child: Text(
              profile.initial,
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.white,
              ),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${profile.email} · ${profile.location}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          OutlinedButton(
            onPressed: onEditTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColorConstants.primary,
              side: const BorderSide(color: AppColorConstants.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18.r),
              ),
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionCard extends StatelessWidget {
  const _ProfileActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 22.r),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18.r,
                color: AppColorConstants.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditCustomerProfileSheet extends StatefulWidget {
  const _EditCustomerProfileSheet({
    required this.profile,
    required this.onSave,
    this.getErrorMessage,
  });

  final CustomerProfile profile;
  final Future<bool> Function(
    String name,
    String email,
    String phone,
    String location,
  ) onSave;
  final String? Function()? getErrorMessage;

  @override
  State<_EditCustomerProfileSheet> createState() =>
      _EditCustomerProfileSheetState();
}

class _EditCustomerProfileSheetState extends State<_EditCustomerProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _phoneCtrl = TextEditingController(text: widget.profile.phoneNumber);
    _locationCtrl = TextEditingController(text: widget.profile.location);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24.w,
          24.h,
          24.w,
          24.h + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _locationCtrl,
                decoration: const InputDecoration(labelText: 'Neighborhood'),
              ),
              if (_errorText != null) ...[
                SizedBox(height: 12.h),
                Text(
                  _errorText!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed: () async {
                  setState(() => _errorText = null);
                  final ok = await widget.onSave(
                    _nameCtrl.text,
                    _emailCtrl.text,
                    _phoneCtrl.text,
                    _locationCtrl.text,
                  );
                  if (!context.mounted) return;
                  if (ok) {
                    Navigator.of(context).pop();
                  } else {
                    setState(() {
                      _errorText =
                          widget.getErrorMessage?.call() ??
                          'Unable to update profile.';
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
