import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/price_breakdown_card.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/service_option_card.dart';

/// Opens the Service Summary & Service Switcher modal sheet.
void showServiceSummarySheet(
  BuildContext context,
  CustomerBookingController controller,
) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColorConstants.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
          final selected = controller.selectedService.value;
          if (options == null || selected == null) {
            return const SizedBox.shrink();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SheetHandle(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Service Summary',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading,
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
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        options.studioName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppFontSizes.body,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ),
                    if (options.isVerified) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.verifiedBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 13,
                              color: AppColorConstants.verifiedGreen,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Verified',
                              style: TextStyle(
                                fontSize: AppFontSizes.caption,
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
                const SizedBox(height: 16),
                ...options.services.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ServiceOptionCard(
                      service: item,
                      isSelected: item.id == selected.id,
                      onTap: () => controller.selectService(item),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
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
              20,
              12,
              20,
              22 + MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SheetHandle(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Review & Payment',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading,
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
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColorConstants.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColorConstants.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        options.studioName,
                        style: const TextStyle(
                          fontSize: AppFontSizes.body,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _SummaryInfoLine(
                        icon: Icons.content_cut_rounded,
                        text:
                            '${service.name} · ${service.durationMinutes} min',
                      ),
                      const SizedBox(height: 4),
                      _SummaryInfoLine(
                        icon: Icons.calendar_today_outlined,
                        text: '${date.ticketLabel} · $slot',
                      ),
                      const SizedBox(height: 4),
                      _SummaryInfoLine(
                        icon: Icons.person_outline_rounded,
                        text: 'Stylist: ${barber.name}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColorConstants.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColorConstants.border),
                  ),
                  child: PriceBreakdownCard(
                    serviceName: service.name,
                    price: service.price,
                    discountAmount: controller.discountAmount,
                    totalAmount: controller.totalUpfront,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Payment & Offers',
                  style: TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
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
                        fontSize: AppFontSizes.caption,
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.promoCodeController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          hintText: 'Promo code (e.g. FRIENDS15)',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: controller.applyPromoCode,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColorConstants.primary,
                        side: const BorderSide(color: AppColorConstants.primary),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
                if (controller.promoFeedback.value != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    controller.promoFeedback.value!,
                    style: TextStyle(
                      fontSize: AppFontSizes.caption,
                      fontWeight: FontWeight.w600,
                      color: controller.appliedPromoCode.value.isNotEmpty
                          ? AppColorConstants.verifiedGreen
                          : AppColorConstants.error,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                const Divider(height: 1, color: AppColorConstants.border),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: controller.useNaiyoCoins.value,
                  activeTrackColor: AppColorConstants.primary,
                  onChanged: controller.toggleUseCoins,
                  title: const Text(
                    'Redeem 100 Naiyo Coins',
                    style: TextStyle(
                      fontSize: AppFontSizes.body,
                      fontWeight: FontWeight.w600,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  subtitle: const Text(
                    'Save \$5.00 instantly on this booking',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption,
                      color: AppColorConstants.textSecondary,
                    ),
                  ),
                ),
                if (controller.errorMessage.value != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    controller.errorMessage.value!,
                    style: const TextStyle(
                      fontSize: AppFontSizes.caption,
                      color: AppColorConstants.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () async {
                          final navigator = Navigator.of(context);
                          final ok = await controller.confirmAndPay(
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
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                    elevation: 0,
                  ),
                  child: controller.isSubmitting.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColorConstants.white,
                          ),
                        )
                      : Text(
                          'Pay \$${controller.totalUpfront.toStringAsFixed(2)} & Get QR Ticket',
                          style: const TextStyle(
                            fontSize: AppFontSizes.body,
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
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColorConstants.border,
          borderRadius: BorderRadius.circular(2),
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
        Icon(icon, size: 15, color: AppColorConstants.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: AppFontSizes.body,
              color: AppColorConstants.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
