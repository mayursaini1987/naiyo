import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking_status.dart';
import 'package:naiyo/features/salon_owner/bookings/presentation/controllers/owner_bookings_controller.dart';
import 'package:naiyo/features/salon_owner/bookings/presentation/views/widgets/bookings_segmented_tabs.dart';
import 'package:naiyo/features/salon_owner/bookings/presentation/views/widgets/history_booking_card.dart';
import 'package:naiyo/features/salon_owner/bookings/presentation/views/widgets/live_chair_booking_card.dart';
import 'package:naiyo/features/salon_owner/bookings/presentation/views/widgets/qr_scan_dialog.dart';
import 'package:naiyo/features/salon_owner/bookings/presentation/views/widgets/upcoming_booking_card.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Salon Owner Bookings tab with Upcoming (Live + Arriving Next), History, and Cancelled tabs.
class OwnerBookingsView extends StatefulWidget {
  const OwnerBookingsView({super.key});

  @override
  State<OwnerBookingsView> createState() => _OwnerBookingsViewState();
}

class _OwnerBookingsViewState extends State<OwnerBookingsView> {
  late final OwnerBookingsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<OwnerBookingsController>();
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

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bookings',
                          style: TextStyle(
                            fontSize: AppFontSizes.pageTitle,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Scan client QR to sync chair timer',
                          style: TextStyle(
                            fontSize: AppFontSizes.subtitle,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    tooltip: 'Add Walk-In',
                    onPressed: () => _openWalkInSheet(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 38,
                      height: 38,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColorConstants.cardSurface,
                      side: const BorderSide(color: AppColorConstants.border),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 18,
                      color: AppColorConstants.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _handleQuickScan(context),
                    icon: const Icon(Icons.qr_code_scanner_rounded, size: 16),
                    label: const Text('Quick Scan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorConstants.primary,
                      foregroundColor: AppColorConstants.white,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      textStyle: const TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              BookingsSegmentedTabs(
                selectedTab: _controller.selectedTab.value,
                upcomingCount: _controller.upcomingTotalCount,
                onSelect: _controller.selectTab,
              ),
              const SizedBox(height: 18),
              ..._buildTabBody(context),
            ],
          );
        }),
      ),
    );
  }

  List<Widget> _buildTabBody(BuildContext context) {
    switch (_controller.selectedTab.value) {
      case OwnerBookingsTab.upcoming:
        final live = _controller.liveBookings;
        final arriving = _controller.upcomingArrivals;
        if (live.isEmpty && arriving.isEmpty) {
          return [_EmptyBookingsCard('No upcoming bookings right now.')];
        }
        return [
          ...live.map(
            (booking) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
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
            const Text(
              'Arriving Next',
              style: TextStyle(
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...arriving.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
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

      case OwnerBookingsTab.history:
        final history = _controller.historyBookings;
        if (history.isEmpty) {
          return [_EmptyBookingsCard('No completed bookings yet.')];
        }
        return history
            .map(
              (booking) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: HistoryBookingCard(
                  booking: booking,
                  onEdit: () => _openEditHistorySheet(context, booking),
                ),
              ),
            )
            .toList();

      case OwnerBookingsTab.cancelled:
        final cancelled = _controller.cancelledBookings;
        if (cancelled.isEmpty) {
          return [_EmptyBookingsCard('No cancelled bookings.')];
        }
        return cancelled
            .map(
              (booking) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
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
    required OwnerBooking booking,
    required bool isEndingSession,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => QrScanSheet(
        booking: booking,
        isEndingSession: isEndingSession,
        onConfirmScan: () async {
          final ok = isEndingSession
              ? await _controller.endSessionByQr(booking.id)
              : await _controller.startSessionByQr(booking.id);
          if (ok && context.mounted) {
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
          }
        },
      ),
    );
  }

  void _openEditHistorySheet(BuildContext context, OwnerBooking booking) {
    final serviceCtrl = TextEditingController(text: booking.serviceName);
    final barberCtrl = TextEditingController(text: booking.barberName);
    final priceCtrl = TextEditingController(
      text: booking.price.toStringAsFixed(0),
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColorConstants.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit ${booking.bookingCode}',
                style: const TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: serviceCtrl,
                decoration: const InputDecoration(labelText: 'Service'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: barberCtrl,
                decoration: const InputDecoration(labelText: 'Barber'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (\$)'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () async {
                  final parsed =
                      double.tryParse(priceCtrl.text.trim()) ?? booking.price;
                  await _controller.updateHistoryBooking(
                    bookingId: booking.id,
                    serviceName: serviceCtrl.text,
                    barberName: barberCtrl.text,
                    price: parsed,
                  );
                  if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add Walk-In Client',
                style: TextStyle(
                  fontSize: AppFontSizes.titleLarge,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Client Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: serviceCtrl,
                decoration: const InputDecoration(labelText: 'Service'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: barberCtrl,
                decoration: const InputDecoration(labelText: 'Assigned Barber'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (\$)'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () async {
                  final ok = await _controller.createWalkInBooking(
                    customerName: nameCtrl.text,
                    serviceName: serviceCtrl.text,
                    barberName: barberCtrl.text,
                    price: double.tryParse(priceCtrl.text.trim()) ?? 48,
                  );
                  if (ok && sheetCtx.mounted) {
                    Navigator.of(sheetCtx).pop();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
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
    OwnerBooking booking,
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
      await _controller.cancelBooking(bookingId: booking.id);
    }
  }
}

class _EmptyBookingsCard extends StatelessWidget {
  const _EmptyBookingsCard(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: AppFontSizes.body,
          color: AppColorConstants.textSecondary,
        ),
      ),
    );
  }
}
