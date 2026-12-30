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

/// Renders multiple booking services in a vertical column with 1-based
/// numbering so every requested service is visible without truncation.
class _NumberedServicesColumn extends StatelessWidget {
  const _NumberedServicesColumn({
    required this.services,
    required this.textStyle,
    this.alignEnd = false,
  });

  final List<String> services;
  final TextStyle textStyle;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < services.length; i++) ...[
          if (i > 0) SizedBox(height: 3.h),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${i + 1}.',
                style: textStyle.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.primary,
                ),
              ),
              SizedBox(width: 4.w),
              Flexible(
                child: Text(
                  services[i],
                  style: textStyle,
                ),
              ),
            ],
          ),
        ],
      ],
    );

    if (!alignEnd) return column;
    return Align(
      alignment: Alignment.topRight,
      child: column,
    );
  }
}

/// Summary row for selected booking services.
///
/// Renders a single service as plain right-aligned text, and multiple services
/// in a numbered vertical column (one below the other) so all services stay
/// visible at both consumer and merchant ends.
class BookingServicesRow extends StatelessWidget {
  const BookingServicesRow({
    super.key,
    required this.serviceName,
    this.serviceCategory,
    this.bookingCode,
    this.leadingIcon,
    this.valueStyle,
    this.maxCollapsedLines = 2,
  });

  final String serviceName;
  final String? serviceCategory;
  final String? bookingCode;
  final IconData? leadingIcon;
  final TextStyle? valueStyle;
  final int maxCollapsedLines;

  @override
  Widget build(BuildContext context) {
    final services = parseBookingServiceNames(serviceName);
    final isMultiple = services.length > 1;
    final label = isMultiple
        ? 'Services (${services.length})'
        : 'Service';
    final displayValue = formatBookingServiceDisplay(
      serviceName,
      serviceCategory: serviceCategory,
    );
    final textStyle = valueStyle ??
        TextStyle(
          fontSize: AppFontSizes.caption.sp,
          fontWeight: FontWeight.w600,
          color: AppColorConstants.textPrimary,
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leadingIcon != null) ...[
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Icon(
              leadingIcon,
              size: 16.sp,
              color: AppColorConstants.primary,
            ),
          ),
          SizedBox(width: 8.w),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: AppFontSizes.caption.sp,
            color: AppColorConstants.textSecondary,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: isMultiple
              ? _NumberedServicesColumn(
                  services: services,
                  textStyle: textStyle,
                  alignEnd: true,
                )
              : Text(
                  displayValue,
                  textAlign: TextAlign.end,
                  maxLines: maxCollapsedLines,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
        ),
      ],
    );
  }
}

/// Inline services summary line with icon. Renders a single service inline and
/// multiple services in a numbered vertical column (one below the other).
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
    final cleanedServices = services
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    final isMultiple = cleanedServices.length > 1;
    final hasDuration =
        durationSuffix != null && durationSuffix!.trim().isNotEmpty;

    final displayText = [
      cleanedServices.join(', '),
      if (hasDuration) durationSuffix!.trim(),
    ].where((part) => part.isNotEmpty).join(' · ');

    final textStyle = TextStyle(
      fontSize: AppFontSizes.body.sp,
      color: AppColorConstants.textSecondary,
    );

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
          child: isMultiple
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NumberedServicesColumn(
                      services: cleanedServices,
                      textStyle: textStyle,
                    ),
                    if (hasDuration) ...[
                      SizedBox(height: 3.h),
                      Text(
                        durationSuffix!.trim(),
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          color: AppColorConstants.textSecondary,
                        ),
                      ),
                    ],
                  ],
                )
              : Text(
                  displayText,
                  maxLines: maxCollapsedLines,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
        ),
      ],
    );
  }
}
