import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/customer/booking/domain/entities/salon_service_item.dart';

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
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.espresso : Colors.transparent,
            width: 1.8,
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
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.espresso,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isSelected
                            ? '${service.durationMinutes} min · Selected'
                            : '${service.durationMinutes} min · ${service.shortTagline}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected
                              ? AppColors.verifiedGreen
                              : AppColors.mutedBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '\$${service.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
              ],
            ),
            if (isSelected) ...[
              const SizedBox(height: 12),
              Text(
                service.fullDescription,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.mutedBrown,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
