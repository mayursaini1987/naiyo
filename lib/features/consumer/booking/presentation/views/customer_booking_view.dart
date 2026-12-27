import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/barber_option_card.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/booking_header_bar.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/booking_sheets.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/date_time_selector.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/service_option_card.dart';
import 'package:naiyo/features/consumer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/features/consumer/shell/presentation/views/widgets/customer_bottom_nav_bar.dart';

/// Book Appointment screen presenting the featured service card, date & time
/// selectors, stylist picker, and Confirm Booking CTA.
class CustomerBookingView extends StatefulWidget {
  const CustomerBookingView({super.key});

  @override
  State<CustomerBookingView> createState() => _CustomerBookingViewState();
}

class _CustomerBookingViewState extends State<CustomerBookingView> {
  late final CustomerBookingController controller;
  late final dynamic _routeArguments;

  @override
  void initState() {
    super.initState();
    controller = Get.find<CustomerBookingController>();
    _routeArguments = Get.arguments;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      controller.loadFromArguments(_routeArguments);
    });
  }

  void _onBottomNavTap(int tabIndex) {
    var reachedShell = false;
    Get.until((route) {
      if (route.settings.name == AppRoutes.customerShell) {
        reachedShell = true;
        return true;
      }
      return route.isFirst;
    });
    if (reachedShell) {
      if (Get.isRegistered<CustomerShellController>()) {
        Get.find<CustomerShellController>().changeTab(tabIndex);
      }
      return;
    }
    Get.offAllNamed<void>(
      AppRoutes.customerShell,
      arguments: {'tabIndex': tabIndex},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        bottom: false,
        child: Obx(() {
          if (controller.isLoading.value && controller.options.value == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          final options = controller.options.value;
          final service = controller.selectedService.value;
          if (options == null || service == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.errorMessage.value ??
                          (options != null
                              ? 'No active services available for this studio right now.'
                              : 'Unable to load booking options.'),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: controller.retryLoad,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              BookingHeaderBar(
                studioName: options.studioName,
                isVerified: options.isVerified,
                onBack: Get.back<void>,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 20.h),
                  children: [
                    BookingServiceSummaryCard(
                      services: controller.selectedServices.isNotEmpty
                          ? controller.selectedServices.toList(growable: false)
                          : [service],
                      totalPrice: controller.subtotal,
                      totalDurationMinutes: controller.totalDurationMinutes,
                      onSummaryTap: () =>
                          showServiceSummarySheet(context, controller),
                    ),
                    SizedBox(height: 22.h),
                    Builder(
                      builder: (_) {
                        final stylists = [
                          CustomerBookingController.anyBarber,
                          ...options.barbers.where(
                            (b) =>
                                b.id.trim().isNotEmpty &&
                                b.name.trim().toLowerCase() != 'any',
                          ),
                        ];
                        final selectedId =
                            controller.selectedBarber.value?.id ?? '';

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Choose Stylist',
                                  style: TextStyle(
                                    fontSize: AppFontSizes.heading.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColorConstants.textPrimary,
                                  ),
                                ),
                                const Spacer(),
                                if (selectedId.isNotEmpty)
                                  GestureDetector(
                                    onTap: controller.clearBarber,
                                    child: Text(
                                      'Clear',
                                      style: TextStyle(
                                        fontSize: AppFontSizes.caption.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColorConstants.primary,
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    'Optional',
                                    style: TextStyle(
                                      fontSize: AppFontSizes.caption.sp,
                                      fontWeight: FontWeight.w500,
                                      color: AppColorConstants.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 14.h),
                            if (stylists.length <= 3)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: stylists.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final barber = entry.value;
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        right: index == stylists.length - 1
                                            ? 0
                                            : 10.w,
                                      ),
                                      child: BarberOptionCard(
                                        barber: barber,
                                        isSelected: barber.id == selectedId,
                                        onTap: () =>
                                            controller.selectBarber(barber),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              )
                            else
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                clipBehavior: Clip.none,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: stylists.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final barber = entry.value;
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: index == stylists.length - 1
                                            ? 0
                                            : 12.w,
                                      ),
                                      child: SizedBox(
                                        width: 112.w,
                                        child: BarberOptionCard(
                                          barber: barber,
                                          isSelected: barber.id == selectedId,
                                          onTap: () =>
                                              controller.selectBarber(barber),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 22.h),
                    DateTimeSelector(
                      dates: options.dates,
                      selectedDate: controller.selectedDate.value,
                      timeSlots: options.timeSlots,
                      selectedTimeSlot: controller.selectedTimeSlot.value,
                      slotOptions: controller.slotOptions.toList(
                        growable: false,
                      ),
                      isLoadingSlots: controller.isLoadingSlots.value,
                      nextAvailableSlotLabel:
                          controller.nextAvailableSlotLabel.value,
                      onSelectDate: controller.selectDate,
                      onSelectTimeSlot: controller.selectTimeSlot,
                    ),
                    if (controller.appliedPromoCode.value.isNotEmpty) ...[
                      SizedBox(height: 14.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.verifiedBg,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_offer_outlined,
                              size: 15.r,
                              color: AppColorConstants.verifiedGreen,
                            ),
                            SizedBox(width: 6.w),
                            Expanded(
                              child: Text(
                                '${controller.appliedPromoCode.value} applied · ₹${controller.totalUpfront.toStringAsFixed(2)} at checkout',
                                style: TextStyle(
                                  fontSize: AppFontSizes.caption.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColorConstants.verifiedGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 22.h),
                    ElevatedButton(
                      onPressed: controller.isSubmitting.value
                          ? null
                          : () => showBookingCheckoutSheet(context, controller),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: Size.fromHeight(52.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26.r),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Request Booking',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
      bottomNavigationBar: CustomerBottomNavBar(
        currentIndex: 2,
        onTap: _onBottomNavTap,
        roundedTop: true,
      ),
    );
  }
}
