import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/dashboard/data/models/merchant_dashboard.dart';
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

  final MerchantDashboard dashboard;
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
                trailing: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16.r,
                  color: AppColorConstants.textSecondary,
                ),
                title: 'Edit Services',
                subtitle: '${dashboard.activeServicesCount} active items',
                onTap: onEditServices,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _ControlTile(
                icon: Icons.verified_user_outlined,
                iconColor: AppColorConstants.verifiedGreen,
                trailing: Text(
                  '${dashboard.serviceScorePercent}%',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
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
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _ControlTile(
                icon: Icons.person_add_alt_1_outlined,
                iconColor: AppColorConstants.primary,
                trailing: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16.r,
                  color: AppColorConstants.textSecondary,
                ),
                title: 'Add Staff',
                subtitle: 'ID & selfie check',
                onTap: onAddStaff,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _ControlTile(
                icon: Icons.check_circle_outline_rounded,
                iconColor: AppColorConstants.verifiedGreen,
                trailing: Text(
                  dashboard.isVerificationDone ? 'Done' : 'Pending',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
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
      borderRadius: BorderRadius.circular(22.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(22.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, size: 21.r, color: iconColor),
                  trailing,
                ],
              ),
              SizedBox(height: 16.h),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                subtitle,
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
      ),
    );
  }
}
