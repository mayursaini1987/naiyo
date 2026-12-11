import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking.dart';

/// QR scanner & manual booking-code verification sheet for starting or ending a chair session.
class QrScanSheet extends StatefulWidget {
  const QrScanSheet({
    super.key,
    required this.booking,
    required this.isEndingSession,
    required this.onConfirmScan,
  });

  final OwnerBooking booking;
  final bool isEndingSession;
  final VoidCallback onConfirmScan;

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
          24,
          24,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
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
              style: const TextStyle(
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${widget.booking.customerName} · ${widget.booking.bookingCode}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppFontSizes.subtitle,
                color: AppColorConstants.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColorConstants.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColorConstants.verifiedGreen,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 56,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _codeController,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                labelText: 'Verified Booking Code',
                isDense: true,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onConfirmScan();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.primary,
                foregroundColor: AppColorConstants.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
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
