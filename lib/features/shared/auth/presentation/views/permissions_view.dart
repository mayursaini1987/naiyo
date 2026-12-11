import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/widgets/primary_button.dart';
import 'package:naiyo/features/shared/auth/presentation/controllers/auth_controller.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Requests notification and location permissions during onboarding.
class PermissionsView extends GetView<AuthController> {
  const PermissionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permissions')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Stay updated & discover nearby salons',
                  style: TextStyle(
                    fontSize: AppFontSizes.pageTitle,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enable notifications for slot reminders and location access to find top-rated salons near you.',
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                _PermissionCard(
                  icon: Icons.notifications_active_outlined,
                  title: 'Notification Access',
                  subtitle: 'Get booking alerts, haircut reminders, and offers.',
                  granted: controller.notificationsGranted.value,
                  onAllow: controller.requestNotifications,
                ),
                const SizedBox(height: 16),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: granted ? AppColorConstants.success : AppColorConstants.border,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColorConstants.accentSoft,
            child: Icon(icon, color: AppColorConstants.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppFontSizes.bodyLarge,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: AppFontSizes.label,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: granted ? null : onAllow,
            child: Text(granted ? 'Allowed' : 'Allow'),
          ),
        ],
      ),
    );
  }
}
