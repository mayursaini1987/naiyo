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
              child: CircularProgressIndicator(
                color: AppColorConstants.primary,
              ),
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
          final isVerified =
              status.isVerified ||
              (details == null && status.currentStep >= status.totalSteps);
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
          final isSubmittedReview = status.isUnderReview;
          final isRejectedReview = status.hasDeclinedDocuments;
          final declinedReviews = details?.declinedReviews ?? const [];
          final approvedReviewCount = details?.approvedReviewCount ?? 0;
          final firstDeclinedTab = declinedReviews.isEmpty
              ? null
              : _stepIndexForDocumentKey(declinedReviews.first.documentKey);

          final step1Items = [
            MandatoryStepSpec(
              icon: Icons.storefront_outlined,
              title: 'Business Name & Hours',
              subtitle: _businessSubtitle(bp, hasBusiness),
              isDone: hasBusiness,
              isNextAction: !isSubmittedReview && activeTab == 0,
              actionLabel: isSubmittedReview
                  ? ''
                  : hasBusiness
                  ? 'Edit'
                  : (activeTab == 0 ? 'Start' : 'Add'),
              onTap: isSubmittedReview
                  ? null
                  : () => _openShopSetup(initialStep: 0),
            ),
            MandatoryStepSpec(
              icon: Icons.location_on_outlined,
              title: 'Salon Address & PIN',
              subtitle: _locationSubtitle(loc, hasLocation),
              isDone: hasLocation,
              isNextAction: !isSubmittedReview && activeTab == 1,
              actionLabel: isSubmittedReview
                  ? ''
                  : hasLocation
                  ? 'Edit'
                  : (activeTab == 1 ? 'Add Pin' : 'Add'),
              onTap: isSubmittedReview
                  ? null
                  : () => _openShopSetup(initialStep: 1),
            ),
            MandatoryStepSpec(
              icon: Icons.photo_library_outlined,
              title: 'Upload 3+ Banner Photos',
              subtitle: _mediaSubtitle(media, hasBanners),
              isDone: hasBanners,
              isNextAction: !isSubmittedReview && activeTab == 2,
              actionLabel: isSubmittedReview
                  ? ''
                  : hasBanners
                  ? 'Edit'
                  : (activeTab == 2 ? 'Add Photos' : 'Add'),
              onTap: isSubmittedReview
                  ? null
                  : () => _openShopSetup(initialStep: 2),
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
              isNextAction: !isSubmittedReview && activeTab == 3,
              actionLabel: isSubmittedReview
                  ? ''
                  : hasCompliance
                  ? 'Edit'
                  : (activeTab == 3 ? 'Add Tax' : 'Add'),
              onTap: isSubmittedReview
                  ? null
                  : () => _openShopSetup(initialStep: 3),
            ),
            MandatoryStepSpec(
              icon: Icons.account_balance_outlined,
              title: 'Bank & Owner KYC',
              subtitle: hasBankingAndKyc
                  ? 'Settlement bank & owner KYC linked'
                  : 'Bank account, IFSC & owner ID',
              isDone: hasBankingAndKyc,
              isNextAction: !isSubmittedReview && activeTab == 4,
              actionLabel: isSubmittedReview
                  ? ''
                  : hasBankingAndKyc
                  ? 'Edit'
                  : (activeTab == 4 ? 'Add KYC' : 'Add'),
              onTap: isSubmittedReview
                  ? null
                  : () => _openShopSetup(initialStep: 4),
            ),
          ];

          return Column(
            children: [
              _OverviewHeader(
                welcomeSubtitle: controller.ownerWelcomeSubtitle,
                mandatoryCompletionFlags: mandatoryCompletionFlags,
                isSubmittedReview: isSubmittedReview,
                isRejectedReview: isRejectedReview,
                isVerified: isVerified,
                onLogout: controller.signOut,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
                  children: [
                    if (isRejectedReview) ...[
                      _DocumentReviewActionCard(
                        approvedCount: approvedReviewCount,
                        declinedReviews: declinedReviews,
                        fallbackReason: status.rejectionReason,
                        onFixTap: () =>
                            _openShopSetup(initialStep: firstDeclinedTab ?? 2),
                      ),
                      SizedBox(height: 16.h),
                    ],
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
                              subtitle: isSubmittedReview
                                  ? '${status.selectedServices.length} selected'
                                  : '${status.selectedServices.length} selected · Edit',
                              highlightSubtitle: true,
                              onTap: isSubmittedReview
                                  ? null
                                  : () => _openEditServices(
                                      context,
                                      status.selectedServiceIds,
                                    ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: QuickFloorActionTile(
                              icon: Icons.group_outlined,
                              title: 'Barbers',
                              subtitle: isSubmittedReview
                                  ? 'Team roster'
                                  : 'Add team roster',
                              onTap: isSubmittedReview
                                  ? null
                                  : () => Get.toNamed<void>(
                                      AppRoutes.merchantStaff,
                                    ),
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
                        isRejectedReview: isRejectedReview,
                        isVerified: isVerified,
                        estimatedRemaining: status.estimatedRemaining,
                      ),
                    ),
                  ],
                ),
              ),
              _OverviewFooterDock(
                isUnderReview: isSubmittedReview,
                isRejectedReview: isRejectedReview,
                nextRequiredTab: activeTab,
                onPrimaryTap: isRejectedReview
                    ? () => _openShopSetup(initialStep: firstDeclinedTab ?? 2)
                    : (activeTab != null
                          ? () => _openShopSetup(initialStep: activeTab)
                          : controller.proceedToDashboard),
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
    final serviceCatalog = controller.loadServiceCatalog();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => EditServicesSheet(
        serviceCatalog: serviceCatalog,
        initialSelected: currentServices,
        onSave: controller.saveSelectedServices,
        getErrorMessage: () => controller.errorMessage.value,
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

  int _stepIndexForDocumentKey(String documentKey) {
    if (documentKey == 'studio_cover' ||
        documentKey == 'studio_storefront' ||
        documentKey.startsWith('slider:')) {
      return 2;
    }
    if (const [
      'bank_proof_doc',
      'kyc_id_front',
      'kyc_id_back',
      'owner_selfie',
    ].contains(documentKey)) {
      return 4;
    }
    return 3;
  }

  String _slaMessage({
    required int remainingRequired,
    required bool isSubmittedReview,
    required bool isRejectedReview,
    required bool isVerified,
    required String estimatedRemaining,
  }) {
    if (isVerified) {
      return 'Your studio is verified and ready to receive customer bookings on NAIYO.';
    }
    if (isRejectedReview) {
      return 'Re-upload only the declined items above. Approved documents remain locked with a checkmark.';
    }
    if (isSubmittedReview || remainingRequired == 0) {
      return 'All mandatory steps complete ($estimatedRemaining). NAIYO completes verification within ${AppConstants.merchantVerificationSlaHours} hours.';
    }
    return 'Draft saved automatically. Complete all 5 mandatory steps to submit for ${AppConstants.merchantVerificationSlaHours}-hour verification.';
  }
}

class _DocumentReviewActionCard extends StatelessWidget {
  const _DocumentReviewActionCard({
    required this.approvedCount,
    required this.declinedReviews,
    required this.fallbackReason,
    required this.onFixTap,
  });

  final int approvedCount;
  final List<DocumentReviewState> declinedReviews;
  final String? fallbackReason;
  final VoidCallback onFixTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColorConstants.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColorConstants.error.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.assignment_late_outlined,
                size: 20.r,
                color: AppColorConstants.error,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  declinedReviews.isEmpty
                      ? 'Re-upload Requested'
                      : '${declinedReviews.length} ${declinedReviews.length == 1 ? 'Item Needs' : 'Items Need'} Re-upload',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.error,
                  ),
                ),
              ),
              if (approvedCount > 0)
                OverviewStatusPill(
                  label: '$approvedCount Approved',
                  backgroundColor: AppColorConstants.verifiedBg,
                  textColor: AppColorConstants.verifiedGreen,
                ),
            ],
          ),
          if (declinedReviews.isNotEmpty) ...[
            SizedBox(height: 10.h),
            ...declinedReviews.map(
              (item) => Padding(
                padding: EdgeInsets.only(bottom: 6.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 15.r,
                      color: AppColorConstants.error,
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        '${item.label}: ${item.reasonSummary}',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else if (fallbackReason != null &&
              fallbackReason!.trim().isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              fallbackReason!.trim(),
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                color: AppColorConstants.textPrimary,
              ),
            ),
          ],
          SizedBox(height: 8.h),
          OutlinedButton.icon(
            onPressed: onFixTap,
            icon: const Icon(Icons.upload_file_outlined),
            label: const Text('Re-upload Declined Items'),
          ),
        ],
      ),
    );
  }
}

