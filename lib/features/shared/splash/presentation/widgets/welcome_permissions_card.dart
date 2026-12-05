import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';

/// Card presenting Location Access and Slot Reminders permission toggles.
class WelcomePermissionsCard extends StatelessWidget {
  const WelcomePermissionsCard({
    super.key,
    required this.locationEnabled,
    required this.notificationsEnabled,
    required this.onLocationTap,
    required this.onNotificationsTap,
  });

  final bool locationEnabled;
  final bool notificationsEnabled;
  final VoidCallback onLocationTap;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          _PermissionRow(
            icon: Icons.location_on_outlined,
            title: 'Location Access',
            subtitle: 'Find open slots nearby',
            enabled: locationEnabled,
            onTap: onLocationTap,
          ),
          const Divider(height: 1, color: AppColors.dividerWarm),
          _PermissionRow(
            icon: Icons.notifications_none_rounded,
            title: 'Slot Reminders',
            subtitle: 'Upcoming cut & offer alerts',
            enabled: notificationsEnabled,
            onTap: onNotificationsTap,
          ),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.espresso),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.espresso,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.mutedBrown,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              enabled ? 'Enabled' : 'Enable',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: enabled ? AppColors.verifiedGreen : AppColors.espresso,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
