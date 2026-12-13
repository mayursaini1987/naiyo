import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/bookings/data/models/merchant_booking.dart';

/// QR scanner & manual booking-code verification sheet for starting or ending a chair session.
class QrScanSheet extends StatefulWidget {
  const QrScanSheet({
    super.key,
    required this.booking,
    required this.isEndingSession,
    required this.onConfirmScan,
  });

  final MerchantBooking booking;
  final bool isEndingSession;
  final ValueChanged<String> onConfirmScan;

  @override
  State<QrScanSheet> createState() => _QrScanSheetState();
}

class _QrScanSheetState extends State<QrScanSheet> {
  late final TextEditingController _codeController;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.booking.bookingCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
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
          24.h + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isEndingSession
                  ? 'Scan QR to Complete Session'
                  : 'Scan Client QR to Start Timer',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              '${widget.booking.customerName} · ${widget.booking.bookingCode}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppFontSizes.caption.sp,
                color: AppColorConstants.textSecondary,
              ),
            ),
            SizedBox(height: 18.h),
            Center(
              child: Container(
                width: 120.r,
                height: 120.r,
                decoration: BoxDecoration(
                  color: AppColorConstants.surface,
                  borderRadius: BorderRadius.circular(22.r),
                  border: Border.all(
                    color: AppColorConstants.verifiedGreen,
                    width: 2.r,
                  ),
                ),
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 56.r,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ),
            SizedBox(height: 14.h),
            TextField(
              controller: _codeController,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                labelText: 'Verified Booking Code',
                isDense: true,
              ),
            ),
            SizedBox(height: 18.h),
            ElevatedButton(
              onPressed: () {
                final code = _codeController.text.trim();
                Navigator.of(context).pop();
                widget.onConfirmScan(code);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.primary,
                foregroundColor: AppColorConstants.white,
                minimumSize: Size.fromHeight(50.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26.r),
                ),
              ),
              child: Text(
                widget.isEndingSession
                    ? 'Confirm & End Timer'
                    : 'Confirm & Start Timer',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
