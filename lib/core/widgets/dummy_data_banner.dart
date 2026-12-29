import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Prominent banner marking UI sections or screens backed by hardcoded data
/// where no backend API endpoint is currently available.
class DummyDataBanner extends StatelessWidget {
  const DummyDataBanner({
    super.key,
    this.reason,
    this.compact = false,
  });

  final String? reason;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12.w : 16.w,
        vertical: compact ? 8.h : 12.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE5E5),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: const Color(0xFFD32F2F),
          width: 2.r,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'DUMMY DATA',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 18.sp : 24.sp,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5.sp,
              color: const Color(0xFFB71C1C),
            ),
          ),
          if (reason != null && reason!.trim().isNotEmpty) ...[
            SizedBox(height: 2.h),
            Text(
              reason!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 11.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF7F0000),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
