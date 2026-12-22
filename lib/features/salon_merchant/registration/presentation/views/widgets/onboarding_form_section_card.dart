import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/salon_merchant/registration/data/models/studio_onboarding_details.dart';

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
    this.reviewState,
    this.restrictToDeclinedOnly = false,
  });

  final String label;
  final String uploadedUrl;
  final bool isUploading;
  final VoidCallback onUploadPressed;
  final VoidCallback? onClearPressed;
  final DocumentReviewState? reviewState;
  final bool restrictToDeclinedOnly;

  bool get _hasFile => uploadedUrl.trim().isNotEmpty;
  bool get _isApprovedLocked => reviewState?.isApproved == true;
  bool get _isDeclined => reviewState?.isDeclined == true;
  bool get _hasNewReplacement =>
      _isDeclined &&
      _hasFile &&
      uploadedUrl.trim() != (reviewState?.currentUrl.trim() ?? '');
  bool get _isLockedForReview =>
      _isApprovedLocked || (restrictToDeclinedOnly && !_isDeclined);

  @override
  Widget build(BuildContext context) {
    final borderColor = _isApprovedLocked
        ? AppColorConstants.verifiedGreen
        : _hasNewReplacement
        ? AppColorConstants.primary
        : _isDeclined
        ? AppColorConstants.error
        : (_hasFile
              ? AppColorConstants.verifiedGreen
              : AppColorConstants.border);
    final bgColor = _isApprovedLocked
        ? AppColorConstants.verifiedBg.withValues(alpha: 0.45)
        : _isDeclined && !_hasNewReplacement
        ? AppColorConstants.error.withValues(alpha: 0.05)
        : AppColorConstants.surface;

    final statusIcon = _isApprovedLocked
        ? Icons.check_circle_rounded
        : _hasNewReplacement
        ? Icons.cloud_done_outlined
        : _isDeclined
        ? Icons.error_outline_rounded
        : (_hasFile
              ? Icons.check_circle_rounded
              : Icons.upload_file_outlined);

    final statusColor = _isApprovedLocked
        ? AppColorConstants.verifiedGreen
        : _hasNewReplacement
        ? AppColorConstants.primary
        : _isDeclined
        ? AppColorConstants.error
        : (_hasFile
              ? AppColorConstants.verifiedGreen
              : AppColorConstants.primary);

    final subtitleText = _isApprovedLocked
        ? 'Approved · Read-only'
        : _hasNewReplacement
        ? 'New replacement attached — submit for review'
        : _isDeclined
        ? 'Re-upload requested'
        : (_isLockedForReview
              ? 'Locked during re-upload'
              : (_hasFile ? 'Document attached' : 'JPG, PNG or WEBP'));

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(statusIcon, size: 20.r, color: statusColor),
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
                      subtitleText,
                      style: TextStyle(
                        fontSize: AppFontSizes.caption.sp,
                        fontWeight: (_isApprovedLocked || _isDeclined)
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _isLockedForReview && !_isApprovedLocked
                            ? AppColorConstants.textSecondary
                            : statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isApprovedLocked)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.verifiedBg,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 13.r,
                        color: AppColorConstants.verifiedGreen,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Approved',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.verifiedGreen,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                if (_hasFile && onClearPressed != null && !_isLockedForReview && !_isDeclined)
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
                  onPressed: (isUploading || _isLockedForReview)
                      ? null
                      : onUploadPressed,
                  child: Text(
                    _isDeclined
                        ? (_hasNewReplacement ? 'Change' : 'Re-upload')
                        : (_hasFile ? 'Replace' : 'Upload'),
                  ),
                ),
              ],
            ],
          ),
          if (_isDeclined && (reviewState?.reasonSummary.isNotEmpty ?? false)) ...[
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
              decoration: BoxDecoration(
                color: AppColorConstants.white,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: AppColorConstants.error.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                'Reason: ${reviewState!.reasonSummary}',
                style: TextStyle(
                  fontSize: AppFontSizes.caption.sp,
                  color: AppColorConstants.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
