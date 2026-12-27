import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Consumer Help, Booking Policies & Support screen.
class CustomerHelpView extends StatelessWidget {
  const CustomerHelpView({super.key});

  static const List<(String, String)> _faqs = [
    (
      'How does the Chair Sync Pass work?',
      'Show your booking QR ticket at the salon desk. Once your barber scans it, your live chair countdown begins and post-session coins unlock.',
    ),
    (
      'What is the cancellation & refund policy?',
      'Bookings cancelled at least 2 hours before the slot receive a 100% instant refund to your original payment method or Naiyo Wallet.',
    ),
    (
      'How do I earn and redeem Naiyo Coins?',
      'Earn coins through daily spins, referrals, and post-session reviews. Redeem coins directly at booking checkout for instant discounts.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Help & Support'),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 24.h),
          children: [
            Container(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Need live help with a booking?',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Our grooming concierge replies in under 5 minutes between 8 AM and 10 PM.',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Support ticket #NY-SUP-104 created. We will message you shortly.',
                            ),
                          ),
                        );
                    },
                    icon: Icon(Icons.support_agent_rounded, size: 18.r),
                    label: const Text('Contact Concierge'),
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
              'Frequently Asked Questions',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            ..._faqs.map(
              (item) => Container(
                margin: EdgeInsets.only(bottom: 12.h),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.$1,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      item.$2,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
