import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/profile_form_fields.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_account.dart';

/// Top profile row showing merchant avatar initial, name, phone, and Edit pill button.
class MerchantAccountHeader extends StatelessWidget {
  const MerchantAccountHeader({
    super.key,
    required this.account,
    required this.onEditTap,
  });

  final MerchantAccount account;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        UserProfileAvatar(
          initial: account.initial,
          radius: 23.r,
          photoUrl: account.profilePhotoUrl,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.merchantName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                account.phoneNumber,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              if (account.hasRequiredDemographics) ...[
                SizedBox(height: 2.h),
                Text(
                  '${account.gender} · Age ${account.age}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: 10.w),
        Material(
          color: AppColorConstants.cardSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
            side: const BorderSide(color: AppColorConstants.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20.r),
            onTap: onEditTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Text(
                'Edit',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
