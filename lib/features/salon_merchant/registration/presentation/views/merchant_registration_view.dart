import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/controllers/merchant_registration_controller.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/edit_services_sheet.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/selected_services_summary_card.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/verification_status_card.dart';
import 'package:naiyo/features/salon_merchant/registration/presentation/views/widgets/verification_tracker_card.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Studio Verification screen tracking the 4-stage 24-hour onboarding verification flow.
class MerchantRegistrationView extends GetView<MerchantRegistrationController> {
  const MerchantRegistrationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.status.value == null) {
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
                          'Unable to load studio verification.',
                      textAlign: TextAlign.center,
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

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 12.h),
                child: Row(
                  children: [
                    Material(
                      color: AppColorConstants.cardSurface,
                      shape: const CircleBorder(
                        side: BorderSide(color: AppColorConstants.border),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          if (Navigator.of(context).canPop()) {
                            Get.back<void>();
                          } else {
                            Get.offAllNamed(AppRoutes.merchantShell);
                          }
                        },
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
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Studio Verification',
                            style: TextStyle(
                              fontSize: AppFontSizes.heading.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          SizedBox(height: 1.h),
                          Text(
                            'Completed within 24 hours',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColorConstants.border),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 28.h),
                  children: [
                    VerificationStatusCard(status: status),
                    SizedBox(height: 22.h),
                    Text(
                      'Verification Tracker',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    VerificationTrackerCard(steps: status.steps),
                    SizedBox(height: 16.h),
                    SelectedServicesSummaryCard(
                      count: status.selectedServices.length,
                      previewText: status.servicesPreview,
                      onEdit: () => _openEditServices(
                        context,
                        status.selectedServices,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    OutlinedButton.icon(
                      onPressed: () => Get.toNamed<void>(AppRoutes.merchantShopSetup),
                      icon: Icon(Icons.edit_document, size: 18.r),
                      label: const Text('Edit Studio & KYC Details'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColorConstants.textPrimary,
                        side: const BorderSide(color: AppColorConstants.border),
                        minimumSize: Size.fromHeight(48.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: () => Get.offAllNamed(AppRoutes.merchantShell),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: Size.fromHeight(50.h),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26.r),
                        ),
                      ),
                      child: const Text('Go to Studio Dashboard'),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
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
        onSave: (updated) => controller.saveSelectedServices(updated),
      ),
    );
  }
}
