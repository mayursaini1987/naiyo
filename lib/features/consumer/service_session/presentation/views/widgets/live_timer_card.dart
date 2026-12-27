import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/consumer/service_session/data/models/service_session.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Live synchronized timer card showing remaining chair time, progress, and barber info.
class LiveTimerCard extends StatelessWidget {
  const LiveTimerCard({
    super.key,
    required this.session,
    required this.formattedTime,
  });

  final ServiceSession session;
  final String formattedTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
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
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Live Timer · Synced with Barber',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                '${session.totalMinutes} min total',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),
          Text(
            formattedTime,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: AppColorConstants.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            '${session.serviceName} · ${session.chairLabel}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              color: AppColorConstants.textSecondary,
            ),
          ),
          SizedBox(height: 18.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LinearProgressIndicator(
              value: session.progress,
              minHeight: 5.h,
              backgroundColor: AppColorConstants.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColorConstants.verifiedGreen,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          const Divider(height: 1, color: AppColorConstants.border),
          SizedBox(height: 14.h),
          Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColorConstants.surface,
                  border: Border.all(color: AppColorConstants.border),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.barberName,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      session.studioName,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'Paid ₹${session.paidAmount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.verifiedGreen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
