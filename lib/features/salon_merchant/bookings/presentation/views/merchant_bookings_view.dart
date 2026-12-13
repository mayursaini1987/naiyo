import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/bookings_segmented_tabs.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/history_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/live_chair_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/qr_scan_dialog.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/upcoming_booking_card.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Merchant Bookings tab with Upcoming (Live + Arriving Next), History, and Cancelled tabs.
class MerchantBookingsView extends StatefulWidget {
  const MerchantBookingsView({super.key});

  @override
  State<MerchantBookingsView> createState() => _MerchantBookingsViewState();
}

class _MerchantBookingsViewState extends State<MerchantBookingsView> {
  late final MerchantBookingsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<MerchantBookingsController>();
    _controller.startTicker();
  }

  @override
  void dispose() {
    _controller.stopTicker();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      body: SafeArea(
        child: Obx(() {
          if (_controller.isLoading.value && _controller.bookings.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColorConstants.primary),
            );
          }

          if (_controller.bookings.isEmpty &&
              _controller.errorMessage.value != null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _controller.errorMessage.value!,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12.h),
                    ElevatedButton(
                      onPressed: _controller.loadBookings,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bookings',
                          style: TextStyle(
                            fontSize: AppFontSizes.heading.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Scan client QR to sync chair timer',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  IconButton(
                    tooltip: 'Add Walk-In',
                    onPressed: () => _openWalkInSheet(context),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tightFor(
                      width: 38.r,
                      height: 38.r,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColorConstants.cardSurface,
                      side: const BorderSide(color: AppColorConstants.border),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 18.r,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  ElevatedButton.icon(
                    onPressed: () => _handleQuickScan(context),
                    icon: Icon(Icons.qr_code_scanner_rounded, size: 16.r),
                    label: const Text('Quick Scan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorConstants.primary,
                      foregroundColor: AppColorConstants.white,
                      minimumSize: Size(0, 40.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      textStyle: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              BookingsSegmentedTabs(
                selectedTab: _controller.selectedTab.value,
                upcomingCount: _controller.upcomingTotalCount,
                onSelect: _controller.selectTab,
              ),
              SizedBox(height: 18.h),
              ..._buildTabBody(context),
            ],
          );
        }),
      ),
    );
  }

  List<Widget> _buildTabBody(BuildContext context) {
    switch (_controller.selectedTab.value) {
      case MerchantBookingsTab.upcoming:
        final live = _controller.liveBookings;
        final arriving = _controller.upcomingArrivals;
        if (live.isEmpty && arriving.isEmpty) {
          return [const _EmptyBookingsCard('No upcoming bookings right now.')];
        }
        return [
          ...live.map(
            (booking) => Padding(
              padding: EdgeInsets.only(bottom: 18.h),
              child: LiveChairBookingCard(
                booking: booking,
                onScanToEnd: () => _openScanSheet(
                  context,
                  booking: booking,
                  isEndingSession: true,
                ),
              ),
            ),
          ),
          if (arriving.isNotEmpty) ...[
            Text(
              'Arriving Next',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            ...arriving.asMap().entries.map(
              (entry) => Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: UpcomingBookingCard(
                  booking: entry.value,
                  isPrimaryCta: entry.key == 0,
                  onScanChairQr: () => _openScanSheet(
                    context,
                    booking: entry.value,
                    isEndingSession: false,
                  ),
                  onCancel: () => _confirmCancelBooking(context, entry.value),
                ),
              ),
            ),
          ],
        ];

      case MerchantBookingsTab.history:
        final history = _controller.historyBookings;
        if (history.isEmpty) {
          return [const _EmptyBookingsCard('No completed bookings yet.')];
        }
        return history
            .map(
              (booking) => Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: HistoryBookingCard(
                  booking: booking,
                  onEdit: () => _openEditHistorySheet(context, booking),
                ),
              ),
            )
            .toList();

      case MerchantBookingsTab.cancelled:
        final cancelled = _controller.cancelledBookings;
        if (cancelled.isEmpty) {
          return [const _EmptyBookingsCard('No cancelled bookings.')];
        }
        return cancelled
            .map(
              (booking) => Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: HistoryBookingCard(booking: booking),
              ),
            )
            .toList();
    }
  }

  void _handleQuickScan(BuildContext context) {
    final arriving = _controller.upcomingArrivals;
    if (arriving.isNotEmpty) {
      _openScanSheet(context, booking: arriving.first, isEndingSession: false);
      return;
    }
    final live = _controller.liveBookings;
    if (live.isNotEmpty) {
      _openScanSheet(context, booking: live.first, isEndingSession: true);
    }
  }

  void _openScanSheet(
    BuildContext context, {
    required MerchantBooking booking,
    required bool isEndingSession,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => QrScanSheet(
        booking: booking,
        isEndingSession: isEndingSession,
        onConfirmScan: (scannedCode) async {
          final targetId =
              scannedCode.isEmpty || scannedCode == booking.bookingCode
              ? booking.id
              : scannedCode;
          final ok = isEndingSession
              ? await _controller.endSessionByQr(targetId)
              : await _controller.startSessionByQr(targetId);
          if (!context.mounted) return;
          if (ok) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    isEndingSession
                        ? '${booking.customerName} session completed'
                        : '${booking.customerName} timer started',
                  ),
                ),
              );
          } else {
            final message =
                _controller.errorMessage.value ?? 'Unable to update session.';
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          }
        },
      ),
    );
  }

  void _openEditHistorySheet(BuildContext context, MerchantBooking booking) {
    final serviceCtrl = TextEditingController(text: booking.serviceName);
    final barberCtrl = TextEditingController(text: booking.barberName);
    final priceCtrl = TextEditingController(
      text: booking.price.toStringAsFixed(0),
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24.w,
            24.h,
            24.w,
            24.h + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit ${booking.bookingCode}',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: serviceCtrl,
                decoration: const InputDecoration(labelText: 'Service'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: barberCtrl,
                decoration: const InputDecoration(labelText: 'Barber'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (\$)'),
              ),
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed: () async {
                  final parsed =
                      double.tryParse(priceCtrl.text.trim()) ?? booking.price;
                  final ok = await _controller.updateHistoryBooking(
                    bookingId: booking.id,
                    serviceName: serviceCtrl.text,
                    barberName: barberCtrl.text,
                    price: parsed,
                  );
                  if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                  if (!ok && context.mounted) {
                    final message =
                        _controller.errorMessage.value ??
                        'Unable to update booking.';
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(message)));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                ),
                child: const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      serviceCtrl.dispose();
      barberCtrl.dispose();
      priceCtrl.dispose();
    });
  }

  void _openWalkInSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final serviceCtrl = TextEditingController(text: 'Atelier Cut & Beard');
    final barberCtrl = TextEditingController(text: 'Julien M.');
    final priceCtrl = TextEditingController(text: '48');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24.w,
            24.h,
            24.w,
            24.h + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add Walk-In Client',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Client Name'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: serviceCtrl,
                decoration: const InputDecoration(labelText: 'Service'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: barberCtrl,
                decoration: const InputDecoration(labelText: 'Assigned Barber'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (\$)'),
              ),
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed: () async {
                  final ok = await _controller.createWalkInBooking(
                    customerName: nameCtrl.text,
                    serviceName: serviceCtrl.text,
                    barberName: barberCtrl.text,
                    price: double.tryParse(priceCtrl.text.trim()) ?? 48,
                  );
                  if (!sheetCtx.mounted) return;
                  Navigator.of(sheetCtx).pop();
                  if (!ok && context.mounted) {
                    final message =
                        _controller.errorMessage.value ??
                        'Unable to add walk-in booking.';
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(message)));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: const Text('Add to Upcoming'),
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      nameCtrl.dispose();
      serviceCtrl.dispose();
      barberCtrl.dispose();
      priceCtrl.dispose();
    });
  }

  Future<void> _confirmCancelBooking(
    BuildContext context,
    MerchantBooking booking,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Cancel Appointment?'),
        content: Text(
          'Cancel ${booking.customerName} (${booking.bookingCode})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final ok = await _controller.cancelBooking(bookingId: booking.id);
      if (!ok && context.mounted) {
        final message =
            _controller.errorMessage.value ?? 'Unable to cancel booking.';
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }
}

class _EmptyBookingsCard extends StatelessWidget {
  const _EmptyBookingsCard(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppFontSizes.body.sp,
          color: AppColorConstants.textSecondary,
        ),
      ),
    );
  }
}
