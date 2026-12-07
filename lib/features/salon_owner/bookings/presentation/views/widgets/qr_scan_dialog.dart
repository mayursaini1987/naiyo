import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/bookings/data/models/owner_booking.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Simulated QR scanner confirmation sheet for starting or ending a chair session.
class QrScanSheet extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEndingSession
                  ? 'Scan QR to Complete Session'
                  : 'Scan Client QR to Start Timer',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontFamilyFallback: ['Times New Roman', 'serif'],
                fontSize: AppFontSizes.titleLarge,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.espresso,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${booking.customerName} · ${booking.bookingCode}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColorConstants.mutedBrown),
            ),
            const SizedBox(height: 18),
            Center(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColorConstants.creamBadge,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColorConstants.verifiedGreen,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 64,
                  color: AppColorConstants.espresso,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onConfirmScan();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.espresso,
                foregroundColor: AppColorConstants.white,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
              ),
              child: Text(
                isEndingSession ? 'Confirm & End Timer' : 'Confirm & Start Timer',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
