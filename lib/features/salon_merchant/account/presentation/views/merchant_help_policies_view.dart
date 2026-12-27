import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Merchant Help, Payout Rules, Cancellation Protection & GST Policies screen.
class MerchantHelpPoliciesView extends StatelessWidget {
  const MerchantHelpPoliciesView({super.key});

  static const List<(String, String)> _policies = [
    (
      'Instant Wallet Payouts',
      'Prepaid consumer bookings settle into your Naiyo Wallet immediately after Chair QR completion and can be withdrawn anytime to your linked bank.',
    ),
    (
      'Client Cancellation & No-Show Protection',
      'Cancellations within 2 hours of the appointment slot trigger a 50% chair-protection payout directly to your studio wallet.',
    ),
    (
      'GST & Monthly Tax Statements',
      'Automated GST-compliant payout invoices are generated on the 1st of every month for your registered GSTIN and PAN.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Help & Partner Policies'),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
          children: [
            ..._policies.map(
              (policy) => Container(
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
                      policy.$1,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      policy.$2,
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
            SizedBox(height: 8.h),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Partner Support ticket created. Priority callback in 10 min.',
                      ),
                    ),
                  );
              },
              icon: Icon(Icons.support_agent_rounded, size: 18.r),
              label: const Text('Contact Partner Support'),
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
    );
  }
}
