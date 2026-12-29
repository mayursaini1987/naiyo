import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Top header bar for the Book Appointment screen with circular back button,
/// centered title, and subtle studio verification indicator.
class BookingHeaderBar extends StatelessWidget {
  const BookingHeaderBar({
    super.key,
    required this.studioName,
    required this.isVerified,
    required this.onBack,
  });

  final String studioName;
  final bool isVerified;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Semantics(
            label: 'Back',
            button: true,
            child: Material(
              color: AppColorConstants.cardSurface,
              shape: const CircleBorder(
                side: BorderSide(color: AppColorConstants.border),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: SizedBox(
                  width: 40.r,
                  height: 40.r,
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 20.r,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Book Appointment',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                    letterSpacing: -0.2.sp,
                  ),
                ),
                SizedBox(height: 2.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        studioName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ),
                    if (isVerified) ...[
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.verified_rounded,
                        size: 13.5.r,
                        color: AppColorConstants.verifiedGreen,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 52.w),
        ],
      ),
    );
  }
}
