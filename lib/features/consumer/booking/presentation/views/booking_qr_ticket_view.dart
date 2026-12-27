import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:naiyo/app/routes/app_routes.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/consumer/booking/data/models/booking_ticket.dart';
import 'package:naiyo/features/consumer/booking/presentation/controllers/customer_booking_controller.dart';
import 'package:naiyo/features/consumer/booking/presentation/views/widgets/studio_directions_sheet.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Displays the confirmed Booking ID and QR ticket to be scanned by the barber at the salon.
class BookingQrTicketView extends GetView<CustomerBookingController> {
  const BookingQrTicketView({super.key});

  @override
  Widget build(BuildContext context) {
    final argTicket = Get.arguments is BookingTicket
        ? Get.arguments as BookingTicket
        : null;

    return Scaffold(
      backgroundColor: AppColorConstants.surface,
      appBar: AppBar(
        backgroundColor: AppColorConstants.surface,
        title: const Text('Booking Confirmed'),
      ),
      body: SafeArea(
        child: Obx(() {
          final fallbackTicket = controller.confirmedTicket.value;
          final ticket = argTicket ?? fallbackTicket;
          if (ticket == null) {
            return const Center(child: Text('No ticket available.'));
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.all(22.r),
                  decoration: BoxDecoration(
                    color: AppColorConstants.cardSurface,
                    borderRadius: BorderRadius.circular(26.r),
                    border: Border.all(color: AppColorConstants.border),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColorConstants.shadowLight,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.verifiedBg,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Text(
                          'Booking ID: ${ticket.bookingId}',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.verifiedGreen,
                          ),
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        ticket.studioName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${ticket.dateLabel} · ${ticket.timeSlot}',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Container(
                        width: 170.r,
                        height: 170.r,
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: AppColorConstants.surface,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: AppColorConstants.border),
                        ),
                        child: CustomPaint(
                          painter: _QrTicketPainter(ticket.qrPayload),
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Text(
                        'Show this QR ticket to your barber on arrival to start the live service timer.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                      SizedBox(height: 18.h),
                      const Divider(height: 1, color: AppColorConstants.border),
                      SizedBox(height: 14.h),
                      _TicketRow(label: 'Service', value: ticket.serviceName),
                      SizedBox(height: 8.h),
                      _TicketRow(label: 'Barber', value: ticket.barberName),
                      if (ticket.address.trim().isNotEmpty) ...[
                        SizedBox(height: 8.h),
                        _TicketRow(
                          label: 'Location',
                          value: ticket.address.trim(),
                        ),
                      ],
                      SizedBox(height: 8.h),
                      _TicketRow(
                        label: 'Paid Upfront',
                        value: '₹${ticket.totalAmount.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                ElevatedButton(
                  onPressed: () => Get.toNamed(
                    AppRoutes.customerServiceSession,
                    arguments: ticket,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: Size.fromHeight(52.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                  ),
                  child: const Text('Open Chair Sync Pass'),
                ),
                SizedBox(height: 10.h),
                OutlinedButton.icon(
                  onPressed: () => showStudioDirectionsSheet(
                    context,
                    studioName: ticket.studioName,
                    address: ticket.address,
                  ),
                  icon: Icon(Icons.directions_outlined, size: 18.r),
                  label: const Text('Directions'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.primary,
                    side: const BorderSide(color: AppColorConstants.primary),
                    minimumSize: Size.fromHeight(52.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                OutlinedButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.customerShell),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorConstants.textPrimary,
                    side: const BorderSide(color: AppColorConstants.border),
                    minimumSize: Size.fromHeight(52.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28.r),
                    ),
                  ),
                  child: const Text('Back to Home'),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColorConstants.textSecondary,
            fontSize: AppFontSizes.body.sp,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: AppColorConstants.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: AppFontSizes.body.sp,
            ),
          ),
        ),
      ],
    );
  }
}

/// Deterministic QR-style matrix visual derived from the booking payload.
class _QrTicketPainter extends CustomPainter {
  const _QrTicketPainter(this.payload);

  final String payload;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 15;
    final cell = size.width / grid;
    final paint = Paint()..color = AppColorConstants.textPrimary;
    final hashSeed = payload.codeUnits.fold<int>(0, (acc, c) => acc * 31 + c);

    for (var r = 0; r < grid; r++) {
      for (var c = 0; c < grid; c++) {
        final inTopLeftFinder = r < 4 && c < 4;
        final inTopRightFinder = r < 4 && c >= grid - 4;
        final inBottomLeftFinder = r >= grid - 4 && c < 4;

        final isFinderBorder = (inTopLeftFinder &&
                (r == 0 || r == 3 || c == 0 || c == 3 || (r == 1 && c == 1) || (r == 2 && c == 2))) ||
            (inTopRightFinder &&
                (r == 0 || r == 3 || c == grid - 1 || c == grid - 4 || (r == 1 && c == grid - 2))) ||
            (inBottomLeftFinder &&
                (r == grid - 1 || r == grid - 4 || c == 0 || c == 3 || (r == grid - 2 && c == 1)));

        final isDataModule = !inTopLeftFinder &&
            !inTopRightFinder &&
            !inBottomLeftFinder &&
            ((hashSeed + r * 17 + c * 29) % 3 == 0);

        if (isFinderBorder || isDataModule) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(c * cell + 0.8, r * cell + 0.8, cell - 1.6, cell - 1.6),
              const Radius.circular(1.5),
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrTicketPainter oldDelegate) {
    return oldDelegate.payload != payload;
  }
}
