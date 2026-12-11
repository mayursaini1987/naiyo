import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/rewards/presentation/controllers/customer_rewards_controller.dart';
import 'package:naiyo/features/customer/rewards/presentation/views/widgets/friends_family_card.dart';
import 'package:naiyo/features/customer/rewards/presentation/views/widgets/refer_earn_card.dart';
import 'package:naiyo/features/customer/rewards/presentation/views/widgets/rewards_header_row.dart';
import 'package:naiyo/features/customer/rewards/presentation/views/widgets/spin_wheel_card.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Customer Reward tab displaying wallet coins, spin wheel, refer & earn, and F&F discount.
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
              child: Text(
                controller.errorMessage.value ?? 'Unable to load rewards.',
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
            children: [
              RewardsHeaderRow(coinsBalance: summary.coinsBalance),
              const SizedBox(height: 16),
              SpinWheelCard(
                freeSpinsAvailable: summary.freeSpinsAvailable,
                wheelTurns: controller.wheelTurns.value,
                isSpinning: controller.isSpinning.value,
                lastPrizeLabel: controller.lastSpinOutcome.value?.prizeLabel,
                onSpinTap: () => _handleSpin(context),
              ),
              const SizedBox(height: 16),
              ReferEarnCard(
                title: summary.referralTitle,
                description: summary.referralDescription,
                referralCode: summary.referralCode,
                onShareTap: () => _shareReferralCode(
                  context,
                  summary.referralCode,
                ),
              ),
              const SizedBox(height: 14),
              FriendsFamilyCard(
                onTap: () => Get.toNamed<void>(
                  AppRoutes.customerBooking,
                  arguments: const {'promoCode': 'FRIENDS15'},
                ),
              ),
              const SizedBox(height: 14),
              Material(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => Get.toNamed(AppRoutes.customerServiceSession),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: AppColorConstants.verifiedBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.qr_code_2_rounded,
                            size: 20,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chair Sync Pass',
                                style: TextStyle(
                                  fontSize: AppFontSizes.body,
                                  fontWeight: FontWeight.w700,
                                  color: AppColorConstants.textPrimary,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'View live timer, QR check-in & review bonus',
                                style: TextStyle(
                                  fontSize: AppFontSizes.subtitle,
                                  color: AppColorConstants.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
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
    if (outcome != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Congrats! You won ${outcome.prizeLabel}')),
        );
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
