import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';
import 'package:naiyo/features/customer/booking/domain/entities/barber_profile.dart';

/// Selectable barber card displaying avatar placeholder, name, rating, and availability.
class BarberOptionCard extends StatelessWidget {
  const BarberOptionCard({
    super.key,
    required this.barber,
    required this.isSelected,
    required this.onTap,
  });

  final BarberProfile barber;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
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
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        barber.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.espresso,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppColors.espresso,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            barber.rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.mutedBrown,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Available ${barber.availableSlot}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? AppColors.verifiedGreen
                    : AppColors.mutedBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
