import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/consumer/rewards/presentation/controllers/customer_rewards_controller.dart';
import 'package:naiyo/features/consumer/rewards/presentation/views/widgets/friends_family_card.dart';
import 'package:naiyo/features/consumer/rewards/presentation/views/widgets/refer_earn_card.dart';
import 'package:naiyo/features/consumer/rewards/presentation/views/widgets/rewards_header_row.dart';
import 'package:naiyo/features/consumer/rewards/presentation/views/widgets/spin_wheel_card.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Consumer Reward tab displaying wallet coins, spin wheel, refer & earn, and F&F discount.
class CustomerRewardsView extends GetView<CustomerRewardsController> {
  const CustomerRewardsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.summary.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final summary = controller.summary.value;
          if (summary == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ?? 'Unable to load rewards.',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.loadRewards,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 28.h),
            children: [
              RewardsHeaderRow(coinsBalance: summary.coinsBalance),
              SizedBox(height: 16.h),
              SpinWheelCard(
                freeSpinsAvailable: summary.freeSpinsAvailable,
                wheelTurns: controller.wheelTurns.value,
                isSpinning: controller.isSpinning.value,
                lastPrizeLabel: controller.lastSpinOutcome.value?.prizeLabel,
                onSpinTap: () => _handleSpin(context),
              ),
              SizedBox(height: 16.h),
              ReferEarnCard(
                title: summary.referralTitle,
                description: summary.referralDescription,
                referralCode: summary.referralCode,
                onShareTap: () => _shareReferralCode(
                  context,
                  summary.referralCode,
                ),
              ),
              SizedBox(height: 14.h),
              FriendsFamilyCard(
                onTap: () => Get.toNamed<void>(
                  AppRoutes.customerBooking,
                  arguments: const {'promoCode': 'FRIENDS15'},
                ),
              ),
              SizedBox(height: 14.h),
              Material(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22.r),
                  onTap: () => Get.toNamed(AppRoutes.customerServiceSession),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42.r,
                          height: 42.r,
                          decoration: const BoxDecoration(
                            color: AppColorConstants.verifiedBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.qr_code_2_rounded,
                            size: 20.r,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chair Sync Pass',
                                style: TextStyle(
                                  fontSize: AppFontSizes.body.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColorConstants.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'View live timer, QR check-in & review bonus',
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
                          Icons.arrow_forward_rounded,
                          size: 18.r,
                          color: AppColorConstants.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _handleSpin(BuildContext context) async {
    final outcome = await controller.spinTheWheel();
    if (!context.mounted) return;
    if (outcome != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Congrats! You won ${outcome.prizeLabel}')),
        );
      return;
    }
    final error = controller.errorMessage.value;
    if (error != null && error.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _shareReferralCode(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: 'https://naiyo.app/r/$code'));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Referral link for $code copied')),
        );
    }
  }
}
