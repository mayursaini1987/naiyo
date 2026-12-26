import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/utils/arrival_date_time_utils.dart';
import 'package:naiyo/core/widgets/app_toast.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking_status.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/studio_service_pricing.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/controllers/merchant_bookings_controller.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/booking_request_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/bookings_segmented_tabs.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/history_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/live_chair_booking_card.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/qr_scan_dialog.dart';
import 'package:naiyo/features/salon_merchant/bookings/presentation/views/widgets/upcoming_booking_card.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';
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
                requestsCount: _controller.pendingRequestsCount,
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _WalkInBookingSheet(
        loadServiceCatalog: _controller.loadServiceCatalog,
        loadServicePrice: (serviceId) =>
            _controller.loadServicePrice(serviceId: serviceId),
        onSave:
            ({
              required String customerName,
              required String serviceName,
              required String barberName,
              required double price,
              required DateTime scheduledAt,
              required int totalMinutes,
              required String studioServiceId,
              required String masterServiceId,
            }) => _controller.createWalkInBooking(
              customerName: customerName,
              serviceName: serviceName,
              barberName: barberName,
              price: price,
              scheduledAt: scheduledAt,
              totalMinutes: totalMinutes,
              studioServiceId: studioServiceId,
              masterServiceId: masterServiceId,
            ),
        getErrorMessage: () => _controller.errorMessage.value,
      ),
    );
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

class _WalkInBookingSheet extends StatefulWidget {
  const _WalkInBookingSheet({
    required this.onSave,
    required this.loadServiceCatalog,
    required this.loadServicePrice,
    required this.getErrorMessage,
  });

  final Future<bool> Function({
    required String customerName,
    required String serviceName,
    required String barberName,
    required double price,
    required DateTime scheduledAt,
    required int totalMinutes,
    required String studioServiceId,
    required String masterServiceId,
  })
  onSave;
  final Future<List<ServiceCatalogCategory>> Function() loadServiceCatalog;
  final Future<StudioServicePricing> Function(String serviceId)
  loadServicePrice;
  final String? Function() getErrorMessage;

  @override
  State<_WalkInBookingSheet> createState() => _WalkInBookingSheetState();
}

