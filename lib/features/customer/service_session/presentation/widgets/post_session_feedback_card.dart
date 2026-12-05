import 'package:flutter/material.dart';
import 'package:naiyo/core/theme/app_colors.dart';

/// Interactive 5-star review card rewarding wallet coins after service completion.
class PostSessionFeedbackCard extends StatelessWidget {
  const PostSessionFeedbackCard({
    super.key,
    required this.rating,
    required this.submitted,
    required this.isSubmitting,
    required this.onSelectRating,
    required this.onSubmit,
  });

  final int rating;
  final bool submitted;
  final bool isSubmitting;
  final ValueChanged<int> onSelectRating;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Post-Session Feedback',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.espresso,
                  ),
                ),
              ),
              Text(
                submitted ? 'Thank you!' : 'Opens at finish',
                style: TextStyle(
                  fontSize: 12,
                  color: submitted
                      ? AppColors.verifiedGreen
                      : AppColors.mutedBrown,
                  fontWeight: submitted ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(5, (index) {
              final starValue = index + 1;
              final filled = starValue <= rating;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: submitted ? null : () => onSelectRating(starValue),
                  child: Icon(
                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 28,
                    color: AppColors.espresso,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: submitted || isSubmitting ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.creamBadge,
              disabledBackgroundColor: AppColors.creamBadge,
              foregroundColor: AppColors.espresso,
              disabledForegroundColor: AppColors.verifiedGreen,
              minimumSize: const Size.fromHeight(44),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
            child: Text(
              submitted
                  ? 'Review Submitted · +25 Coins Earned'
                  : 'Submit Review & Earn +25 Coins',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
