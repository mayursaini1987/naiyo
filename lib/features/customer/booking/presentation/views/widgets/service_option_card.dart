import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/data/models/salon_service_item.dart';

/// Featured card displaying the selected service thumbnail, price, duration,
/// and "Service summary" action pill.
class BookingServiceSummaryCard extends StatelessWidget {
  const BookingServiceSummaryCard({
    super.key,
    required this.service,
    required this.onSummaryTap,
  });

  final SalonServiceItem service;
  final VoidCallback onSummaryTap;

  @override
  Widget build(BuildContext context) {
    final imagePath = service.imageAsset?.trim() ?? '';

    return Container(
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColorConstants.border.withValues(alpha: 0.7),
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColorConstants.shadowLight,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: AppColorConstants.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onSummaryTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 88,
                    height: 88,
                    child: imagePath.isEmpty
                        ? const _ServiceThumbnailFallback()
                        : Image.asset(
                            imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const _ServiceThumbnailFallback(),
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        service.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: AppFontSizes.heading,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '\$${service.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: AppFontSizes.body,
                              fontWeight: FontWeight.w700,
                              color: AppColorConstants.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            '•',
                            style: TextStyle(
                              fontSize: AppFontSizes.body,
                              color: AppColorConstants.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${service.durationMinutes} min',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: AppFontSizes.body,
                                fontWeight: FontWeight.w500,
                                color: AppColorConstants.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.access_time_rounded,
                            size: 15,
                            color: AppColorConstants.textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorConstants.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Service summary',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption,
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
      child: const Icon(
        Icons.content_cut_rounded,
        size: 28,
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
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColorConstants.cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color:
                isSelected ? AppColorConstants.primary : AppColorConstants.border,
            width: isSelected ? 1.8 : 1.0,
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
                        style: const TextStyle(
                          fontSize: AppFontSizes.body,
                          fontWeight: FontWeight.w700,
                          color: AppColorConstants.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isSelected
                            ? '${service.durationMinutes} min · Selected'
                            : '${service.durationMinutes} min · ${service.shortTagline}',
                        style: TextStyle(
                          fontSize: AppFontSizes.caption,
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
                const SizedBox(width: 12),
                Text(
                  '\$${service.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(height: 10),
              Text(
                service.fullDescription,
                style: const TextStyle(
                  fontSize: AppFontSizes.body,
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
