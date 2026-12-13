import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/controllers/owner_dashboard_controller.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/views/widgets/owner_header_bar.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/views/widgets/staff_availability_card.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/views/widgets/studio_availability_card.dart';
import 'package:naiyo/features/salon_owner/dashboard/presentation/views/widgets/studio_controls_grid.dart';
import 'package:naiyo/features/salon_owner/shell/presentation/controllers/owner_shell_controller.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner Home dashboard displaying studio online toggle, staff availability, and studio controls.
class OwnerDashboardView extends GetView<OwnerDashboardController> {
  const OwnerDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.dashboard.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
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
            color: AppColorConstants.primary,
            onRefresh: controller.loadDashboard,
            child: ListView(
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 24.h),
              children: [
                OwnerHeaderBar(
                  studioName: dashboard.studioName,
                  isVerified: dashboard.isVerified,
                  hasUnreadNotifications: dashboard.hasUnreadNotifications,
                  ownerInitial: dashboard.ownerInitial,
                  onNotificationsTap: () => Get.toNamed<void>(
                    AppRoutes.notifications,
                    arguments: UserRole.salonOwner,
                  ),
                  onProfileTap: () {
                    if (Get.isRegistered<OwnerShellController>()) {
                      Get.find<OwnerShellController>().changeTab(3);
                    }
                  },
                ),
                SizedBox(height: 18.h),
                StudioAvailabilityCard(
                  isAcceptingBookings: dashboard.isAcceptingBookings,
                  activeChairsCount: dashboard.activeChairsCount,
                  nextSlot: dashboard.nextSlot,
                  onToggle: controller.toggleStudioAvailability,
                ),
                SizedBox(height: 22.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        'Staff Availability',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      '${dashboard.onFloorCount} of ${dashboard.staff.length} on floor',
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                StaffAvailabilityCard(
                  staff: dashboard.staff,
                  onToggleStaff: controller.toggleStaffFloorStatus,
                  onAddStaff: () => Get.toNamed<void>(AppRoutes.ownerStaff),
                ),
                SizedBox(height: 22.h),
                Text(
                  'Studio Controls',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 12.h),
                StudioControlsGrid(
                  dashboard: dashboard,
                  onEditServices: () =>
                      Get.toNamed<void>(AppRoutes.ownerServices),
                  onServiceScore: () {
                    if (Get.isRegistered<OwnerShellController>()) {
                      Get.find<OwnerShellController>().changeTab(2);
                    }
                  },
                  onAddStaff: () => Get.toNamed<void>(AppRoutes.ownerStaff),
                  onVerification: () =>
                      Get.toNamed<void>(AppRoutes.ownerRegistration),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
