import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/dummy_data_banner.dart';

/// Salon Merchant Partner Membership plans screen for boosting local search ranking and ad credits.
class PartnerMembershipView extends StatefulWidget {
  const PartnerMembershipView({super.key});

  @override
  State<PartnerMembershipView> createState() => _PartnerMembershipViewState();
}

class _PartnerMembershipViewState extends State<PartnerMembershipView> {
  String? _activePlanId;

  static const List<_PartnerPlan> _plans = [
    _PartnerPlan(
      id: 'partner_growth',
      name: 'Partner Growth',
      priceLabel: '₹49/mo',
      tagline: 'Priority listing & instant payout perks',
      perks: [
        'Verified Boost badge on SoHo search',
        'Zero payout transfer fees',
        '₹25 monthly Local Studio Ads credit',
      ],
    ),
    _PartnerPlan(
      id: 'partner_pro',
      name: 'Partner Pro · Top 3',
      priceLabel: '₹99/mo',
      tagline: 'Guaranteed Top-3 neighborhood rotation & analytics',
      badge: 'Recommended',
      perks: [
        'Top 3 featured spot in nearby studio search',
        '₹75 monthly Local Studio Ads credit',
        'Priority 24h staff & branch verification',
        'Automated no-show protection coverage',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Partner Membership'),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
          children: [
            const DummyDataBanner(
              reason: 'No Partner Membership API endpoint available.',
            ),
            SizedBox(height: 14.h),
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColorConstants.espresso, AppColorConstants.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColorConstants.creamBadge,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      _activePlanId == null
                          ? 'Top 5% SoHo Studio'
                          : 'Active Partner Plan',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.espresso,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Unlock Top 3 Studio Ranking',
                    style: TextStyle(
                      fontSize: AppFontSizes.heading.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.white,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Studios with Partner Membership see 2.4x higher weekly bookings from nearby clients.',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      color: AppColorConstants.white70,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18.h),
            ..._plans.map((plan) {
              final isActive = _activePlanId == plan.id;
              return Container(
                margin: EdgeInsets.only(bottom: 14.h),
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: isActive || plan.badge != null
                        ? AppColorConstants.primary
                        : AppColorConstants.border,
                    width: isActive ? 1.8.r : 1.r,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            plan.name,
                            style: TextStyle(
                              fontSize: AppFontSizes.heading.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                        ),
                        if (isActive)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColorConstants.verifiedBg,
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Text(
                              'Active',
                              style: TextStyle(
                                fontSize: AppFontSizes.caption.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColorConstants.verifiedGreen,
                              ),
                            ),
                          )
                        else if (plan.badge != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColorConstants.secondaryContainer,
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                            child: Text(
                              plan.badge!,
                              style: TextStyle(
                                fontSize: AppFontSizes.caption.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColorConstants.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      plan.tagline,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      plan.priceLabel,
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ...plan.perks.map(
                      (perk) => Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 18.r,
                              color: AppColorConstants.verifiedGreen,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                perk,
                                style: TextStyle(
                                  fontSize: AppFontSizes.body.sp,
                                  color: AppColorConstants.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _activePlanId = isActive ? null : plan.id;
                        });
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                isActive
                                    ? '${plan.name} paused'
                                    : '${plan.name} activated for Maison Noir!',
                              ),
                            ),
                          );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isActive
                            ? AppColorConstants.surface
                            : AppColorConstants.primary,
                        foregroundColor: isActive
                            ? AppColorConstants.textPrimary
                            : AppColorConstants.white,
                        elevation: 0,
                        minimumSize: Size.fromHeight(48.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                      ),
                      child: Text(
                        isActive ? 'Cancel Membership' : 'Activate ${plan.name}',
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _PartnerPlan {
  const _PartnerPlan({
    required this.id,
    required this.name,
    required this.priceLabel,
    required this.tagline,
    required this.perks,
    this.badge,
  });

  final String id;
  final String name;
  final String priceLabel;
  final String tagline;
  final List<String> perks;
  final String? badge;
}
