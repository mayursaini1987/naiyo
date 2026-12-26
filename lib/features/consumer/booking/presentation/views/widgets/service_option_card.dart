import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/salon_service_item.dart';

/// Featured card displaying the selected service(s), total price, total
/// duration, and "Service summary" action pill.
class BookingServiceSummaryCard extends StatelessWidget {
  const BookingServiceSummaryCard({
    super.key,
    required this.services,
    required this.totalPrice,
    required this.totalDurationMinutes,
    required this.onSummaryTap,
  });

  final List<SalonServiceItem> services;
  final double totalPrice;
  final int totalDurationMinutes;
  final VoidCallback onSummaryTap;

  Widget _buildThumbnail(String imagePath) {
    if (imagePath.isEmpty) {
      return const _ServiceThumbnailFallback();
    }
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return Image.network(
        imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _ServiceThumbnailFallback(),
      );
    }
    if (imagePath.startsWith('data:image/')) {
      final commaIndex = imagePath.indexOf(',');
      if (commaIndex > 0 && commaIndex + 1 < imagePath.length) {
        try {
          final bytes = base64Decode(imagePath.substring(commaIndex + 1));
          if (bytes.isNotEmpty) {
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _ServiceThumbnailFallback(),
            );
          }
        } catch (_) {}
      }
      return const _ServiceThumbnailFallback();
    }
    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const _ServiceThumbnailFallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryService = services.isNotEmpty ? services.first : null;
    final imagePath = primaryService?.imageAsset?.trim() ?? '';
    final titles = services.map((s) => s.name).join(', ');
    final serviceCount = services.length;
    final priceLabel = totalPrice % 1 == 0
        ? '₹${totalPrice.toStringAsFixed(0)}'
        : '₹${totalPrice.toStringAsFixed(2)}';

    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: AppColorConstants.border.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 16.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Material(
        color: AppColorConstants.transparent,
        borderRadius: BorderRadius.circular(22.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(22.r),
          onTap: onSummaryTap,
          child: Padding(
            padding: EdgeInsets.all(14.r),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: SizedBox(
                    width: 88.r,
                    height: 88.r,
                    child: _buildThumbnail(imagePath),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        titles,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFontSizes.heading.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      if (serviceCount > 1) ...[
                        SizedBox(height: 3.h),
                        Text(
                          '$serviceCount services selected',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColorConstants.textSecondary,
                          ),
                        ),
                      ],
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Text(
                            priceLabel,
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.primary,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            '•',
                            style: TextStyle(
                              fontSize: AppFontSizes.body.sp,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              '$totalDurationMinutes min',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppFontSizes.body.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColorConstants.textPrimary,
                              ),
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Icon(
                            Icons.access_time_rounded,
                            size: 15.r,
                            color: AppColorConstants.textSecondary,
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.primary,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'Service summary',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColorConstants.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceThumbnailFallback extends StatelessWidget {
  const _ServiceThumbnailFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColorConstants.secondaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.content_cut_rounded,
        size: 28.r,
        color: AppColorConstants.primary,
      ),
    );
  }
}

/// Selectable service card displayed inside the Service Summary sheet to inspect
/// descriptions or switch services.
class ServiceOptionCard extends StatelessWidget {
  const ServiceOptionCard({
    super.key,
    required this.service,
    required this.isSelected,
    required this.onTap,
  });

  final SalonServiceItem service;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20.r),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColorConstants.cardSurface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color:
                isSelected ? AppColorConstants.primary : AppColorConstants.border,
            width: isSelected ? 1.8.r : 1.0.r,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: TextStyle(
                          fontSize: AppFontSizes.body.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        isSelected
                            ? '${service.durationMinutes} min · Selected'
                            : '${service.durationMinutes} min · ${service.shortTagline}',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? AppColorConstants.verifiedGreen
                              : AppColorConstants.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  '₹${service.price.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: AppFontSizes.body.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ],
            ),
            if (isSelected) ...[
              SizedBox(height: 10.h),
              Text(
                service.fullDescription,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  height: 1.4,
                  color: AppColorConstants.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
