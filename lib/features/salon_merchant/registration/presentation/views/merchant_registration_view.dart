import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/edit_services_sheet.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/registration_overview_cards.dart';

/// Post-signup Merchant Registration overview presenting mandatory studio & KYC setup
/// alongside quick Services/Staff actions and linking directly into the 5-tab flow.
class MerchantRegistrationView extends GetView<MerchantRegistrationController> {
  const MerchantRegistrationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.sandBackground,
      body: SafeArea(
        child: Obx(() {
          if (controller.shouldSkipToDashboard ||
              (controller.isLoading.value && controller.status.value == null)) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final status = controller.status.value;
          if (status == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          'Unable to load studio setup.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.loadVerificationStatus,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final details = controller.effectiveOnboardingDetails;
          final bp = details?.businessProfile;
          final loc = details?.location;
          final media = details?.media;
          final hasSubmittedDetails = status.onboardingDetails != null;

          final isVerified =
              details == null && status.currentStep >= status.totalSteps;
          final hasBusiness = isVerified || (bp?.isComplete ?? false);
          final hasLocation = isVerified || (loc?.isComplete ?? false);
          final hasBanners = isVerified || (media?.hasMandatoryMedia ?? false);
          final hasCompliance =
              isVerified || (details?.compliance.isComplete ?? false);
          final hasBankingAndKyc =
              isVerified ||
              ((details?.banking.isComplete ?? false) &&
                  (details?.ownerKyc.isComplete ?? false));

          final mandatoryCompletionFlags = [
            hasBusiness,
            hasLocation,
            hasBanners,
            hasCompliance,
            hasBankingAndKyc,
          ];
          final remainingRequired = mandatoryCompletionFlags
              .where((done) => !done)
              .length;
          final remainingStep1 =
              (hasBusiness ? 0 : 1) +
              (hasLocation ? 0 : 1) +
              (hasBanners ? 0 : 1);
          final remainingStep3 =
              (hasCompliance ? 0 : 1) + (hasBankingAndKyc ? 0 : 1);
          final nextRequiredTab = mandatoryCompletionFlags.indexOf(false);
          final activeTab = nextRequiredTab == -1 ? null : nextRequiredTab;
          final isSubmittedReview =
              hasSubmittedDetails && remainingRequired == 0 && !isVerified;

          final step1Items = [
            MandatoryStepSpec(
              icon: Icons.storefront_outlined,
              title: 'Business Name & Hours',
              subtitle: _businessSubtitle(bp, hasBusiness),
              isDone: hasBusiness,
              isNextAction: activeTab == 0,
              actionLabel: hasBusiness
                  ? 'Edit'
                  : (activeTab == 0 ? 'Start' : 'Add'),
              onTap: () => _openShopSetup(initialStep: 0),
            ),
            MandatoryStepSpec(
              icon: Icons.location_on_outlined,
              title: 'Salon Address & PIN',
              subtitle: _locationSubtitle(loc, hasLocation),
              isDone: hasLocation,
              isNextAction: activeTab == 1,
              actionLabel: hasLocation
                  ? 'Edit'
                  : (activeTab == 1 ? 'Add Pin' : 'Add'),
              onTap: () => _openShopSetup(initialStep: 1),
            ),
            MandatoryStepSpec(
              icon: Icons.photo_library_outlined,
              title: 'Upload 3+ Banner Photos',
              subtitle: _mediaSubtitle(media, hasBanners),
              isDone: hasBanners,
              isNextAction: activeTab == 2,
              actionLabel: hasBanners
                  ? 'Edit'
                  : (activeTab == 2 ? 'Add Photos' : 'Add'),
              onTap: () => _openShopSetup(initialStep: 2),
            ),
          ];

          final step3Items = [
            MandatoryStepSpec(
              icon: Icons.description_outlined,
              title: 'Tax & Municipal Licenses',
              subtitle: hasCompliance
                  ? 'PAN & business compliance added'
                  : 'PAN, GST/Exempt & Shop Act',
              isDone: hasCompliance,
              isNextAction: activeTab == 3,
              actionLabel: hasCompliance
                  ? 'Edit'
                  : (activeTab == 3 ? 'Add Tax' : 'Add'),
              onTap: () => _openShopSetup(initialStep: 3),
            ),
            MandatoryStepSpec(
              icon: Icons.account_balance_outlined,
              title: 'Bank & Owner KYC',
              subtitle: hasBankingAndKyc
                  ? 'Settlement bank & owner KYC linked'
                  : 'Bank account, IFSC & owner ID',
              isDone: hasBankingAndKyc,
              isNextAction: activeTab == 4,
              actionLabel: hasBankingAndKyc
                  ? 'Edit'
                  : (activeTab == 4 ? 'Add KYC' : 'Add'),
              onTap: () => _openShopSetup(initialStep: 4),
            ),
          ];

          return Column(
            children: [
              _OverviewHeader(
                welcomeSubtitle: controller.ownerWelcomeSubtitle,
                mandatoryCompletionFlags: mandatoryCompletionFlags,
                isSubmittedReview: isSubmittedReview,
                isVerified: isVerified,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
                  children: [
                    OverviewSectionHeader(
                      title: 'STEP 1 · STUDIO & BANNERS',
                      trailing: _requiredPill(remainingStep1),
                    ),
                    SizedBox(height: 8.h),
                    MandatoryStepsCard(steps: step1Items),
                    SizedBox(height: 16.h),
                    OverviewSectionHeader(
                      title: 'STEP 2 · SERVICES & STAFF',
                      trailing: Text(
                        'Quick Setup',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: QuickFloorActionTile(
                              icon: Icons.content_cut_rounded,
                              title: 'Services',
                              subtitle:
                                  '${status.selectedServices.length} selected · Edit',
                              highlightSubtitle: true,
                              onTap: () => _openEditServices(
                                context,
                                status.selectedServices,
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: QuickFloorActionTile(
                              icon: Icons.group_outlined,
                              title: 'Barbers',
                              subtitle: 'Add team roster',
                              onTap: () =>
                                  Get.toNamed<void>(AppRoutes.merchantStaff),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    OverviewSectionHeader(
                      title: 'STEP 3 · TAX, BANK & KYC',
                      trailing: _requiredPill(remainingStep3),
                    ),
                    SizedBox(height: 8.h),
                    MandatoryStepsCard(steps: step3Items),
                    SizedBox(height: 14.h),
                    VerificationSlaStrip(
                      message: _slaMessage(
                        remainingRequired: remainingRequired,
                        isSubmittedReview: isSubmittedReview,
                        isVerified: isVerified,
                        estimatedRemaining: status.estimatedRemaining,
                      ),
                    ),
                  ],
                ),
              ),
              _OverviewFooterDock(
                nextRequiredTab: activeTab,
                onPrimaryTap: activeTab != null
                    ? () => _openShopSetup(initialStep: activeTab)
                    : controller.proceedToDashboard,
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _requiredPill(int remaining) {
    final allDone = remaining == 0;
    return OverviewStatusPill(
      label: allDone ? 'All Done' : '$remaining Required',
      backgroundColor: allDone
          ? AppColorConstants.verifiedBg
          : AppColorConstants.warning.withValues(alpha: 0.14),
      textColor: allDone
          ? AppColorConstants.verifiedGreen
          : AppColorConstants.warning,
    );
  }

  Future<void> _openShopSetup({required int initialStep}) async {
    await Get.toNamed<void>(
      AppRoutes.merchantShopSetup,
      arguments: {'initialStep': initialStep},
    );
    controller.markReturnedFromSetup();
  }

  void _openEditServices(BuildContext context, List<String> currentServices) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => EditServicesSheet(
        initialSelected: currentServices,
        onSave: controller.saveSelectedServices,
      ),
    );
  }

  String _businessSubtitle(StudioBusinessProfile? bp, bool isDone) {
    if (isDone && bp != null && bp.studioName.trim().isNotEmpty) {
      return '${bp.studioName} · ${bp.totalChairs} chairs · ${bp.salonCategory}';
    }
    return 'Studio name, opening date & hours';
  }

  String _locationSubtitle(StudioLocationDetails? loc, bool isDone) {
    if (isDone && loc != null && loc.city.trim().isNotEmpty) {
      final area = loc.locality.trim().isNotEmpty
          ? '${loc.locality}, ${loc.city}'
          : loc.city;
      return '$area · ${loc.pincode}';
    }
    return 'Indian address, 6-digit PIN & map pin';
  }

  String _mediaSubtitle(StudioBannerMedia? media, bool isDone) {
    final sliderCount = media?.sliderImages.length ?? 0;
    if (isDone) {
      return 'Cover, storefront & $sliderCount slider photos';
    }
    return 'Cover, storefront & slider ($sliderCount/3)';
  }

  String _slaMessage({
    required int remainingRequired,
    required bool isSubmittedReview,
    required bool isVerified,
    required String estimatedRemaining,
  }) {
    if (isVerified) {
      return 'Your studio is verified and ready to receive customer bookings on NAIYO.';
    }
    if (isSubmittedReview || remainingRequired == 0) {
      return 'All mandatory steps complete ($estimatedRemaining). NAIYO completes verification within ${AppConstants.merchantVerificationSlaHours} hours.';
    }
    return 'Draft saved automatically. Complete all 5 mandatory steps to submit for ${AppConstants.merchantVerificationSlaHours}-hour verification.';
  }
}

class _OverviewHeader extends StatelessWidget {
  const _OverviewHeader({
    required this.welcomeSubtitle,
    required this.mandatoryCompletionFlags,
    required this.isSubmittedReview,
    required this.isVerified,
  });

  final String welcomeSubtitle;
  final List<bool> mandatoryCompletionFlags;
  final bool isSubmittedReview;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final title = isVerified
        ? 'Studio Verified'
        : (isSubmittedReview ? 'Studio Verification' : 'Launch Your Studio');

    final badgeLabel = isVerified
        ? 'Verified'
        : (isSubmittedReview ? 'In Review' : 'Draft · Not Live');
    final badgeBg = (isVerified || isSubmittedReview)
        ? AppColorConstants.verifiedBg
        : AppColorConstants.warning.withValues(alpha: 0.14);
    final badgeColor = (isVerified || isSubmittedReview)
        ? AppColorConstants.verifiedGreen
        : AppColorConstants.warning;

    return Container(
      padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 14.h),
      decoration: const BoxDecoration(
        color: AppColorConstants.white,
        border: Border(
          bottom: BorderSide(color: AppColorConstants.dividerWarm),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (canPop) ...[
                Material(
                  color: AppColorConstants.cardSurface,
                  shape: const CircleBorder(
                    side: BorderSide(color: AppColorConstants.border),
                  ),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Get.back<void>(),
                    child: SizedBox(
                      width: 38.r,
                      height: 38.r,
                      child: Icon(
                        Icons.arrow_back_rounded,
                        size: 20.r,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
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
                      welcomeSubtitle,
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
              SizedBox(width: 8.w),
              OverviewStatusPill(
                label: badgeLabel,
                backgroundColor: badgeBg,
                textColor: badgeColor,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          SegmentedLaunchProgressBar(completedSteps: mandatoryCompletionFlags),
        ],
      ),
    );
  }
}

class _OverviewFooterDock extends StatelessWidget {
  const _OverviewFooterDock({
    required this.nextRequiredTab,
    required this.onPrimaryTap,
  });

  final int? nextRequiredTab;
  final VoidCallback onPrimaryTap;

  String get _primaryLabel => switch (nextRequiredTab) {
    0 => 'Start Business Setup (Tab 1)',
    1 => 'Add Salon Address (Tab 2)',
    2 => 'Upload Photos (Opens Tab 3)',
    3 => 'Add Tax & Licenses (Tab 4)',
    4 => 'Complete Bank & KYC (Tab 5)',
    _ => 'Continue',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 12.h),
      decoration: const BoxDecoration(
        color: AppColorConstants.white,
        border: Border(
          top: BorderSide(color: AppColorConstants.dividerWarm),
        ),
      ),
      child: ElevatedButton(
        onPressed: onPrimaryTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColorConstants.primary,
          foregroundColor: AppColorConstants.white,
          minimumSize: Size.fromHeight(48.h),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                _primaryLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 6.w),
            Icon(Icons.arrow_forward_rounded, size: 18.r),
          ],
        ),
      ),
    );
  }
}
