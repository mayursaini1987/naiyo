import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/dummy_data_banner.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/price_breakdown_card.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/service_option_card.dart';

/// Opens the Service Summary & Service Switcher modal sheet.
void showServiceSummarySheet(
  BuildContext context,
  CustomerBookingController controller,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColorConstants.cardSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
    ),
    builder: (sheetCtx) => _ServiceSummarySheet(controller: controller),
  );
}

/// Opens the Review & Payment checkout sheet triggered by Confirm Booking.
void showBookingCheckoutSheet(
  BuildContext context,
  CustomerBookingController controller,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColorConstants.cardSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
    ),
    builder: (sheetCtx) => _BookingCheckoutSheet(controller: controller),
  );
}

class _ServiceSummarySheet extends StatelessWidget {
  const _ServiceSummarySheet({required this.controller});

  final CustomerBookingController controller;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final options = controller.options.value;
          final selectedIds =
              controller.selectedServices.map((s) => s.id).toSet();
          if (options == null || selectedIds.isEmpty) {
            return const SizedBox.shrink();
          }
          final totalLabel = controller.subtotal % 1 == 0
              ? '₹${controller.subtotal.toStringAsFixed(0)}'
              : '₹${controller.subtotal.toStringAsFixed(2)}';

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SheetHandle(),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Service Summary',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Close',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        options.studioName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ),
                    if (options.isVerified) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.verifiedBg,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 13.r,
                              color: AppColorConstants.verifiedGreen,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Verified',
                              style: TextStyle(
                                fontSize: AppFontSizes.caption.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColorConstants.verifiedGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  '${selectedIds.length} ${selectedIds.length == 1 ? 'service' : 'services'} selected · $totalLabel · ${controller.totalDurationMinutes} min',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.primary,
                  ),
                ),
                SizedBox(height: 12.h),
                ...options.services.map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: ServiceOptionCard(
                      service: item,
                      isSelected: selectedIds.contains(item.id),
                      onTap: () => controller.toggleService(item),
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: Size.fromHeight(50.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26.r),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Done'),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _BookingCheckoutSheet extends StatelessWidget {
  const _BookingCheckoutSheet({required this.controller});

  final CustomerBookingController controller;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final options = controller.options.value;
          final service = controller.selectedService.value;
          final date = controller.selectedDate.value;
          final slot = controller.selectedTimeSlot.value;
          final barber = controller.selectedBarber.value;
          if (options == null ||
              service == null ||
              date == null ||
              slot == null ||
              barber == null) {
            return const SizedBox.shrink();
          }

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20.w,
              12.h,
              20.w,
              22.h + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SheetHandle(),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Review & Send Request',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: 'Close',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.surface,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: AppColorConstants.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        options.studioName,
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      _SummaryInfoLine(
                        icon: Icons.content_cut_rounded,
                        text:
                            '${controller.selectedServicesSummary} · ${controller.totalDurationMinutes} min',
                      ),
                      SizedBox(height: 4.h),
                      _SummaryInfoLine(
                        icon: Icons.calendar_today_outlined,
                        text: '${date.ticketLabel} · $slot',
                      ),
                      SizedBox(height: 4.h),
                      _SummaryInfoLine(
                        icon: Icons.person_outline_rounded,
                        text: 'Stylist: ${barber.name}',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14.h),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColorConstants.surface,
                    borderRadius: BorderRadius.circular(22.r),
                    border: Border.all(color: AppColorConstants.border),
                  ),
                  child: PriceBreakdownCard(
                    serviceName: controller.selectedServicesSummary,
                    price: controller.subtotal,
                    discountAmount: controller.discountAmount,
                    totalAmount: controller.totalUpfront,
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.secondaryContainer,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16.r,
                        color: AppColorConstants.primary,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'This sends a booking request to the salon. Your slot is confirmed only after the salon owner accepts it.',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Payment & Offers',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                const DummyDataBanner(
                  compact: true,
                  reason: 'No payment methods or promo code API available.',
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: CustomerBookingController.paymentMethods.map((method) {
                    final selected =
                        controller.selectedPaymentMethod.value == method;
                    return ChoiceChip(
                      label: Text(method),
                      selected: selected,
                      onSelected: (_) => controller.selectPaymentMethod(method),
                      selectedColor: AppColorConstants.secondaryContainer,
                      backgroundColor: AppColorConstants.surface,
                      labelStyle: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColorConstants.primary
                            : AppColorConstants.textPrimary,
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppColorConstants.primary
                            : AppColorConstants.border,
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.promoCodeController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          hintText: 'Promo code (e.g. FRIENDS15)',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 12.h,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    OutlinedButton(
                      onPressed: controller.applyPromoCode,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColorConstants.primary,
                        side: const BorderSide(color: AppColorConstants.primary),
                        minimumSize: Size(0, 44.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
                if (controller.promoFeedback.value != null) ...[
                  SizedBox(height: 8.h),
                  Text(
                    controller.promoFeedback.value!,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w600,
                      color: controller.appliedPromoCode.value.isNotEmpty
                          ? AppColorConstants.verifiedGreen
                          : AppColorConstants.error,
                    ),
                  ),
                ],
                SizedBox(height: 8.h),
                const Divider(height: 1, color: AppColorConstants.border),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: controller.useNaiyoCoins.value,
                  activeTrackColor: AppColorConstants.primary,
                  onChanged: controller.toggleUseCoins,
                  title: Text(
                    'Redeem 100 Naiyo Coins',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Save ₹5.00 instantly on this booking',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ),
                if (controller.errorMessage.value != null) ...[
                  SizedBox(height: 8.h),
                  Text(
                    controller.errorMessage.value!,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      color: AppColorConstants.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                SizedBox(height: 12.h),
                ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () async {
                          final navigator = Navigator.of(context);
                          final ok = await controller.submitBookingRequest(
                            navigateOnSuccess: false,
                          );
                          if (ok && context.mounted) {
                            navigator.pop();
                            Get.toNamed<void>(AppRoutes.customerPaymentSuccess);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: Size.fromHeight(52.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26.r),
                    ),
                    elevation: 0,
                  ),
                  child: controller.isSubmitting.value
                      ? SizedBox(
                          width: 22.r,
                          height: 22.r,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColorConstants.white,
                          ),
                        )
                      : Text(
                          'Send Booking Request · ₹${controller.totalUpfront.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: AppColorConstants.border,
          borderRadius: BorderRadius.circular(2.r),
        ),
      ),
    );
  }
}

class _SummaryInfoLine extends StatelessWidget {
  const _SummaryInfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15.r, color: AppColorConstants.primary),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFontSizes.body.sp,
              color: AppColorConstants.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
