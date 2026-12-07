import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Top header bar for the booking screen with back button, studio title, and Verified badge.
class BookingHeaderBar extends StatelessWidget {
  const BookingHeaderBar({
    super.key,
    required this.studioName,
    required this.isVerified,
    required this.onBack,
  });

  final String studioName;
  final bool isVerified;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: Row(
            children: [
              Material(
                color: AppColorConstants.cardSurface,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack,
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 20,
                      color: AppColorConstants.espresso,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studioName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontFamilyFallback: ['Times New Roman', 'serif'],
                        fontSize: AppFontSizes.title,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.espresso,
                      ),
                    ),
                    const SizedBox(height: 1),
                    const Text(
                      'Transparent Service & Slot',
                      style: TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        color: AppColorConstants.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              if (isVerified) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.verifiedBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 13.5,
                        color: AppColorConstants.verifiedGreen,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: TextStyle(
                          fontSize: AppFontSizes.micro,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.verifiedGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1, color: AppColorConstants.dividerSand),
      ],
    );
  }
}
