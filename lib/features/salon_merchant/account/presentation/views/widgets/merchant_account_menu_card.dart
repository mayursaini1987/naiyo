import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Grouped list card for Partner Membership, Refer & Earn, Studio & KYC Details,
/// Add Shop, and Help & Policies.
class MerchantAccountMenuCard extends StatelessWidget {
  const MerchantAccountMenuCard({
    super.key,
    required this.onPartnerMembership,
    required this.onReferAndEarn,
    required this.onAddShop,
    required this.onHelpAndPolicies,
    this.onStudioDetails,
  });

  final VoidCallback onPartnerMembership;
  final VoidCallback onReferAndEarn;
  final VoidCallback onAddShop;
  final VoidCallback onHelpAndPolicies;
  final VoidCallback? onStudioDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (onStudioDetails != null) ...[
            _MenuRow(
              icon: Icons.fact_check_outlined,
              title: 'Studio & KYC Details',
              subtitle: 'View & edit registration & KYC',
              onTap: onStudioDetails!,
            ),
            const Divider(height: 1, color: AppColorConstants.border),
          ],
          _MenuRow(
            icon: Icons.workspace_premium_outlined,
            title: 'Partner Membership',
            subtitle: 'Boost ranking & studio ads',
            onTap: onPartnerMembership,
          ),
          const Divider(height: 1, color: AppColorConstants.border),
          _MenuRow(
            icon: Icons.card_giftcard_outlined,
            title: 'Refer & Earn',
            subtitle: 'Invite fellow salon merchants',
            onTap: onReferAndEarn,
          ),
          const Divider(height: 1, color: AppColorConstants.border),
          _MenuRow(
            icon: Icons.storefront_outlined,
            title: 'Add Shop',
            subtitle: 'Register another branch',
            onTap: onAddShop,
          ),
          const Divider(height: 1, color: AppColorConstants.border),
          _MenuRow(
            icon: Icons.help_outline_rounded,
            title: 'Help & Policies',
            subtitle: 'Payouts, cancellations & GST',
            onTap: onHelpAndPolicies,
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        child: Row(
          children: [
            Icon(icon, size: 20.r, color: AppColorConstants.primary),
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
            SizedBox(width: 8.w),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.r,
              color: AppColorConstants.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
