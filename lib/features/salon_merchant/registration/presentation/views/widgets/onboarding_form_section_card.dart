import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Shared card container for grouping related fields inside the Studio & KYC wizard.
class OnboardingFormSectionCard extends StatelessWidget {
  const OnboardingFormSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorConstants.cardSurface,
      borderRadius: BorderRadius.circular(22.r),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(18.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: AppFontSizes.heading.sp,
                fontWeight: FontWeight.w700,
                color: AppColorConstants.textPrimary,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
            SizedBox(height: 14.h),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Reusable upload row for KYC certificates, bank proofs, and identity documents.
class OnboardingDocUploadRow extends StatelessWidget {
  const OnboardingDocUploadRow({
    super.key,
    required this.label,
    required this.uploadedUrl,
    required this.isUploading,
    required this.onUploadPressed,
    this.onClearPressed,
  });

  final String label;
  final String uploadedUrl;
  final bool isUploading;
  final VoidCallback onUploadPressed;
  final VoidCallback? onClearPressed;

  bool get _hasFile => uploadedUrl.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColorConstants.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: _hasFile
              ? AppColorConstants.verifiedGreen
              : AppColorConstants.border,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _hasFile
                ? Icons.check_circle_rounded
                : Icons.upload_file_outlined,
            size: 20.r,
            color: _hasFile
                ? AppColorConstants.verifiedGreen
                : AppColorConstants.primary,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
                Text(
                  _hasFile ? 'Document attached' : 'JPG, PNG or WEBP',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    color: _hasFile
                        ? AppColorConstants.verifiedGreen
                        : AppColorConstants.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (_hasFile && onClearPressed != null)
            IconButton(
              onPressed: isUploading ? null : onClearPressed,
              icon: Icon(
                Icons.close_rounded,
                size: 18.r,
                color: AppColorConstants.error,
              ),
              tooltip: 'Remove',
            ),
          TextButton(
            onPressed: isUploading ? null : onUploadPressed,
            child: Text(_hasFile ? 'Replace' : 'Upload'),
          ),
        ],
      ),
    );
  }
}
