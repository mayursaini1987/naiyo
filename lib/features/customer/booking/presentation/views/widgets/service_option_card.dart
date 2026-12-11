import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/customer/booking/data/models/salon_service_item.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Selectable service card that reveals full service details when selected.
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
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColorConstants.cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColorConstants.primary : AppColorConstants.border,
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
                          fontSize: AppFontSizes.bodyLarge,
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
                          fontSize: AppFontSizes.subtitle,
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
                    fontSize: AppFontSizes.titleSmall,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.textPrimary,
                  ),
                ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(height: 12),
              Text(
                service.fullDescription,
                style: const TextStyle(
                  fontSize: AppFontSizes.label,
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
