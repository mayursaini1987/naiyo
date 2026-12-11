import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/controllers/owner_registration_controller.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/views/widgets/edit_services_sheet.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/views/widgets/selected_services_summary_card.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/views/widgets/verification_status_card.dart';
import 'package:naiyo/features/salon_owner/registration/presentation/views/widgets/verification_tracker_card.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Studio Verification screen tracking the 4-stage 24-hour onboarding verification flow.
class OwnerRegistrationView extends GetView<OwnerRegistrationController> {
  const OwnerRegistrationView({super.key});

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
              child: Text(
                controller.errorMessage.value ??
                    'Unable to load studio verification.',
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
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
                            Get.offAllNamed(AppRoutes.ownerShell);
                          }
                        },
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Studio Verification',
                            style: TextStyle(
                              fontSize: AppFontSizes.titleLarge,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          SizedBox(height: 1),
                          Text(
                            'Completed within 24 hours',
                            style: TextStyle(
                              fontSize: AppFontSizes.subtitle,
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
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                  children: [
                    VerificationStatusCard(status: status),
                    const SizedBox(height: 22),
                    const Text(
                      'Verification Tracker',
                      style: TextStyle(
                        fontSize: AppFontSizes.titleLarge,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    VerificationTrackerCard(steps: status.steps),
                    const SizedBox(height: 16),
                    SelectedServicesSummaryCard(
                      count: status.selectedServices.length,
                      previewText: status.servicesPreview,
                      onEdit: () => _openEditServices(
                        context,
                        status.selectedServices,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => Get.toNamed<void>(AppRoutes.ownerShopSetup),
                      icon: const Icon(Icons.edit_document, size: 18),
                      label: const Text('Edit Studio & KYC Details'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColorConstants.textPrimary,
                        side: const BorderSide(color: AppColorConstants.border),
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Get.offAllNamed(AppRoutes.ownerShell),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: const Size.fromHeight(50),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditServicesSheet(
        initialSelected: currentServices,
        onSave: (updated) => controller.saveSelectedServices(updated),
      ),
    );
  }
}
