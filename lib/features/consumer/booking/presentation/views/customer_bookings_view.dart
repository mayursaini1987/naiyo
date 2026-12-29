import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/core/widgets/dummy_data_banner.dart';
import 'package:naiyo/features/consumer/booking/data/models/customer_booking_item.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_bookings_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/bookings_top_bar.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/bookings_underline_tabs.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/customer_booking_card.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/price_breakdown_card.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/studio_directions_sheet.dart';

/// Consumer Bookings tab displaying Upcoming, Completed, and Cancelled reservations.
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
                    : controller.errorMessage.value != null &&
                          controller.bookings.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.r),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                controller.errorMessage.value!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: AppFontSizes.body.sp,
                                  color: AppColorConstants.textSecondary,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              ElevatedButton(
                                onPressed: controller.loadBookings,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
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
                        padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 24.h),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => SizedBox(height: 16.h),
                        itemBuilder: (context, index) {
                          final booking = items[index];
                          return GestureDetector(
                            onTap: () => _openBookingDetailSheet(context, booking),
                            child: CustomerBookingCard(
                              booking: booking,
                              onToggleRemindMe: (val) async {
                                await controller.toggleRemindMe(booking, val);
                                final err = controller.errorMessage.value;
                                if (err != null && context.mounted) {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(content: Text(err)),
                                    );
                                }
                              },
                              onCancel: () =>
                                  _confirmCancelBooking(context, booking),
                              onAcceptProposal: () => _handleProposalResponse(
                                context,
                                booking,
                                accept: true,
                              ),
                              onDeclineProposal: () => _handleProposalResponse(
                                context,
                                booking,
                                accept: false,
                              ),
                              onViewReceipt: () => Get.toNamed(
                                AppRoutes.customerBookingTicket,
                                arguments: booking.toTicket(),
                              ),
                              onPayNow: () =>
                                  _openPaymentSheet(context, booking),
                              onDirections: () => showStudioDirectionsSheet(
                                context,
                                studioName: booking.studioName,
                                address: booking.address,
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(22.w, 20.h, 22.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Cancel Booking?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Are you sure you want to cancel your appointment at ${booking.studioName} (${booking.serviceId})?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColorConstants.textPrimary,
                        side: const BorderSide(color: AppColorConstants.border),
                        shape: const StadiumBorder(),
                        minimumSize: Size.fromHeight(46.h),
                      ),
                      child: const Text('Keep Booking'),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                        minimumSize: Size.fromHeight(46.h),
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
      if (!context.mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Booking ${booking.serviceId} moved to Cancelled',
              ),
            ),
          );
      } else if (controller.errorMessage.value != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(controller.errorMessage.value!)),
          );
      }
    }
  }

  Future<void> _handleProposalResponse(
    BuildContext context,
    CustomerBookingItem booking, {
    required bool accept,
  }) async {
    final ok = await controller.respondToTimeProposal(
      item: booking,
      accept: accept,
    );
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              accept
                  ? 'New timing accepted! Booking ${booking.serviceId} is confirmed — please complete payment.'
                  : 'Proposed time declined. Request moved to Cancelled.',
            ),
          ),
        );
    } else if (controller.errorMessage.value != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(controller.errorMessage.value!)),
        );
    }
  }

  void _openBookingDetailSheet(
    BuildContext context,
    CustomerBookingItem booking,
  ) {
    final isUpcoming = booking.status == CustomerBookingStatus.upcoming;
    final isPending = booking.status == CustomerBookingStatus.pending;
    final isTimeProposed = booking.status == CustomerBookingStatus.timeProposed;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22.w, 20.h, 22.w, 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                booking.studioName,
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${booking.serviceName} · ${booking.barberName}',
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              SizedBox(height: 14.h),
              Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColorConstants.surface,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  children: [
                    _DetailRow(label: 'Booking ID', value: booking.serviceId),
                    SizedBox(height: 6.h),
                    _DetailRow(
                      label: 'Service',
                      value: booking.serviceCategory != null &&
                              booking.serviceCategory!.trim().isNotEmpty &&
                              booking.serviceCategory!.trim().toLowerCase() !=
                                  booking.serviceName.trim().toLowerCase()
                          ? '${booking.serviceName} (${booking.serviceCategory!.trim()})'
                          : booking.serviceName,
                    ),
                    SizedBox(height: 6.h),
                    _DetailRow(label: 'Date & Time', value: booking.dateTimeLabel),
                    SizedBox(height: 6.h),
                    _DetailRow(
                      label: booking.needsPayment
                          ? 'Amount Due'
                          : (isPending || isTimeProposed
                              ? 'Estimated Total'
                              : 'Total Paid'),
                      value: '₹${booking.totalAmount.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ),
              if (isTimeProposed && booking.hasProposedTime) ...[
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.secondaryContainer,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Salon offered a new time: ${booking.proposedTimeLabel}',
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.primary,
                        ),
                      ),
                      if (booking.merchantNote != null &&
                          booking.merchantNote!.trim().isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Text(
                          booking.merchantNote!,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ] else if (isPending) ...[
                SizedBox(height: 12.h),
                Text(
                  'Your booking request is awaiting salon owner approval.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ],
              SizedBox(height: 16.h),
              if (isTimeProposed) ...[
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _handleProposalResponse(context, booking, accept: true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(46.h),
                  ),
                  child: const Text('Accept New Time'),
                ),
                SizedBox(height: 10.h),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _handleProposalResponse(context, booking, accept: false);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.error,
                    side: const BorderSide(color: AppColorConstants.error),
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(46.h),
                  ),
                  child: const Text('Decline New Time'),
                ),
              ] else if (isPending) ...[
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _confirmCancelBooking(context, booking);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                    side: const BorderSide(color: AppColorConstants.primary),
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(46.h),
                  ),
                  child: const Text('Cancel Request'),
                ),
              ] else if (booking.needsPayment) ...[
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _openPaymentSheet(context, booking);
                  },
                  icon: Icon(Icons.payments_outlined, size: 18.r),
                  label: Text(
                    'Pay Now · ₹${booking.totalAmount.toStringAsFixed(2)}',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(46.h),
                  ),
                ),
                SizedBox(height: 10.h),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _confirmCancelBooking(context, booking);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                    side: const BorderSide(color: AppColorConstants.primary),
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(46.h),
                  ),
                  child: const Text('Cancel Booking'),
                ),
              ] else if (isUpcoming) ...[
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    Get.toNamed<void>(
                      AppRoutes.customerServiceSession,
                      arguments: booking.toTicket(),
                    );
                  },
                  icon: Icon(Icons.qr_code_2_rounded, size: 18.r),
                  label: const Text('Open Chair Sync Pass'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(46.h),
                  ),
                ),
                SizedBox(height: 10.h),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(sheetCtx).pop();
                    _openRescheduleSheet(context, booking);
                  },
                  icon: Icon(Icons.schedule_rounded, size: 18.r),
                  label: const Text('Reschedule Appointment'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                    side: const BorderSide(color: AppColorConstants.primary),
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(46.h),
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
                    minimumSize: Size.fromHeight(46.h),
                  ),
                  child: const Text('View E-Receipt'),
                ),
              SizedBox(height: 10.h),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  showStudioDirectionsSheet(
                    context,
                    studioName: booking.studioName,
                    address: booking.address,
                  );
                },
                icon: Icon(Icons.directions_outlined, size: 18.r),
                label: const Text('Directions'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColorConstants.primary,
                  side: const BorderSide(color: AppColorConstants.primary),
                  shape: const StadiumBorder(),
                  minimumSize: Size.fromHeight(46.h),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPaymentSheet(
    BuildContext context,
    CustomerBookingItem booking,
  ) {
    var selectedMethod = CustomerBookingController.paymentMethods.first;
    var isProcessing = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20.w,
              14.h,
              20.w,
              24.h + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColorConstants.border,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Complete Payment',
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      tooltip: 'Close',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  '${booking.studioName} · ${booking.dateTimeLabel}',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    color: AppColorConstants.textSecondary,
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
                    serviceName: booking.serviceName,
                    price: booking.totalAmount,
                    totalAmount: booking.totalAmount,
                    totalLabel: 'Total Due',
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Select Payment Method',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                const DummyDataBanner(
                  compact: true,
                  reason: 'No payment gateway API available.',
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: CustomerBookingController.paymentMethods.map((method) {
                    final selected = selectedMethod == method;
                    return ChoiceChip(
                      label: Text(method),
                      selected: selected,
                      onSelected: (_) =>
                          setModalState(() => selectedMethod = method),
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
                SizedBox(height: 18.h),
                ElevatedButton(
                  onPressed: isProcessing
                      ? null
                      : () async {
                          setModalState(() => isProcessing = true);
                          final ok = await controller.payForBooking(
                            item: booking,
                            paymentMethod: selectedMethod,
                          );
                          if (sheetCtx.mounted) {
                            Navigator.of(sheetCtx).pop();
                          }
                          if (!context.mounted) return;
                          if (ok) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Payment completed for ${booking.serviceId} via $selectedMethod!',
                                  ),
                                ),
                              );
                          } else if (controller.errorMessage.value != null) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(controller.errorMessage.value!),
                                ),
                              );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: Size.fromHeight(52.h),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: isProcessing
                      ? SizedBox(
                          width: 22.r,
                          height: 22.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2.r,
                            color: AppColorConstants.white,
                          ),
                        )
                      : Text(
                          'Confirm & Pay · ₹${booking.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: AppFontSizes.body.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ],
            ),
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(22.w, 20.h, 22.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Reschedule Appointment',
                  style: TextStyle(
                    fontSize: AppFontSizes.heading.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                SizedBox(height: 12.h),
                Wrap(
                  spacing: 8.w,
                  children: dates.map((d) {
                    final active = d == selectedDate;
                    return ChoiceChip(
                      label: Text(d),
                      selected: active,
                      onSelected: (_) => setModalState(() => selectedDate = d),
                    );
                  }).toList(),
                ),
                SizedBox(height: 12.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: slots.map((s) {
                    final active = s == selectedSlot;
                    return ChoiceChip(
                      label: Text(s),
                      selected: active,
                      onSelected: (_) => setModalState(() => selectedSlot = s),
                    );
                  }).toList(),
                ),
                SizedBox(height: 18.h),
                ElevatedButton(
                  onPressed: () async {
                    final ok = await controller.rescheduleBooking(
                      item: booking,
                      dateLabel: selectedDate,
                      timeSlot: selectedSlot,
                    );
                    if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                    if (!context.mounted) return;
                    if (ok) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Rescheduled to $selectedDate - $selectedSlot',
                            ),
                          ),
                        );
                    } else if (controller.errorMessage.value != null) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(controller.errorMessage.value!),
                          ),
                        );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    shape: const StadiumBorder(),
                    minimumSize: Size.fromHeight(48.h),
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
          style: TextStyle(
            fontSize: AppFontSizes.body.sp,
            color: AppColorConstants.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: AppFontSizes.body.sp,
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
            CustomerBookingStatus.pending ||
            CustomerBookingStatus.timeProposed ||
            CustomerBookingStatus.upcoming => 'No upcoming bookings yet.',
            CustomerBookingStatus.completed => 'No completed bookings yet.',
            CustomerBookingStatus.cancelled ||
            CustomerBookingStatus.noShow => 'No cancelled bookings.',
          };

    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60.r,
              height: 60.r,
              decoration: const BoxDecoration(
                color: AppColorConstants.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.calendar_today_outlined,
                color: AppColorConstants.primary,
                size: 26.r,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                fontWeight: FontWeight.w600,
                color: AppColorConstants.textPrimary,
              ),
            ),
            if (!hasSearchQuery && tab == CustomerBookingStatus.upcoming) ...[
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: onBookNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  elevation: 0,
                  shape: const StadiumBorder(),
                  minimumSize: Size(180.w, 44.h),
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
