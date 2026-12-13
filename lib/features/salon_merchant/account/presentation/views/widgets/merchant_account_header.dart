import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/account/data/models/merchant_account.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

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
        Container(
          width: 46.r,
          height: 46.r,
          decoration: const BoxDecoration(
            color: AppColorConstants.primary,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            account.initial,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.white,
            ),
          ),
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
