import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/primary_button.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';

/// Requests notification and location permissions during onboarding.
class PermissionsView extends GetView<AuthController> {
  const PermissionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permissions')),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Stay updated & discover nearby salons',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Enable notifications for slot reminders and location access to find top-rated salons near you.',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                SizedBox(height: 24.h),
                _PermissionCard(
                  icon: Icons.notifications_active_outlined,
                  title: 'Notification Access',
                  subtitle: 'Get booking alerts, haircut reminders, and offers.',
                  granted: controller.notificationsGranted.value,
                  onAllow: controller.requestNotifications,
                ),
                SizedBox(height: 16.h),
                _PermissionCard(
                  icon: Icons.location_on_outlined,
                  title: 'Location Access',
                  subtitle: 'Show nearby salons, distances, and live availability.',
                  granted: controller.locationGranted.value,
                  onAllow: controller.requestLocation,
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'Continue',
                  isLoading: controller.isLoading.value,
                  onPressed: controller.continueFromPermissions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.onAllow,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool granted;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: granted ? AppColorConstants.success : AppColorConstants.border,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20.r,
            backgroundColor: AppColorConstants.accentSoft,
            child: Icon(icon, size: 22.r, color: AppColorConstants.primary),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppFontSizes.body.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          TextButton(
            onPressed: granted ? null : onAllow,
            child: Text(granted ? 'Allowed' : 'Allow'),
          ),
        ],
      ),
    );
  }
}