class _OverviewHeader extends StatelessWidget {
  const _OverviewHeader({
    required this.welcomeSubtitle,
    required this.mandatoryCompletionFlags,
    required this.isSubmittedReview,
    required this.isRejectedReview,
    required this.isVerified,
    required this.onLogout,
  });

  final String welcomeSubtitle;
  final List<bool> mandatoryCompletionFlags;
  final bool isSubmittedReview;
  final bool isRejectedReview;
  final bool isVerified;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final title = isVerified
        ? 'Studio Verified'
        : isRejectedReview
        ? 'Action Required'
        : (isSubmittedReview ? 'Studio Verification' : 'Launch Your Studio');

    final badgeLabel = isVerified
        ? 'Verified'
        : isRejectedReview
        ? 'Re-upload Requested'
        : (isSubmittedReview ? 'Under Review' : 'Draft · Not Live');
    final badgeBg = isRejectedReview
        ? AppColorConstants.error.withValues(alpha: 0.12)
        : (isVerified || isSubmittedReview)
        ? AppColorConstants.verifiedBg
        : AppColorConstants.warning.withValues(alpha: 0.14);
    final badgeColor = isRejectedReview
        ? AppColorConstants.error
        : (isVerified || isSubmittedReview)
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
              Tooltip(
                message: 'Log out',
                child: Semantics(
                  button: true,
                  label: 'Log out',
                  child: Material(
                    color: AppColorConstants.cardSurface,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColorConstants.border),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onLogout,
                      child: SizedBox(
                        width: 38.r,
                        height: 38.r,
                        child: Icon(
                          Icons.close_rounded,
                          size: 20.r,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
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
    required this.isUnderReview,
    required this.isRejectedReview,
    required this.nextRequiredTab,
    required this.onPrimaryTap,
  });

  final bool isUnderReview;
  final bool isRejectedReview;
  final int? nextRequiredTab;
  final VoidCallback onPrimaryTap;

  String get _primaryLabel => isRejectedReview
      ? 'Fix Declined Documents'
      : switch (nextRequiredTab) {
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
        border: Border(top: BorderSide(color: AppColorConstants.dividerWarm)),
      ),
      child: isUnderReview
          ? Semantics(
              container: true,
              liveRegion: true,
              label: 'Under Review',
              child: Container(
                width: double.infinity,
                height: 48.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColorConstants.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Text(
                  'Under Review',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.warning,
                  ),
                ),
              ),
            )
          : ElevatedButton(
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
