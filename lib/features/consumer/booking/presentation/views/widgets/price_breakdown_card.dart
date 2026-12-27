import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Transparent upfront price summary card displayed before checkout.
class PriceBreakdownCard extends StatelessWidget {
  const PriceBreakdownCard({
    super.key,
    required this.serviceName,
    required this.price,
    this.discountAmount = 0.0,
    this.totalAmount,
    this.totalLabel = 'Total Upfront',
  });

  final String serviceName;
  final double price;
  final double discountAmount;
  final double? totalAmount;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    final formattedPrice = '₹${price.toStringAsFixed(2)}';
    final resolvedTotal = totalAmount ?? (price - discountAmount).clamp(0.0, price);
    final formattedTotal = '₹${resolvedTotal.toStringAsFixed(2)}';

    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  serviceName,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              Text(
                formattedPrice,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Hygiene & Tool Kit',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              Text(
                'Included',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.verifiedGreen,
                ),
              ),
            ],
          ),
          if (discountAmount > 0) ...[
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Promo & Coins Savings',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.verifiedGreen,
                    ),
                  ),
                ),
                Text(
                  '-₹${discountAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: 14.h),
          const Divider(height: 1, color: AppColorConstants.border),
          SizedBox(height: 14.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  totalLabel,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
              Text(
                formattedTotal,
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
