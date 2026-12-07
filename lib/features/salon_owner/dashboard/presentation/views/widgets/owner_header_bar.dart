import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Header displaying Verified Studio badge, studio name, notifications bell, and owner avatar (P).
class OwnerHeaderBar extends StatelessWidget {
  const OwnerHeaderBar({
    super.key,
    required this.studioName,
    required this.isVerified,
    required this.hasUnreadNotifications,
    required this.ownerInitial,
    required this.onNotificationsTap,
    required this.onProfileTap,
  });

  final String studioName;
  final bool isVerified;
  final bool hasUnreadNotifications;
  final String ownerInitial;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isVerified) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColorConstants.verifiedBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 13.5,
                        color: AppColorConstants.verifiedGreen,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Verified Studio',
                        style: TextStyle(
                          fontSize: AppFontSizes.micro,
                          fontWeight: FontWeight.w600,
                          color: AppColorConstants.verifiedGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                studioName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontFamilyFallback: ['Times New Roman', 'serif'],
                  fontSize: AppFontSizes.pageTitle,
                  fontWeight: FontWeight.w700,
                  color: AppColorConstants.espresso,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: AppColorConstants.cardSurface,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onNotificationsTap,
            child: SizedBox(
              width: 42,
              height: 42,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 21,
                    color: AppColorConstants.espresso,
                  ),
                  if (hasUnreadNotifications)
                    Positioned(
                      top: 10,
                      right: 11,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColorConstants.verifiedGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: AppColorConstants.espresso,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onProfileTap,
            child: SizedBox(
              width: 42,
              height: 42,
              child: Center(
                child: Text(
                  ownerInitial,
                  style: const TextStyle(
                    fontSize: AppFontSizes.bodyLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
