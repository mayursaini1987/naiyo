import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/services/booking_request_popup_coordinator.dart';
import 'package:naiyo/core/utils/arrival_date_time_utils.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/utils/stylist_assignment_validator.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/booking_request_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/bookings_segmented_tabs.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/history_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/live_chair_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/qr_scan_dialog.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/upcoming_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/walk_in_booking_sheet.dart';
import 'package:naiyo/features/salon_merchant/staff_services/data/models/merchant_staff_member.dart';
import 'package:naiyo/features/shared/bookings/data/models/booking_request.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<BookingRequestPopupCoordinator>()) {
        Get.find<BookingRequestPopupCoordinator>().flushDeferredEvent();
      }
    });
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
              child: CircularProgressIndicator(
                color: AppColorConstants.primary,
              ),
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

          return RefreshIndicator(
            color: AppColorConstants.primary,
            onRefresh: _controller.loadBookings,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 28.h),
              children: [
              Column(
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
              SizedBox(height: 14.h),
              Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: 'Add Walk-In',
                      child: OutlinedButton.icon(
                        onPressed: () => _openWalkInSheet(context),
                        icon: Icon(Icons.person_add_alt_1_rounded, size: 18.r),
                        label: const Text('Add Walk-In'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColorConstants.cardSurface,
                          foregroundColor: AppColorConstants.textPrimary,
                          side: const BorderSide(
                            color: AppColorConstants.border,
                          ),
                          minimumSize: Size(0, 42.h),
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 10.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                          textStyle: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _handleQuickScan(context),
                      icon: Icon(Icons.qr_code_scanner_rounded, size: 18.r),
                      label: const Text('Quick Scan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorConstants.primary,
                        foregroundColor: AppColorConstants.white,
                        minimumSize: Size(0, 42.h),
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
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              BookingsSegmentedTabs(
                selectedTab: _controller.selectedTab.value,
                upcomingCount: _controller.upcomingTotalCount,
                requestsCount: _controller.pendingRequestsCount,
                onSelect: _controller.selectTab,
              ),
              SizedBox(height: 18.h),
              ..._buildTabBody(context),
            ],
            ),
          );
        }),
      ),
    );
  }

  List<Widget> _buildTabBody(BuildContext context) {
    switch (_controller.selectedTab.value) {
      case MerchantBookingsTab.requests:
        final requests = _controller.pendingRequests;
        if (requests.isEmpty) {
          return [const _EmptyBookingsCard('No pending booking requests.')];
        }
        return requests
            .map(
              (booking) => Padding(
                padding: EdgeInsets.only(bottom: 14.h),
                child: BookingRequestCard(
                  booking: booking,
                  onAccept: () => _handleAcceptRequest(booking),
                  onReject: () => _handleRejectRequest(booking),
                  onProposeNewTime: () =>
                      _openProposeNewTimeSheet(context, booking),
                ),
              ),
            )
            .toList();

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
                  onNoShow: () => _confirmNoShowBooking(context, entry.value),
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

  Future<void> _handleAcceptRequest(MerchantBooking booking) async {
    if (isAnyStylistSelection(booking.barberName)) {
      _openAssignStylistSheet(context, booking);
      return;
    }
    final ok = await _controller.acceptBooking(booking.id);
    if (!mounted) return;
    if (ok) {
      AppToast.success(
        '${booking.customerName}\'s booking accepted and added to Upcoming.',
      );
    } else {
      AppToast.error(
        _controller.errorMessage.value ?? 'Unable to accept booking request.',
      );
    }
  }

  void _openAssignStylistSheet(BuildContext context, MerchantBooking booking) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _AssignStylistSheet(
        booking: booking,
        loadStaff: _controller.loadStaff,
        loadBookings: _controller.fetchLatestBookings,
        onAssignAndAccept: (staff) => _controller.acceptBooking(
          booking.id,
          barberId: staff.id,
          barberName: staff.name,
        ),
        getErrorMessage: () => _controller.errorMessage.value,
      ),
    );
  }

  Future<void> _handleRejectRequest(MerchantBooking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Reject Booking Request?'),
        content: Text(
          'Reject ${booking.customerName} (${booking.bookingCode})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Reject Request'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await _controller.rejectBooking(bookingId: booking.id);
    if (!mounted) return;
    if (ok) {
      AppToast.success('Booking request rejected.');
    } else {
      AppToast.error(
        _controller.errorMessage.value ?? 'Unable to reject booking request.',
      );
    }
  }

  void _openProposeNewTimeSheet(BuildContext context, MerchantBooking booking) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _ProposeNewTimeSheet(
        booking: booking,
        onSubmit: ({
          required String dateLabel,
          required String timeSlot,
          required String note,
        }) => _controller.proposeNewTime(
          bookingId: booking.id,
          dateLabel: dateLabel,
          timeSlot: timeSlot,
          note: note,
        ),
        getErrorMessage: () => _controller.errorMessage.value,
      ),
    );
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
            AppToast.success(
              isEndingSession
                  ? '${booking.customerName} session completed.'
                  : '${booking.customerName} timer started.',
            );
          } else {
            final message =
                _controller.errorMessage.value ?? 'Unable to update session.';
            AppToast.error(message);
          }
        },
      ),
    );
  }

  void _openEditHistorySheet(BuildContext context, MerchantBooking booking) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _EditHistoryBookingSheet(
        booking: booking,
        onSave:
            ({
              required String serviceName,
              required String barberName,
              required double price,
            }) => _controller.updateHistoryBooking(
              bookingId: booking.id,
              serviceName: serviceName,
              barberName: barberName,
              price: price,
            ),
        getErrorMessage: () => _controller.errorMessage.value,
      ),
    );
  }

  void _openWalkInSheet(BuildContext context) {
    showWalkInBookingSheet(context, _controller);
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
      if (context.mounted && ok) {
        AppToast.success('Booking cancelled.');
      } else if (context.mounted) {
        final message =
            _controller.errorMessage.value ?? 'Unable to cancel booking.';
        AppToast.error(message);
      }
    }
  }

  Future<void> _confirmNoShowBooking(
    BuildContext context,
    MerchantBooking booking,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Mark as No-Show?'),
        content: Text(
          'No Chair Pass QR code was scanned for ${booking.customerName} (${booking.bookingCode}). Mark this appointment as a No-Show?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColorConstants.error,
            ),
            child: const Text('Mark No-Show'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final ok = await _controller.markNoShow(bookingId: booking.id);
      if (context.mounted && ok) {
        AppToast.success('${booking.customerName} marked as No-Show.');
      } else if (context.mounted) {
        final message =
            _controller.errorMessage.value ??
            'Unable to mark booking as no-show.';
        AppToast.error(message);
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
        border: Border.all(color: AppColorConstants.border),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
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

Future<void> _submitBookingSheet({
  required NavigatorState navigator,
  required bool Function() isMounted,
  required Future<bool> Function() onSave,
  required String? Function() getErrorMessage,
  required String fallbackError,
  required String successMessage,
}) async {
  final ok = await onSave();
  if (isMounted()) {
    navigator.pop();
  }
  if (ok) {
    AppToast.success(successMessage);
  } else {
    AppToast.error(getErrorMessage() ?? fallbackError);
  }
}

class _EditHistoryBookingSheet extends StatefulWidget {
  const _EditHistoryBookingSheet({
    required this.booking,
    required this.onSave,
    required this.getErrorMessage,
  });

  final MerchantBooking booking;
  final Future<bool> Function({
    required String serviceName,
    required String barberName,
    required double price,
  })
  onSave;
  final String? Function() getErrorMessage;

  @override
  State<_EditHistoryBookingSheet> createState() =>
      _EditHistoryBookingSheetState();
}

class _EditHistoryBookingSheetState extends State<_EditHistoryBookingSheet> {
  late final TextEditingController _serviceCtrl;
  late final TextEditingController _barberCtrl;
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _serviceCtrl = TextEditingController(text: widget.booking.serviceName);
    _barberCtrl = TextEditingController(text: widget.booking.barberName);
    _priceCtrl = TextEditingController(
      text: widget.booking.price.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _serviceCtrl.dispose();
    _barberCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24.w,
          24.h,
          24.w,
          24.h + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Edit ${widget.booking.bookingCode}',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: _serviceCtrl,
              decoration: const InputDecoration(labelText: 'Service'),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _barberCtrl,
              decoration: const InputDecoration(labelText: 'Barber'),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price (₹)'),
            ),
            SizedBox(height: 18.h),
            ElevatedButton(
              onPressed: () {
                final navigator = Navigator.of(context);
                final parsed =
                    double.tryParse(_priceCtrl.text.trim()) ??
                    widget.booking.price;
                _submitBookingSheet(
                  navigator: navigator,
                  isMounted: () => mounted,
                  onSave: () => widget.onSave(
                    serviceName: _serviceCtrl.text,
                    barberName: _barberCtrl.text,
                    price: parsed,
                  ),
                  getErrorMessage: widget.getErrorMessage,
                  fallbackError: 'Unable to update booking.',
                  successMessage: 'Booking details updated.',
                );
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
    );
  }
}

class _ProposeNewTimeSheet extends StatefulWidget {
  const _ProposeNewTimeSheet({
    required this.booking,
    required this.onSubmit,
    required this.getErrorMessage,
  });

  final MerchantBooking booking;
  final Future<bool> Function({
    required String dateLabel,
    required String timeSlot,
    required String note,
  })
  onSubmit;
  final String? Function() getErrorMessage;

  @override
  State<_ProposeNewTimeSheet> createState() => _ProposeNewTimeSheetState();
}

class _ProposeNewTimeSheetState extends State<_ProposeNewTimeSheet> {
  late final TextEditingController _dateCtrl;
  late final TextEditingController _timeCtrl;
  late final TextEditingController _noteCtrl;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateUtils.dateOnly(
      DateTime.now().add(const Duration(days: 1)),
    );
    _selectedDate = tomorrow;
    _selectedTime = const TimeOfDay(hour: 10, minute: 0);
    _dateCtrl = TextEditingController(text: formatArrivalDate(_selectedDate));
    _timeCtrl = TextEditingController(
      text: formatArrivalTime(
        DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _selectedTime.hour,
          _selectedTime.minute,
        ),
      ),
    );
    _noteCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  DateTime _combinedArrival(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final initialDate = _selectedDate.isBefore(today) ? today : _selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (picked == null || !mounted) return;
    final dateOnly = DateUtils.dateOnly(picked);
    final combined = _combinedArrival(dateOnly, _selectedTime);
    setState(() {
      _selectedDate = dateOnly;
      _dateCtrl.text = formatArrivalDate(dateOnly);
      if (isCurrentOrFutureArrival(combined)) {
        _validationError = null;
      } else {
        _validationError =
            'Proposed time is in the past. Select a current or future time.';
      }
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked == null || !mounted) return;
    final combined = _combinedArrival(_selectedDate, picked);
    if (!isCurrentOrFutureArrival(combined)) {
      setState(() {
        _validationError =
            'Proposed time cannot be in the past. Select a current or future time.';
      });
      return;
    }
    setState(() {
      _selectedTime = picked;
      _timeCtrl.text = formatArrivalTime(combined);
      _validationError = null;
    });
  }

  void _submit() {
    final combined = _combinedArrival(_selectedDate, _selectedTime);
    if (!isCurrentOrFutureArrival(combined)) {
      setState(() {
        _validationError =
            'Proposed time cannot be in the past. Select a current or future date and time.';
      });
      return;
    }
    final navigator = Navigator.of(context);
    _submitBookingSheet(
      navigator: navigator,
      isMounted: () => mounted,
      onSave: () => widget.onSubmit(
        dateLabel: formatArrivalDate(_selectedDate),
        timeSlot: formatArrivalTime(combined),
        note: _noteCtrl.text,
      ),
      getErrorMessage: widget.getErrorMessage,
      fallbackError: 'Unable to propose new time.',
      successMessage: 'New time proposal sent to the consumer.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24.w,
            24.h,
            24.w,
            24.h + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Propose New Time',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${widget.booking.customerName} · requested ${widget.booking.timeLabel}',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: _pickDate,
                decoration: InputDecoration(
                  labelText: 'New Date',
                  suffixIcon: Icon(
                    Icons.calendar_today_rounded,
                    size: 18.r,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _timeCtrl,
                readOnly: true,
                onTap: _pickTime,
                decoration: InputDecoration(
                  labelText: 'New Time',
                  suffixIcon: Icon(
                    Icons.access_time_rounded,
                    size: 18.r,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Note for consumer (optional)',
                ),
              ),
              if (_validationError != null) ...[
                SizedBox(height: 10.h),
                Text(
                  _validationError!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: const Text('Send New Time Proposal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssignStylistSheet extends StatefulWidget {
  const _AssignStylistSheet({
    required this.booking,
    required this.loadStaff,
    required this.loadBookings,
    required this.onAssignAndAccept,
    required this.getErrorMessage,
  });

  final MerchantBooking booking;
  final Future<List<MerchantStaffMember>> Function() loadStaff;
  final Future<List<MerchantBooking>> Function() loadBookings;
  final Future<bool> Function(MerchantStaffMember staff) onAssignAndAccept;
  final String? Function() getErrorMessage;

  @override
  State<_AssignStylistSheet> createState() => _AssignStylistSheetState();
}

class _AssignStylistSheetState extends State<_AssignStylistSheet> {
  List<MerchantStaffMember> _staff = const [];
  List<MerchantBooking> _latestBookings = const [];
  Map<String, StylistAssignmentValidationResult> _availabilityByStaffId =
      const {};
  MerchantStaffMember? _selected;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _bookingTimeError;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchStaff();
  }

  Map<String, StylistAssignmentValidationResult> _computeAvailability(
    List<MerchantStaffMember> staffList,
    List<MerchantBooking> bookingsList,
  ) {
    final map = <String, StylistAssignmentValidationResult>{};
    for (final member in staffList) {
      map[member.id] = StylistAssignmentValidator.validate(
        booking: widget.booking,
        stylist: member,
        latestStaff: staffList,
        latestBookings: bookingsList,
      );
    }
    return map;
  }

  Future<void> _fetchStaff() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.loadStaff(),
        widget.loadBookings(),
      ]);
      if (!mounted) return;
      final staffList = results[0] as List<MerchantStaffMember>;
      final bookingsList = results[1] as List<MerchantBooking>;
      final pastError = StylistAssignmentValidator.validateBookingDateTime(
        widget.booking,
      );
      setState(() {
        _staff = staffList;
        _latestBookings = bookingsList;
        _availabilityByStaffId = _computeAvailability(staffList, bookingsList);
        _bookingTimeError = pastError;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Unable to load stylists and availability. Please try again.';
      });
    }
  }

  Future<void> _confirm() async {
    final staff = _selected;
    if (staff == null) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    // Re-fetch fresh staff and bookings from the database at click time so
    // we only assign to someone who is actually available right now.
    List<MerchantStaffMember> freshStaff;
    List<MerchantBooking> freshBookings;
    try {
      final results = await Future.wait([
        widget.loadStaff(),
        widget.loadBookings(),
      ]);
      freshStaff = results[0] as List<MerchantStaffMember>;
      freshBookings = results[1] as List<MerchantBooking>;
    } catch (_) {
      if (!mounted) return;
      const message =
          'Unable to verify live stylist availability. Please try again.';
      setState(() {
        _isSubmitting = false;
        _error = message;
      });
      return;
    }

    if (!mounted) return;

    final availabilityMap = _computeAvailability(freshStaff, freshBookings);
    final pastError = StylistAssignmentValidator.validateBookingDateTime(
      widget.booking,
    );
    final validation = StylistAssignmentValidator.validate(
      booking: widget.booking,
      stylist: staff,
      latestStaff: freshStaff,
      latestBookings: freshBookings,
    );

    setState(() {
      _staff = freshStaff;
      _latestBookings = freshBookings;
      _availabilityByStaffId = availabilityMap;
      _bookingTimeError = pastError;
      _selected = validation.resolvedStaff ?? _selected;
    });

    if (!validation.isValid) {
      final message =
          validation.reason ??
          '${staff.name} is not available for ${widget.booking.timeLabel}.';
      setState(() {
        _isSubmitting = false;
        _error = message;
      });
      return;
    }

    final resolvedStaff = validation.resolvedStaff ?? staff;
    final ok = await widget.onAssignAndAccept(resolvedStaff);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (ok) {
      Navigator.of(context).pop();
      AppToast.success(
        'Assigned to ${resolvedStaff.name} and booking accepted.',
      );
    } else {
      final message =
          widget.getErrorMessage() ?? 'Unable to accept booking request.';
      setState(() {
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.78;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24.w,
            20.h,
            24.w,
            20.h + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Assign a Stylist',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                '${widget.booking.customerName} requested Any stylist (${widget.booking.timeLabel}). Assign a stylist to confirm this booking.',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              if (_bookingTimeError != null) ...[
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: AppColorConstants.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: 16.r,
                        color: AppColorConstants.error,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          _bookingTimeError!,
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            color: AppColorConstants.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: 16.h),
              if (_isLoading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 28.h),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppColorConstants.primary,
                    ),
                  ),
                )
              else if (_staff.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Column(
                    children: [
                      Text(
                        _error ?? 'No stylists found. Add a stylist before accepting this booking.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      TextButton(
                        onPressed: _fetchStaff,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _staff.length,
                    separatorBuilder: (_, _) => SizedBox(height: 8.h),
                    itemBuilder: (_, index) {
                      final member = _staff[index];
                      final isSelected = _selected?.id == member.id;
                      final role = member.roleDesignation.trim().isNotEmpty
                          ? member.roleDesignation.trim()
                          : member.specialty.trim();
                      final availability =
                          _availabilityByStaffId[member.id] ??
                          StylistAssignmentValidator.validate(
                            booking: widget.booking,
                            stylist: member,
                            latestStaff: _staff,
                            latestBookings: _latestBookings,
                          );
                      final isAvailable = availability.isValid;
                      final badgeColor = isAvailable
                          ? AppColorConstants.success
                          : AppColorConstants.error;
                      final badgeBg = isAvailable
                          ? AppColorConstants.success.withValues(alpha: 0.12)
                          : AppColorConstants.error.withValues(alpha: 0.1);
                      return InkWell(
                        borderRadius: BorderRadius.circular(14.r),
                        onTap: () => setState(() {
                          _selected = member;
                          _error = null;
                        }),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColorConstants.secondaryContainer
                                : AppColorConstants.surface,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: isSelected
                                  ? (isAvailable
                                        ? AppColorConstants.primary
                                        : AppColorConstants.error)
                                  : AppColorConstants.border,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18.r,
                                backgroundColor: isSelected
                                    ? AppColorConstants.primary
                                    : AppColorConstants.secondaryContainer,
                                child: Text(
                                  member.name.trim().isEmpty
                                      ? '?'
                                      : member.name.trim()[0].toUpperCase(),
                                  style: TextStyle(
                                    fontSize: AppFontSizes.body.sp,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? AppColorConstants.white
                                        : AppColorConstants.primary,
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            member.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: AppFontSizes.body.sp,
                                              fontWeight: FontWeight.w600,
                                              color: isAvailable
                                                  ? AppColorConstants.textPrimary
                                                  : AppColorConstants.textSecondary,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 2.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: badgeBg,
                                            borderRadius: BorderRadius.circular(
                                              10.r,
                                            ),
                                          ),
                                          child: Text(
                                            availability.badgeLabel,
                                            style: TextStyle(
                                              fontSize: 10.sp,
                                              fontWeight: FontWeight.w600,
                                              color: badgeColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (role.isNotEmpty)
                                      Text(
                                        role,
                                        style: TextStyle(
                                          fontSize: AppFontSizes.caption.sp,
                                          color: AppColorConstants.textSecondary,
                                        ),
                                      ),
                                    if (!isAvailable &&
                                        availability.reason != null) ...[
                                      SizedBox(height: 2.h),
                                      Text(
                                        availability.reason!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          color: AppColorConstants.error,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: isSelected
                                    ? (isAvailable
                                          ? AppColorConstants.primary
                                          : AppColorConstants.error)
                                    : AppColorConstants.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              if (_error != null && _staff.isNotEmpty) ...[
                SizedBox(height: 10.h),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              SizedBox(height: 18.h),
              ElevatedButton(
                onPressed: (_selected == null || _isSubmitting) ? null : _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: _isSubmitting
                    ? SizedBox(
                        width: 20.r,
                        height: 20.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.r,
                          color: AppColorConstants.white,
                        ),
                      )
                    : const Text('Assign & Accept'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
