import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';
import 'package:naiyo/features/consumer/booking/data/models/barber_profile.dart';

/// Circular stylist selector tile showing portrait avatar, selection checkmark,
/// name, role/specialty, star rating, and review count.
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

  Widget _buildAvatar(String avatarPath, {bool isAny = false}) {
    if (isAny) {
      return Container(
        color: AppColorConstants.secondaryContainer,
        alignment: Alignment.center,
        child: Icon(
          Icons.groups_rounded,
          size: 32.r,
          color: AppColorConstants.primary,
        ),
      );
    }
    if (avatarPath.isEmpty) {
      return _StylistAvatarFallback(name: barber.name);
    }
    if (avatarPath.startsWith('http://') || avatarPath.startsWith('https://')) {
      return Image.network(
        avatarPath,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _StylistAvatarFallback(name: barber.name),
      );
    }
    if (avatarPath.startsWith('data:image/')) {
      final commaIndex = avatarPath.indexOf(',');
      if (commaIndex > 0 && commaIndex + 1 < avatarPath.length) {
        try {
          final bytes = base64Decode(avatarPath.substring(commaIndex + 1));
          if (bytes.isNotEmpty) {
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  _StylistAvatarFallback(name: barber.name),
            );
          }
        } catch (_) {}
      }
      return _StylistAvatarFallback(name: barber.name);
    }
    return Image.asset(
      avatarPath,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _StylistAvatarFallback(name: barber.name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAny =
        barber.id.trim().isEmpty && barber.name.trim().toLowerCase() == 'any';
    final avatarPath = barber.avatarUrl?.trim() ?? '';
    final roleText = (barber.roleDesignation?.trim().isNotEmpty == true)
        ? barber.roleDesignation!.trim()
        : (barber.specialty?.trim() ?? '');
    final hasRating = barber.rating > 0;
    final hasReviews = barber.reviewCount > 0;
    final ratingLabel = hasRating
        ? (hasReviews
              ? '${barber.rating.toStringAsFixed(1)} (${barber.reviewCount} ${barber.reviewCount == 1 ? 'review' : 'reviews'})'
              : barber.rating.toStringAsFixed(1))
        : (hasReviews
              ? '${barber.reviewCount} ${barber.reviewCount == 1 ? 'review' : 'reviews'}'
              : 'New');
    final semanticsRating = hasRating
        ? '${barber.rating.toStringAsFixed(1)} stars'
        : 'New stylist';

    return Semantics(
      selected: isSelected,
      button: true,
      label: roleText.isNotEmpty
          ? '${barber.name}, $roleText, $semanticsRating'
          : '${barber.name}, $semanticsRating',
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 78.r,
                    height: 78.r,
                    padding: EdgeInsets.all(2.5.r),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColorConstants.cardSurface,
                      border: Border.all(
                        color: isSelected
                            ? AppColorConstants.primary
                            : AppColorConstants.border,
                        width: isSelected ? 2.2.r : 1.0.r,
                      ),
                    ),
                    child: ClipOval(
                      child: _buildAvatar(avatarPath, isAny: isAny),
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 24.r,
                        height: 24.r,
                        decoration: BoxDecoration(
                          color: AppColorConstants.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColorConstants.cardSurface,
                            width: 2.r,
                          ),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 13.5.r,
                          color: AppColorConstants.white,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                barber.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.body.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.textPrimary,
                ),
              ),
              if (roleText.isNotEmpty) ...[
                SizedBox(height: 2.h),
                Text(
                  roleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppFontSizes.caption.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.primary,
                  ),
                ),
              ],
              if (!isAny) ...[
                SizedBox(height: 3.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasRating) ...[
                        Icon(
                          Icons.star_rounded,
                          size: 14.r,
                          color: AppColorConstants.accent,
                        ),
                        SizedBox(width: 3.w),
                      ],
                      Text(
                        ratingLabel,
                        style: TextStyle(
                          fontSize: AppFontSizes.caption.sp,
                          color: AppColorConstants.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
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
        style: TextStyle(
          fontSize: AppFontSizes.heading.sp,
          fontWeight: FontWeight.w700,
          color: AppColorConstants.primary,
        ),
      ),
    );
  }
}
