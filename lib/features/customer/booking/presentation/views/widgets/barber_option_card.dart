import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/customer/booking/data/models/barber_profile.dart';

/// Circular stylist selector tile showing portrait avatar, selection checkmark,
/// name, star rating, and review count.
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
    final avatarPath = barber.avatarUrl?.trim() ?? '';

    return Semantics(
      selected: isSelected,
      button: true,
      label: '${barber.name}, ${barber.rating.toStringAsFixed(1)} stars',
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 78,
                    height: 78,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColorConstants.cardSurface,
                      border: Border.all(
                        color: isSelected
                            ? AppColorConstants.primary
                            : AppColorConstants.border,
                        width: isSelected ? 2.2 : 1.0,
                      ),
                    ),
                    child: ClipOval(
                      child: avatarPath.isEmpty
                          ? _StylistAvatarFallback(name: barber.name)
                          : Image.asset(
                              avatarPath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  _StylistAvatarFallback(name: barber.name),
                            ),
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColorConstants.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColorConstants.cardSurface,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 13.5,
                          color: AppColorConstants.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                barber.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: AppFontSizes.body,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: AppColorConstants.accent,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${barber.rating.toStringAsFixed(1)} (${barber.reviewCount} reviews)',
                      style: const TextStyle(
                        fontSize: AppFontSizes.caption,
                        color: AppColorConstants.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StylistAvatarFallback extends StatelessWidget {
  const _StylistAvatarFallback({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return Container(
      color: AppColorConstants.secondaryContainer,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: AppFontSizes.heading,
          fontWeight: FontWeight.w700,
          color: AppColorConstants.primary,
        ),
      ),
    );
  }
}
