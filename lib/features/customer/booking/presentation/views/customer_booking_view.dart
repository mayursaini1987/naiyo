import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/barber_option_card.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/booking_header_bar.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/date_time_selector.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/price_breakdown_card.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/service_option_card.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Book Now screen matching the transparent service, slot, barber, and upfront checkout flow.
class CustomerBookingView extends GetView<CustomerBookingController> {
  const CustomerBookingView({super.key});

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
                controller.errorMessage.value ?? 'Unable to load booking options.',
              ),
            );
          }

          return Column(
            children: [
              BookingHeaderBar(
                studioName: options.studioName,
                isVerified: options.isVerified,
                onBack: Get.back,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                  children: [
                    const _SectionTitle('1. Choose Service'),
                    const SizedBox(height: 12),
                    ...options.services.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ServiceOptionCard(
                          service: item,
                          isSelected: item.id == service.id,
                          onTap: () => controller.selectService(item),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const _SectionTitle('2. Select Date & Time'),
                    const SizedBox(height: 12),
                    DateTimeSelector(
                      dates: options.dates,
                      selectedDate: controller.selectedDate.value,
                      timeSlots: options.timeSlots,
                      selectedTimeSlot: controller.selectedTimeSlot.value,
                      onSelectDate: controller.selectDate,
                      onSelectTimeSlot: controller.selectTimeSlot,
                    ),
                    const SizedBox(height: 22),
                    const _SectionTitle('3. Choose Barber'),
                    const SizedBox(height: 12),
                    Row(
                      children: options.barbers.asMap().entries.map((entry) {
                        final index = entry.key;
                        final barber = entry.value;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: index == options.barbers.length - 1
                                  ? 0
                                  : 12,
                            ),
                            child: BarberOptionCard(
                              barber: barber,
                              isSelected:
                                  barber.id == controller.selectedBarber.value?.id,
                              onTap: () => controller.selectBarber(barber),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    PriceBreakdownCard(
                      serviceName: service.name,
                      price: service.price,
                      discountAmount: controller.discountAmount,
                      totalAmount: controller.totalUpfront,
                    ),
                    const SizedBox(height: 20),
                    const _SectionTitle('4. Payment & Offers'),
                    const SizedBox(height: 12),
                    _PaymentAndOffersCard(controller: controller),
                  ],
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: AppColorConstants.cardSurface,
                  border: Border(
                    top: BorderSide(color: AppColorConstants.border, width: 1),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(
                  18,
                  14,
                  18,
                  14 + MediaQuery.of(context).padding.bottom,
                ),
                child: ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : controller.confirmAndPay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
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
                            fontSize: AppFontSizes.bodyLarge,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: AppFontSizes.titleLarge,
        fontWeight: FontWeight.w700,
        color: AppColorConstants.textPrimary,
      ),
    );
  }
}

class _PaymentAndOffersCard extends StatelessWidget {
  const _PaymentAndOffersCard({required this.controller});

  final CustomerBookingController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Payment Method',
            style: TextStyle(
              fontSize: AppFontSizes.label,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: CustomerBookingController.paymentMethods.map((method) {
              final selected = controller.selectedPaymentMethod.value == method;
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
          const SizedBox(height: 16),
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
          const SizedBox(height: 10),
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
        ],
      ),
      ),
    );
  }
}
