import 'package:flutter/material.dart';
import 'package:naiyo/core/constants/app_color_constants.dart';
import 'package:naiyo/features/salon_owner/registration/data/models/studio_verification_status.dart';
import 'package:naiyo/core/constants/app_font_sizes.dart';

/// Summary card highlighting current verification step, studio name, and remaining SLA time.
class VerificationStatusCard extends StatelessWidget {
  const VerificationStatusCard({
    super.key,
    required this.status,
  });

  final StudioVerificationStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColorConstants.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In Review · Step ${status.currentStep} of ${status.totalSteps}',
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
                    fontWeight: FontWeight.w600,
                    color: AppColorConstants.verifiedGreen,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  status.studioName,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontFamilyFallback: ['Times New Roman', 'serif'],
                    fontSize: AppFontSizes.titleLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColorConstants.espresso,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Estimated completion: ${status.estimatedRemaining}',
                  style: const TextStyle(
                    fontSize: AppFontSizes.subtitle,
                    color: AppColorConstants.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColorConstants.verifiedBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_bottom_rounded,
              size: 22,
              color: AppColorConstants.espresso,
            ),
          ),
        ],
      ),
    );
  }
}
