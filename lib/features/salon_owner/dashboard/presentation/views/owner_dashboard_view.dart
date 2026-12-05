import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/viewmodels/owner_dashboard_viewmodel.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/widgets/owner_header_bar.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/widgets/staff_availability_card.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/widgets/studio_availability_card.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/widgets/studio_controls_grid.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/viewmodels/owner_shell_viewmodel.dart';

/// Salon Owner Home dashboard displaying studio online toggle, staff availability, and studio controls.
class OwnerDashboardView extends GetView<OwnerDashboardViewModel> {
  const OwnerDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sandBackground,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.dashboard.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.espresso),
            );
          }

          final dashboard = controller.dashboard.value;
          if (dashboard == null) {
            return Center(
              child: Text(
                controller.errorMessage.value ??
                    'Unable to load studio dashboard.',
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.espresso,
            onRefresh: controller.loadDashboard,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
              children: [
                OwnerHeaderBar(
                  studioName: dashboard.studioName,
                  isVerified: dashboard.isVerified,
                  hasUnreadNotifications: dashboard.hasUnreadNotifications,
                  ownerInitial: dashboard.ownerInitial,
                  onNotificationsTap: () => _showMessage(
                    context,
                    'All booking alerts are up to date',
                  ),
                  onProfileTap: () {
                    if (Get.isRegistered<OwnerShellViewModel>()) {
                      Get.find<OwnerShellViewModel>().changeTab(3);
                    }
                  },
                ),
                const SizedBox(height: 18),
                StudioAvailabilityCard(
                  isAcceptingBookings: dashboard.isAcceptingBookings,
                  activeChairsCount: dashboard.activeChairsCount,
                  nextSlot: dashboard.nextSlot,
                  onToggle: controller.toggleStudioAvailability,
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Expanded(
                      child: Text(
                        'Staff Availability',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontFamilyFallback: ['Times New Roman', 'serif'],
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.espresso,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${dashboard.onFloorCount} of ${dashboard.staff.length} on floor',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                StaffAvailabilityCard(
                  staff: dashboard.staff,
                  onToggleStaff: controller.toggleStaffFloorStatus,
                  onAddStaff: () => _showMessage(
                    context,
                    'Add Staff & selfie verification coming soon',
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Studio Controls',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: ['Times New Roman', 'serif'],
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
                const SizedBox(height: 12),
                StudioControlsGrid(
                  dashboard: dashboard,
                  onEditServices: () => _showMessage(
                    context,
                    'Edit Services (${dashboard.activeServicesCount} active items)',
                  ),
                  onServiceScore: () => _showMessage(
                    context,
                    'Service Score: ${dashboard.serviceScorePercent}% (${dashboard.averageRating}★)',
                  ),
                  onAddStaff: () => _showMessage(
                    context,
                    'Add Staff & ID verification coming soon',
                  ),
                  onVerification: () => _showMessage(
                    context,
                    'Verification: ${dashboard.verificationSubtitle}',
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
