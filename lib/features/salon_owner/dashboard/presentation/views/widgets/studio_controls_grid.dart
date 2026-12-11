import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/dashboard/data/models/owner_dashboard.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// 2x2 grid of Studio Controls: Edit Services, Service Score, Add Staff, and Verification.
class StudioControlsGrid extends StatelessWidget {
  const StudioControlsGrid({
    super.key,
    required this.dashboard,
    required this.onEditServices,
    required this.onServiceScore,
    required this.onAddStaff,
    required this.onVerification,
  });

  final OwnerDashboard dashboard;
  final VoidCallback onEditServices;
  final VoidCallback onServiceScore;
  final VoidCallback onAddStaff;
  final VoidCallback onVerification;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ControlTile(
                icon: Icons.content_cut_rounded,
                iconColor: AppColorConstants.primary,
                trailing: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColorConstants.textSecondary,
                ),
                title: 'Edit Services',
                subtitle: '${dashboard.activeServicesCount} active items',
                onTap: onEditServices,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ControlTile(
                icon: Icons.verified_user_outlined,
                iconColor: AppColorConstants.verifiedGreen,
                trailing: Text(
                  '${dashboard.serviceScorePercent}%',
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
                title: 'Service Score',
                subtitle:
                    '${dashboard.averageRating.toStringAsFixed(1)}★ · ${dashboard.reviewCount} reviews',
                onTap: onServiceScore,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ControlTile(
                icon: Icons.person_add_alt_1_outlined,
                iconColor: AppColorConstants.primary,
                trailing: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: AppColorConstants.textSecondary,
                ),
                title: 'Add Staff',
                subtitle: 'ID & selfie check',
                onTap: onAddStaff,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ControlTile(
                icon: Icons.check_circle_outline_rounded,
                iconColor: AppColorConstants.verifiedGreen,
                trailing: Text(
                  dashboard.isVerificationDone ? 'Done' : 'Pending',
                  style: TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    fontWeight: FontWeight.w700,
                    color: dashboard.isVerificationDone
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.warning,
                  ),
                ),
                title: 'Verification',
                subtitle: dashboard.verificationSubtitle,
                onTap: onVerification,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ControlTile extends StatelessWidget {
  const _ControlTile({
    required this.icon,
    required this.iconColor,
    required this.trailing,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Widget trailing;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 21, color: iconColor),
                  trailing,
                ],
              ),
              const SizedBox(height: 16),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFontSizes.bodyLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFontSizes.caption,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
