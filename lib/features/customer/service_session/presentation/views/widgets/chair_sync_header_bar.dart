import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Top bar for Chair Sync Pass displaying booking ID and In Chair status badge.
class ChairSyncHeaderBar extends StatelessWidget {
  const ChairSyncHeaderBar({
    super.key,
    required this.bookingId,
    required this.isInChair,
    required this.onBack,
  });

  final String bookingId;
  final bool isInChair;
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
                    const Text(
                      'Chair Sync Pass',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontFamilyFallback: ['Times New Roman', 'serif'],
                        fontSize: AppFontSizes.title,
                        fontWeight: FontWeight.w700,
                        color: AppColorConstants.espresso,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '#$bookingId',
                      style: const TextStyle(
                        fontSize: AppFontSizes.subtitle,
                        color: AppColorConstants.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColorConstants.verifiedBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColorConstants.verifiedGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isInChair ? 'In Chair' : 'Completed',
                      style: const TextStyle(
                        fontSize: AppFontSizes.micro,
                        fontWeight: FontWeight.w600,
                        color: AppColorConstants.verifiedGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColorConstants.dividerSand),
      ],
    );
  }
}
