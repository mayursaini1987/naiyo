import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Shows the Studio Location bottom sheet matching SalonDetailView's Directions UX.
Future<void> showStudioDirectionsSheet(
  BuildContext context, {
  required String studioName,
  required String address,
}) {
  final displayAddress = address.trim().isNotEmpty ? address.trim() : studioName;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColorConstants.cardSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (sheetCtx) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(22.w, 20.h, 22.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Studio Location',
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            if (studioName.trim().isNotEmpty &&
                displayAddress != studioName.trim()) ...[
              SizedBox(height: 4.h),
              Text(
                studioName.trim(),
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColorConstants.textPrimary,
                ),
              ),
            ],
            SizedBox(height: 8.h),
            Text(
              displayAddress,
              style: TextStyle(
                fontSize: AppFontSizes.body.sp,
                color: AppColorConstants.textSecondary,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: displayAddress));
                if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Address copied for maps'),
                      ),
                    );
                }
              },
              icon: Icon(Icons.copy_rounded, size: 18.r),
              label: const Text('Copy Address'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorConstants.primary,
                foregroundColor: AppColorConstants.white,
                minimumSize: Size.fromHeight(48.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
