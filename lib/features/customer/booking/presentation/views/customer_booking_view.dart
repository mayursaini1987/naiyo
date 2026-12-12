import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/barber_option_card.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/booking_header_bar.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/booking_sheets.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/date_time_selector.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/service_option_card.dart';
import 'package:naiyo/features/customer/shell/presentation/controllers/customer_shell_controller.dart';
import 'package:naiyo/features/customer/shell/presentation/views/widgets/customer_bottom_nav_bar.dart';

/// Book Appointment screen presenting the featured service card, date & time
/// selectors, stylist picker, and Confirm Booking CTA.
class CustomerBookingView extends GetView<CustomerBookingController> {
  const CustomerBookingView({super.key});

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
              child: Text(
                controller.errorMessage.value ??
                    'Unable to load booking options.',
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
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                  children: [
                    BookingServiceSummaryCard(
                      service: service,
                      onSummaryTap: () =>
                          showServiceSummarySheet(context, controller),
                    ),
                    const SizedBox(height: 22),
                    DateTimeSelector(
                      dates: options.dates,
                      selectedDate: controller.selectedDate.value,
                      timeSlots: options.timeSlots,
                      selectedTimeSlot: controller.selectedTimeSlot.value,
                      onSelectDate: controller.selectDate,
                      onSelectTimeSlot: controller.selectTimeSlot,
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Choose Stylist',
                      style: TextStyle(
                        fontSize: AppFontSizes.heading,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: options.barbers.asMap().entries.map((entry) {
                        final index = entry.key;
                        final barber = entry.value;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: index == options.barbers.length - 1
                                  ? 0
                                  : 10,
                            ),
                            child: BarberOptionCard(
                              barber: barber,
                              isSelected: barber.id ==
                                  controller.selectedBarber.value?.id,
                              onTap: () => controller.selectBarber(barber),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (controller.appliedPromoCode.value.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.verifiedBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_offer_outlined,
                              size: 15,
                              color: AppColorConstants.verifiedGreen,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${controller.appliedPromoCode.value} applied · \$${controller.totalUpfront.toStringAsFixed(2)} at checkout',
                                style: const TextStyle(
                                  fontSize: AppFontSizes.caption,
                                  fontWeight: FontWeight.w600,
                                  color: AppColorConstants.verifiedGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: controller.isSubmitting.value
                          ? null
                          : () => showBookingCheckoutSheet(context, controller),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Confirm Booking',
                        style: TextStyle(
                          fontSize: AppFontSizes.body,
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
