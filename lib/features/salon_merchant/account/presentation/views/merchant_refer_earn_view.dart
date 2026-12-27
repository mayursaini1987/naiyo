import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/dummy_data_banner.dart';

/// Salon Merchant Partner Referral screen for inviting other salons and tracking bonus credits.
class MerchantReferEarnView extends StatelessWidget {
  const MerchantReferEarnView({super.key});

  static const String _code = 'PARTNER-MAISON';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Partner Refer & Earn'),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
          children: [
            const DummyDataBanner(
              reason: 'No Partner Refer & Earn API endpoint available.',
            ),
            SizedBox(height: 14.h),
            Container(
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Earn ₹50 per Salon Referral',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Invite fellow salon merchants to join Naiyo. When their studio completes 24h verification and first 5 bookings, both studios earn ₹50 ad & wallet credits.',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.surface,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: AppColorConstants.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Partner Code',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Flexible(
                          child: Text(
                            _code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w800,
                              color: AppColorConstants.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        const ClipboardData(
                          text: 'https://naiyo.app/partner/$_code',
                        ),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('Partner referral link copied'),
                            ),
                          );
                      }
                    },
                    icon: Icon(Icons.share_outlined, size: 18.r),
                    label: const Text('Copy Partner Invite Link'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorConstants.primary,
                      foregroundColor: AppColorConstants.white,
                      minimumSize: Size.fromHeight(48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'Invited Studios',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 10.h),
            const _InvitedStudioTile(
              name: 'Velvet Blade Co.',
              status: 'Verified · +₹50 Credited',
              isDone: true,
            ),
            SizedBox(height: 10.h),
            const _InvitedStudioTile(
              name: 'Soho Crown Barber',
              status: 'In 24h Verification',
              isDone: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _InvitedStudioTile extends StatelessWidget {
  const _InvitedStudioTile({
    required this.name,
    required this.status,
    required this.isDone,
  });

  final String name;
  final String status;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColorConstants.border),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.storefront_outlined, color: AppColorConstants.primary),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: isDone
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