class _WalkInBookingSheetState extends State<_WalkInBookingSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _barberCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _timeCtrl;
  late final TextEditingController _priceCtrl;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late Future<List<ServiceCatalogCategory>> _catalogFuture;

  List<ServiceCatalogCategory> _categories = const [];
  String? _categoryId;
  String? _subcategoryId;
  String? _serviceId;
  bool _catalogSelectionInitialized = false;

  bool _isPriceLoading = false;
  String? _priceError;
  double? _selectedPrice;
  int? _selectedDurationMinutes;
  String? _studioServiceId;
  String? _priceRequestedServiceId;
  int _priceRequestToken = 0;

  String? _validationError;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _barberCtrl = TextEditingController(text: 'Julien M.');
    _priceCtrl = TextEditingController();

    final defaultArrival = nextArrivalSlot();
    _selectedDate = DateUtils.dateOnly(defaultArrival);
    _selectedTime = TimeOfDay(
      hour: defaultArrival.hour,
      minute: defaultArrival.minute,
    );
    _dateCtrl = TextEditingController(text: formatArrivalDate(_selectedDate));
    _timeCtrl = TextEditingController(text: formatArrivalTime(defaultArrival));
    _catalogFuture = _startCatalogLoad();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _barberCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<List<ServiceCatalogCategory>> _startCatalogLoad() {
    final future = widget.loadServiceCatalog();
    future
        .then((categories) {
          if (!mounted || _catalogSelectionInitialized || categories.isEmpty) {
            return;
          }
          setState(() {
            _applyCatalogSelection(categories);
          });
        })
        .catchError((Object _) {});
    return future;
  }

  void _retryCatalog() {
    setState(() {
      _catalogSelectionInitialized = false;
      _categories = const [];
      _categoryId = null;
      _subcategoryId = null;
      _serviceId = null;
      _resetPriceState();
      _catalogFuture = _startCatalogLoad();
    });
  }

  void _applyCatalogSelection(List<ServiceCatalogCategory> categories) {
    _categories = categories;
    if (_catalogSelectionInitialized || categories.isEmpty) return;
    _catalogSelectionInitialized = true;

    final firstCategory = categories.firstWhere(
      (category) => category.subcategories.any(
        (subcategory) => subcategory.services.isNotEmpty,
      ),
      orElse: () => categories.first,
    );
    _categoryId = firstCategory.id;
    _subcategoryId = null;
    _serviceId = null;
    if (firstCategory.subcategories.isEmpty) return;

    final firstSubcategory = firstCategory.subcategories.firstWhere(
      (subcategory) => subcategory.services.isNotEmpty,
      orElse: () => firstCategory.subcategories.first,
    );
    _subcategoryId = firstSubcategory.id;
    if (firstSubcategory.services.isNotEmpty) {
      _serviceId = firstSubcategory.services.first.id;
    }
  }

  void _resetPriceState() {
    _priceRequestToken++;
    _priceRequestedServiceId = null;
    _priceCtrl.clear();
    _selectedPrice = null;
    _selectedDurationMinutes = null;
    _studioServiceId = null;
    _isPriceLoading = false;
    _priceError = null;
  }

  void _schedulePriceFetchIfNeeded() {
    final serviceId = _serviceId;
    if (serviceId == null || _priceRequestedServiceId == serviceId) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_serviceId != serviceId) return;
      if (_priceRequestedServiceId == serviceId) return;
      _fetchPrice(serviceId);
    });
  }

  Future<void> _fetchPrice(String masterServiceId) async {
    _priceRequestedServiceId = masterServiceId;
    final token = ++_priceRequestToken;
    setState(() {
      _isPriceLoading = true;
      _priceError = null;
      _selectedPrice = null;
      _selectedDurationMinutes = null;
      _studioServiceId = null;
      _priceCtrl.clear();
    });

    try {
      final pricing = await widget.loadServicePrice(masterServiceId);
      if (!mounted || token != _priceRequestToken) return;
      setState(() {
        _isPriceLoading = false;
        _selectedPrice = pricing.price;
        _selectedDurationMinutes = pricing.durationMinutes > 0
            ? pricing.durationMinutes
            : 35;
        _studioServiceId = pricing.serviceId;
        _priceCtrl.text = _formatPrice(pricing.price);
      });
    } catch (error) {
      if (!mounted || token != _priceRequestToken) return;
      final message = error is StateError
          ? error.message.toString()
          : 'Unable to fetch price for the selected service.';
      setState(() {
        _isPriceLoading = false;
        _priceError = message.trim().isEmpty
            ? 'Unable to fetch price for the selected service.'
            : message;
      });
    }
  }

  String _formatPrice(double price) {
    if (!price.isFinite) return '';
    return price == price.roundToDouble()
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(2);
  }

  String? _findSelectedServiceName() {
    for (final category in _categories) {
      for (final subcategory in category.subcategories) {
        for (final service in subcategory.services) {
          if (service.id == _serviceId) return service.name;
        }
      }
    }
    return null;
  }

  DateTime _combinedArrival(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickArrivalDate() async {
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
            'Arrival time is in the past. Select a current or future time.';
      }
    });
  }

  Future<void> _pickArrivalTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked == null || !mounted) return;

    final combined = _combinedArrival(_selectedDate, picked);
    if (!isCurrentOrFutureArrival(combined)) {
      setState(() {
        _validationError = 'Arrival time cannot be in the past. Select a current or future time.';
      });
      return;
    }
    setState(() {
      _selectedTime = picked;
      _timeCtrl.text = formatArrivalTime(combined);
      _validationError = null;
    });
  }

  Future<void> _submitWalkIn() async {
    if (_serviceId == null) {
      setState(() {
        _validationError = 'Select a category, sub-category, and service.';
      });
      return;
    }
    if (_isPriceLoading) {
      setState(() {
        _validationError =
            'Fetching the service price. Please try again in a moment.';
      });
      return;
    }

    final selectedServiceName = _findSelectedServiceName();
    final studioServiceId = _studioServiceId;
    final price = _selectedPrice;
    if (selectedServiceName == null ||
        selectedServiceName.trim().isEmpty ||
        studioServiceId == null ||
        studioServiceId.isEmpty ||
        price == null ||
        !price.isFinite ||
        price <= 0) {
      setState(() {
        _validationError =
            _priceError ?? 'Price is unavailable for the selected service.';
      });
      return;
    }

    final scheduledAt = _combinedArrival(_selectedDate, _selectedTime);
    if (!isCurrentOrFutureArrival(scheduledAt)) {
      setState(() {
        _validationError = 'Arrival date and time cannot be in the past. Select a current or future date and time.';
      });
      return;
    }

    final navigator = Navigator.of(context);
    await _submitBookingSheet(
      navigator: navigator,
      isMounted: () => mounted,
      onSave: () => widget.onSave(
        customerName: _nameCtrl.text,
        serviceName: selectedServiceName,
        barberName: _barberCtrl.text,
        price: price,
        scheduledAt: scheduledAt,
        totalMinutes: _selectedDurationMinutes ?? 35,
        studioServiceId: studioServiceId,
        masterServiceId: _serviceId!,
      ),
      getErrorMessage: widget.getErrorMessage,
      fallbackError: 'Unable to add walk-in booking.',
      successMessage: 'Walk-in booking added.',
    );
  }

  Widget _buildCatalogFields(BuildContext context) {
    return FutureBuilder<List<ServiceCatalogCategory>>(
      future: _catalogFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 18.h),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final categories = snapshot.data ?? const <ServiceCatalogCategory>[];
        if (snapshot.hasError || categories.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Service catalog could not be loaded.',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _retryCatalog,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              ),
            ],
          );
        }

        _applyCatalogSelection(categories);
        _schedulePriceFetchIfNeeded();

        ServiceCatalogCategory? selectedCategory;
        for (final category in categories) {
          if (category.id == _categoryId) selectedCategory = category;
        }
        ServiceCatalogSubcategory? selectedSubcategory;
        for (final subcategory in selectedCategory?.subcategories ?? const []) {
          if (subcategory.id == _subcategoryId) {
            selectedSubcategory = subcategory;
          }
        }

        return Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Category'),
              isExpanded: true,
              items: categories
                  .map(
                    (category) => DropdownMenuItem<String>(
                      value: category.id,
                      child: Text(
                        category.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _categoryId = value;
                  _subcategoryId = null;
                  _serviceId = null;
                  _validationError = null;
                  _resetPriceState();
                });
              },
            ),
            SizedBox(height: 12.h),
            DropdownButtonFormField<String>(
              key: ValueKey<String>(
                'walkin-subcategory-${_categoryId ?? ''}-${_subcategoryId ?? ''}',
              ),
              initialValue: _subcategoryId,
              decoration: const InputDecoration(labelText: 'Sub-Category'),
              isExpanded: true,
              items: (selectedCategory?.subcategories ?? const [])
                  .map(
                    (subcategory) => DropdownMenuItem<String>(
                      value: subcategory.id,
                      child: Text(
                        subcategory.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: selectedCategory == null
                  ? null
                  : (value) {
                      setState(() {
                        _subcategoryId = value;
                        _serviceId = null;
                        _validationError = null;
                        _resetPriceState();
                      });
                    },
            ),
            SizedBox(height: 12.h),
            DropdownButtonFormField<String>(
              key: ValueKey<String>(
                'walkin-service-${_categoryId ?? ''}-${_subcategoryId ?? ''}-${_serviceId ?? ''}',
              ),
              initialValue: _serviceId,
              decoration: const InputDecoration(labelText: 'Service'),
              isExpanded: true,
              items: (selectedSubcategory?.services ?? const [])
                  .map(
                    (service) => DropdownMenuItem<String>(
                      value: service.id,
                      child: Text(
                        service.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged:
                  selectedSubcategory == null ||
                      selectedSubcategory.services.isEmpty
                  ? null
                  : (value) {
                      setState(() {
                        _serviceId = value;
                        _validationError = null;
                        _resetPriceState();
                      });
                      if (value != null) {
                        _fetchPrice(value);
                      }
                    },
            ),
          ],
        );
      },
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
                'Add Walk-In Client',
                style: TextStyle(
                  fontSize: AppFontSizes.heading.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              SizedBox(height: 14.h),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Client Name'),
              ),
              SizedBox(height: 12.h),
              _buildCatalogFields(context),
              SizedBox(height: 12.h),
              TextField(
                controller: _barberCtrl,
                decoration: const InputDecoration(labelText: 'Assigned Barber'),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: _pickArrivalDate,
                decoration: InputDecoration(
                  labelText: 'Arrival Date',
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
                onTap: _pickArrivalTime,
                decoration: InputDecoration(
                  labelText: 'Arrival Time',
                  suffixIcon: Icon(
                    Icons.access_time_rounded,
                    size: 18.r,
                    color: AppColorConstants.textSecondary,
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _priceCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Price (₹)',
                  hintText: _isPriceLoading ? 'Fetching price…' : null,
                  suffixIcon: _isPriceLoading
                      ? Padding(
                          padding: EdgeInsets.all(14.r),
                          child: SizedBox(
                            width: 16.r,
                            height: 16.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
              if (_priceError != null) ...[
                SizedBox(height: 8.h),
                Text(
                  _priceError!,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: AppColorConstants.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
                onPressed: _submitWalkIn,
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
