import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/walk_in_booking_sheet.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/controllers/merchant_dashboard_controller.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/views/widgets/merchant_header_bar.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/views/widgets/staff_availability_card.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/views/widgets/studio_availability_card.dart';
import 'package:naiyo/features/salon_merchant/dashboard/presentation/views/widgets/studio_controls_grid.dart';
import 'package:naiyo/features/salon_merchant/shell/presentation/controllers/merchant_shell_controller.dart';
import 'package:naiyo/features/shared/auth/data/models/user_role.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Merchant Home dashboard displaying studio online toggle, staff availability, and studio controls.
class MerchantDashboardView extends GetView<MerchantDashboardController> {
  const MerchantDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value &&
              controller.dashboard.value == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColorConstants.primary,
              ),
            );
          }

          final dashboard = controller.dashboard.value;
          if (dashboard == null) {
            final err =
                controller.errorMessage.value ??
                'Unable to load studio dashboard.';
            final missingStudio = err.toLowerCase().contains(
              'studio not found',
            );
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(err, textAlign: TextAlign.center),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.loadDashboard,
                      child: const Text('Retry'),
                    ),
                    if (missingStudio) ...[
                      SizedBox(height: 8.h),
                      OutlinedButton(
                        onPressed: () =>
                            Get.toNamed<void>(AppRoutes.merchantRegistration),
                        child: const Text('Complete Studio Setup'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: AppColorConstants.primary,
            onRefresh: controller.loadDashboard,
            child: ListView(
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 24.h),
              children: [
                MerchantHeaderBar(
                  studioName: dashboard.studioName,
                  isVerified: dashboard.isVerified,
                  hasUnreadNotifications: dashboard.hasUnreadNotifications,
                  merchantInitial: dashboard.merchantInitial,
                  onNotificationsTap: () => Get.toNamed<void>(
                    AppRoutes.notifications,
                    arguments: UserRole.merchant,
                  ),
                  onProfileTap: () {
                    if (Get.isRegistered<MerchantShellController>()) {
                      Get.find<MerchantShellController>().changeTab(3);
                    }
                  },
                ),
                SizedBox(height: 18.h),
                StudioAvailabilityCard(
                  isAcceptingBookings: dashboard.isAcceptingBookings,
                  activeChairsCount: dashboard.activeChairsCount,
                  nextSlot: dashboard.nextSlot,
                  onToggle: () async {
                    final ok = await controller.toggleStudioAvailability();
                    if (!context.mounted) return;
                    if (ok) {
                      AppToast.success(
                        controller.dashboard.value?.isAcceptingBookings == true
                            ? 'Studio is now accepting bookings.'
                            : 'Studio is no longer accepting bookings.',
                      );
                    } else {
                      _showError('Unable to update studio availability.');
                    }
                  },
                ),
                SizedBox(height: 12.h),
                _WalkInQuickActionCard(
                  onTap: () => _openWalkInSheet(context),
                ),
                SizedBox(height: 22.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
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
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: dashboard.onFloorCount > 0
                            ? AppColorConstants.verifiedBg
                            : AppColorConstants.sandBackground,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: dashboard.onFloorCount > 0
                              ? AppColorConstants.verifiedGreen.withValues(
                                  alpha: 0.3,
                                )
                              : AppColorConstants.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7.r,
                            height: 7.r,
                            decoration: BoxDecoration(
                              color: dashboard.onFloorCount > 0
                                  ? AppColorConstants.verifiedGreen
                                  : AppColorConstants.textSecondary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            '${dashboard.onFloorCount} of ${dashboard.staff.length} on floor',
                            style: TextStyle(
                              fontSize: AppFontSizes.caption.sp,
                              fontWeight: FontWeight.w600,
                              color: dashboard.onFloorCount > 0
                                  ? AppColorConstants.verifiedGreen
                                  : AppColorConstants.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                StaffAvailabilityCard(
                  staff: dashboard.staff,
                  onToggleStaff: (staffId) async {
                    final ok = await controller.toggleStaffFloorStatus(staffId);
                    if (!context.mounted) return;
                    if (ok) {
                      final updated = controller.dashboard.value?.staff
                          .where((s) => s.id == staffId)
                          .firstOrNull;
                      if (updated == null) {
                        AppToast.success('Staff availability updated.');
                      } else {
                        AppToast.success(
                          updated.isOnFloor
                              ? '${updated.name} is now on the floor.'
                              : '${updated.name} is off the floor.',
                        );
                      }
                    } else {
                      _showError('Unable to update staff status.');
                    }
                  },
                  onAddStaff: () => Get.toNamed<void>(AppRoutes.merchantStaff),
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
                      Get.toNamed<void>(AppRoutes.merchantServices),
                  onServiceScore: () {
                    if (Get.isRegistered<MerchantShellController>()) {
                      Get.find<MerchantShellController>().changeTab(2);
                    }
                  },
                  onAddStaff: () => Get.toNamed<void>(AppRoutes.merchantStaff),
                  onVerification: () => Get.toNamed<void>(
                    AppRoutes.merchantRegistration,
                    arguments: const {'fromSettings': true},
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  void _openWalkInSheet(BuildContext context) {
    if (!Get.isRegistered<MerchantBookingsController>()) return;
    showWalkInBookingSheet(context, Get.find<MerchantBookingsController>());
  }

  void _showError(String fallback) {
    final msg = controller.errorMessage.value;
    AppToast.error((msg != null && msg.isNotEmpty) ? msg : fallback);
  }
}

class _WalkInQuickActionCard extends StatelessWidget {
  const _WalkInQuickActionCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(24.r),
      child: InkWell(
        key: const Key('dashboard_add_walk_in_button'),
        borderRadius: BorderRadius.circular(24.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
          child: Row(
            children: [
              Container(
                width: 42.r,
                height: 42.r,
                decoration: BoxDecoration(
                  color: AppColorConstants.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 20.r,
                  color: AppColorConstants.primary,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Walk-In',
                      style: TextStyle(
                        fontSize: AppFontSizes.body.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Quickly add a walk-in client to upcoming',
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
                Icons.arrow_forward_ios_rounded,
                size: 16.r,
                color: AppColorConstants.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
