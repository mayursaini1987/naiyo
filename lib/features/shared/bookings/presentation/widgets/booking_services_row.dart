import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Splits a comma-separated booking service summary into individual trimmed
/// service names.
List<String> parseBookingServiceNames(String serviceName) {
  return serviceName
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}

/// Formats the booking service summary text with optional category suffix.
String formatBookingServiceDisplay(
  String serviceName, {
  String? serviceCategory,
}) {
  final trimmedName = serviceName.trim();
  final trimmedCategory = serviceCategory?.trim() ?? '';
  final hasDistinctCategory =
      trimmedCategory.isNotEmpty &&
      trimmedCategory.toLowerCase() != trimmedName.toLowerCase();

  if (trimmedName.isNotEmpty) {
    return hasDistinctCategory
        ? '$trimmedName ($trimmedCategory)'
        : trimmedName;
  }
  return trimmedCategory.isNotEmpty ? trimmedCategory : 'Salon Service';
}

/// Displays a quick-view bottom sheet listing every selected service in full.
Future<void> showBookingServicesSheet(
  BuildContext context, {
  required List<String> services,
  String? serviceCategory,
  String? bookingCode,
  String title = 'Selected Services',
}) {
  final cleanedServices = services
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList(growable: false);
  final resolvedTitle = cleanedServices.length > 1
      ? '$title (${cleanedServices.length})'
      : title;
  final subtitleParts = <String>[
    if (bookingCode != null && bookingCode.trim().isNotEmpty)
      bookingCode.trim(),
    if (serviceCategory != null && serviceCategory.trim().isNotEmpty)
      serviceCategory.trim(),
  ];

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColorConstants.cardSurface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
    ),
    builder: (sheetContext) {
      final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.72;
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColorConstants.border,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                SizedBox(height: 14.h),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resolvedTitle,
                            style: TextStyle(
                              fontSize: AppFontSizes.heading.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.textPrimary,
                            ),
                          ),
                          if (subtitleParts.isNotEmpty) ...[
                            SizedBox(height: 2.h),
                            Text(
                              subtitleParts.join(' · '),
                              style: TextStyle(
                                fontSize: AppFontSizes.caption.sp,
                                color: AppColorConstants.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      tooltip: 'Close',
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColorConstants.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: cleanedServices.length,
                    separatorBuilder: (_, _) => SizedBox(height: 8.h),
                    itemBuilder: (_, index) {
                      final name = cleanedServices[index];
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.surface,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: AppColorConstants.border.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 24.r,
                              height: 24.r,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColorConstants.secondaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: AppFontSizes.caption.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColorConstants.primary,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                name,
                                style: TextStyle(
                                  fontSize: AppFontSizes.body.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColorConstants.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColorConstants.primary,
                    foregroundColor: AppColorConstants.white,
                    minimumSize: Size.fromHeight(46.h),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: Text(
                    'Done',
                    style: TextStyle(
                      fontSize: AppFontSizes.body.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Summary row for selected booking services that automatically shows a
/// `View all` quick-view action whenever the text overflows the available space.
class BookingServicesRow extends StatelessWidget {
  const BookingServicesRow({
    super.key,
    required this.serviceName,
    this.serviceCategory,
    this.bookingCode,
    this.maxCollapsedLines = 2,
  });

  final String serviceName;
  final String? serviceCategory;
  final String? bookingCode;
  final int maxCollapsedLines;

  @override
  Widget build(BuildContext context) {
    final services = parseBookingServiceNames(serviceName);
    final label = services.length > 1
        ? 'Services (${services.length})'
        : 'Service';
    final displayValue = formatBookingServiceDisplay(
      serviceName,
      serviceCategory: serviceCategory,
    );
    final quickViewServices = services.isNotEmpty
        ? services
        : <String>[displayValue];
    final textStyle = TextStyle(
      fontSize: AppFontSizes.caption.sp,
      fontWeight: FontWeight.w600,
      color: AppColorConstants.textPrimary,
    );

    void openQuickView() {
      showBookingServicesSheet(
        context,
        services: quickViewServices,
        serviceCategory: serviceCategory,
        bookingCode: bookingCode,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppFontSizes.caption.sp,
            color: AppColorConstants.textSecondary,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final painter = TextPainter(
                text: TextSpan(text: displayValue, style: textStyle),
                maxLines: maxCollapsedLines,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);
              final isOverflowing = painter.didExceedMaxLines;
              final showViewAll = isOverflowing;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: showViewAll ? openQuickView : null,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      displayValue,
                      textAlign: TextAlign.end,
                      maxLines: maxCollapsedLines,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle,
                    ),
                  ),
                  if (showViewAll) ...[
                    SizedBox(height: 4.h),
                    InkWell(
                      onTap: openQuickView,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 2.h,
                        ),
                        child: Text(
                          'View all',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.primary,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColorConstants.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Inline services summary line with icon and a `View all` quick-view trigger
/// when the selected services exceed [maxCollapsedLines].
class BookingServicesInlineLine extends StatelessWidget {
  const BookingServicesInlineLine({
    super.key,
    required this.services,
    this.durationSuffix,
    this.maxCollapsedLines = 2,
  });

  final List<String> services;
  final String? durationSuffix;
  final int maxCollapsedLines;

  @override
  Widget build(BuildContext context) {
    final displayText = [
      services.join(', '),
      if (durationSuffix != null && durationSuffix!.trim().isNotEmpty)
        durationSuffix!.trim(),
    ].where((part) => part.isNotEmpty).join(' · ');

    final textStyle = TextStyle(
      fontSize: AppFontSizes.body.sp,
      color: AppColorConstants.textSecondary,
    );

    void openQuickView() {
      showBookingServicesSheet(
        context,
        services: services,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Icon(
            Icons.content_cut_rounded,
            size: 15.r,
            color: AppColorConstants.primary,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final painter = TextPainter(
                text: TextSpan(text: displayText, style: textStyle),
                maxLines: maxCollapsedLines,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);
              final isOverflowing = painter.didExceedMaxLines;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayText,
                    maxLines: maxCollapsedLines,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                  if (isOverflowing) ...[
                    SizedBox(height: 3.h),
                    InkWell(
                      onTap: openQuickView,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 1.h),
                        child: Text(
                          'View all (${services.length})',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColorConstants.primary,
                            decoration: TextDecoration.underline,
                            decorationColor: AppColorConstants.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
