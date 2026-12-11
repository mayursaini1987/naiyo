import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/customer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/bookings_top_bar.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/bookings_underline_tabs.dart';
import 'package:naiyo/features/customer/booking/presentation/views/widgets/customer_booking_card.dart';

/// Customer Bookings tab displaying Upcoming, Completed, and Cancelled reservations.
class CustomerBookingsView extends GetView<CustomerBookingsController> {
  const CustomerBookingsView({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.white,
      body: SafeArea(
        child: Obx(() {
          final items = controller.filteredBookings;
          final currentTab = controller.selectedTab.value;

          return Column(
            children: [
              BookingsTopBar(
                onBack: onBack ?? Get.back<void>,
                isSearching: controller.isSearching.value,
                onToggleSearch: controller.toggleSearch,
                searchController: controller.searchController,
                onSearchChanged: controller.onSearchChanged,
                onClearSearch: controller.clearSearch,
              ),
              BookingsUnderlineTabs(
                selectedTab: currentTab,
                onSelect: controller.selectTab,
              ),
              Expanded(
                child: controller.isLoading.value && controller.bookings.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColorConstants.primary,
                        ),
                      )
                    : items.isEmpty
                    ? _EmptyBookingsState(
                        tab: currentTab,
                        hasSearchQuery:
                            controller.searchQuery.value.trim().isNotEmpty,
                        onBookNow: () => Get.toNamed(AppRoutes.customerBooking),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final booking = items[index];
                          return GestureDetector(
                            onTap: () => _openBookingDetailSheet(context, booking),
                            child: CustomerBookingCard(
                              booking: booking,
                              onToggleRemindMe: (val) =>
                                  controller.toggleRemindMe(booking, val),
                              onCancel: () =>
                                  _confirmCancelBooking(context, booking),
                              onViewReceipt: () => Get.toNamed(
                                AppRoutes.customerBookingTicket,
                                arguments: booking.toTicket(),
                              ),
                              onRebook: () => Get.toNamed(
                                AppRoutes.customerBooking,
                                arguments: {
                                  'studioId': booking.studioId,
                                  'studioName': booking.studioName,
                                  'serviceName': booking.serviceName,
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _confirmCancelBooking(
    BuildContext context,
    CustomerBookingItem booking,
  ) async {
    final shouldCancel = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Cancel Booking?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to cancel your appointment at ${booking.studioName} (${booking.serviceId})?',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: AppFontSizes.label,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColorConstants.textPrimary,
                        side: const BorderSide(color: AppColorConstants.border),
                        shape: const StadiumBorder(),
                        minimumSize: const Size.fromHeight(46),
                      ),
                      child: const Text('Keep Booking'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                        minimumSize: const Size.fromHeight(46),
                      ),
                      child: const Text('Yes, Cancel'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (shouldCancel == true) {
      final ok = await controller.cancelBooking(booking);
      if (ok && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Booking ${booking.serviceId} moved to Cancelled',
              ),
            ),
          );
      }
    }
  }

  void _openBookingDetailSheet(
    BuildContext context,
    CustomerBookingItem booking,
  ) {
    final isUpcoming = booking.status == CustomerBookingStatus.upcoming;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                booking.studioName,
                style: const TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${booking.serviceName} · ${booking.barberName}',
                style: const TextStyle(
                  fontSize: AppFontSizes.body,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColorConstants.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _DetailRow(label: 'Booking ID', value: booking.serviceId),
                    const SizedBox(height: 6),
                    _DetailRow(label: 'Date & Time', value: booking.dateTimeLabel),
                    const SizedBox(height: 6),
                    _DetailRow(
                      label: 'Total Paid',
                      value: '\$${booking.totalAmount.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (isUpcoming) ...[
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    Get.toNamed<void>(
                      AppRoutes.customerServiceSession,
                      arguments: booking.toTicket(),
                    );
                  },
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: const Text('Open Chair Sync Pass'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _openRescheduleSheet(context, booking);
                  },
                  icon: const Icon(Icons.schedule_rounded, size: 18),
                  label: const Text('Reschedule Appointment'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                    side: const BorderSide(color: AppColorConstants.primary),
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(46),
                  ),
                ),
              ] else
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    Get.toNamed<void>(
                      AppRoutes.customerBookingTicket,
                      arguments: booking.toTicket(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(46),
                  ),
                  child: const Text('View E-Receipt'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openRescheduleSheet(
    BuildContext context,
    CustomerBookingItem booking,
  ) {
    const dates = ['Tomorrow', 'Sat, Dec 6', 'Sun, Dec 7'];
    const slots = ['11:00 AM', '2:30 PM', '4:30 PM', '6:00 PM'];
    var selectedDate = dates.first;
    var selectedSlot = slots.first;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Reschedule Appointment',
                  style: TextStyle(
                    fontSize: AppFontSizes.titleLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: dates.map((d) {
                    final active = d == selectedDate;
                    return ChoiceChip(
                      label: Text(d),
                      selected: active,
                      onSelected: (_) => setModalState(() => selectedDate = d),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slots.map((s) {
                    final active = s == selectedSlot;
                    return ChoiceChip(
                      label: Text(s),
                      selected: active,
                      onSelected: (_) => setModalState(() => selectedSlot = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () async {
                    final ok = await controller.rescheduleBooking(
                      item: booking,
                      dateLabel: selectedDate,
                      timeSlot: selectedSlot,
                    );
                    if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                    if (ok && context.mounted) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Rescheduled to $selectedDate - $selectedSlot',
                            ),
                          ),
                        );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Confirm New Slot'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: AppFontSizes.label,
            color: AppColorConstants.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: AppFontSizes.label,
            fontWeight: FontWeight.w700,
            color: AppColorConstants.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _EmptyBookingsState extends StatelessWidget {
  const _EmptyBookingsState({
    required this.tab,
    required this.hasSearchQuery,
    required this.onBookNow,
  });

  final CustomerBookingStatus tab;
  final bool hasSearchQuery;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    final message = hasSearchQuery
        ? 'No bookings match your search.'
        : switch (tab) {
            CustomerBookingStatus.upcoming => 'No upcoming bookings yet.',
            CustomerBookingStatus.completed => 'No completed bookings yet.',
            CustomerBookingStatus.cancelled => 'No cancelled bookings.',
          };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: AppColorConstants.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_today_outlined,
                color: AppColorConstants.primary,
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppFontSizes.bodyLarge,
                fontWeight: FontWeight.w600,
                color: AppColorConstants.textPrimary,
              ),
            ),
            if (!hasSearchQuery && tab == CustomerBookingStatus.upcoming) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onBookNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  elevation: 0,
                  shape: const StadiumBorder(),
                  minimumSize: const Size(180, 44),
                ),
                child: const Text('Book Appointment'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
