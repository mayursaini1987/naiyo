import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Card displaying the barber check-in & session-end QR code and booking ID.
class SessionQrCard extends StatelessWidget {
  const SessionQrCard({
    super.key,
    required this.bookingId,
    required this.qrPayload,
    this.isQrScanned = false,
    this.isCheckingIn = false,
    this.qrScannedAt,
    this.onCheckIn,
  });

  final String bookingId;
  final String qrPayload;
  final bool isQrScanned;
  final bool isCheckingIn;
  final DateTime? qrScannedAt;
  final VoidCallback? onCheckIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(22.r),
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
      child: Column(
        children: [
          Text(
            'Session End & Check-In QR',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.heading.sp,
              fontWeight: FontWeight.w700,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Barber scans to start and close your timed session',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              color: AppColorConstants.textSecondary,
              height: 1.35,
            ),
          ),
          SizedBox(height: 18.h),
          Container(
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: AppColorConstants.surface,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColorConstants.border),
            ),
            child: Container(
              width: 146.r,
              height: 146.r,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColorConstants.cardSurface,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: CustomPaint(
                painter: _ChairSyncQrPainter(qrPayload),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'BOOKING ID: $bookingId',
            style: TextStyle(
              fontSize: AppFontSizes.caption.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2.sp,
              color: AppColorConstants.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),
          if (isQrScanned)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColorConstants.verifiedBg,
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified_rounded,
                    size: 16.r,
                    color: AppColorConstants.verifiedGreen,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'QR Scanned · Checked In',
                    style: TextStyle(
                      fontSize: AppFontSizes.caption.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColorConstants.verifiedGreen,
                    ),
                  ),
                ],
              ),
            )
          else if (onCheckIn != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isCheckingIn ? null : onCheckIn,
                icon: isCheckingIn
                    ? SizedBox(
                        width: 16.r,
                        height: 16.r,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColorConstants.white,
                        ),
                      )
                    : Icon(Icons.qr_code_scanner_rounded, size: 18.r),
                label: Text(
                  isCheckingIn ? 'Checking In...' : 'Scan Chair Pass & Check In',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColorConstants.primary,
                  foregroundColor: AppColorConstants.white,
                  minimumSize: Size.fromHeight(46.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChairSyncQrPainter extends CustomPainter {
  const _ChairSyncQrPainter(this.payload);

  final String payload;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 13;
    final cell = size.width / grid;
    final darkPaint = Paint()..color = AppColorConstants.textPrimary;
    final greenPaint = Paint()..color = AppColorConstants.verifiedGreen;
    final seed = payload.codeUnits.fold<int>(0, (acc, c) => acc * 31 + c);

    for (var r = 0; r < grid; r++) {
      for (var c = 0; c < grid; c++) {
        final inTopLeft = r < 4 && c < 4;
        final inTopRight = r < 4 && c >= grid - 4;
        final inBottomLeft = r >= grid - 4 && c < 4;
        final inCenterBadge = r >= 5 && r <= 7 && c >= 5 && c <= 7;

        final isFinder = (inTopLeft &&
                (r == 0 || r == 3 || c == 0 || c == 3 || (r == 1 && c == 1) || (r == 2 && c == 2))) ||
            (inTopRight &&
                (r == 0 || r == 3 || c == grid - 1 || c == grid - 4 || (r == 1 && c == grid - 2) || (r == 2 && c == grid - 3))) ||
            (inBottomLeft &&
                (r == grid - 1 || r == grid - 4 || c == 0 || c == 3 || (r == grid - 2 && c == 1) || (r == grid - 3 && c == 2)));

        if (inCenterBadge) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(5 * cell + 1.r, 5 * cell + 1.r, cell * 3 - 2.r, cell * 3 - 2.r),
              Radius.circular(4.r),
            ),
            greenPaint,
          );
          continue;
        }

        final isModule = !inTopLeft &&
            !inTopRight &&
            !inBottomLeft &&
            ((seed + r * 13 + c * 19) % 3 == 0);

        if (isFinder || isModule) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell + 0.6.r, r * cell + 0.6.r, cell - 1.2.r, cell - 1.2.r),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChairSyncQrPainter oldDelegate) {
    return oldDelegate.payload != payload;
  }
}
